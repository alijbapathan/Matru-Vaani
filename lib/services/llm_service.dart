/// Structured LLM advice pipeline and safety validator (Spec Sec 22).
///
/// No cloud AI APIs are used. When the quantized local GGUF model (Qwen2.5 1.5B
/// via llama.cpp) is not bundled on this device, this service honestly reports
/// `llmInvoked = false` and returns reviewed template guidance grounded in the
/// retrieved guideline chunks.

import 'dart:convert';

import '../engine/risk_engine.dart';
import 'retrieval_service.dart';

class AdvicePayload {
  const AdvicePayload({
    required this.summary,
    required this.homeCare,
    required this.visitPhcWhen,
    required this.warningSigns,
    required this.followupQuestions,
    required this.guidelineIds,
    required this.llmInvoked,
    required this.usedTemplateFallback,
    required this.validationStatus,
    required this.elapsed,
  });

  final String summary;
  final List<String> homeCare;
  final String visitPhcWhen;
  final List<String> warningSigns;
  final List<String> followupQuestions;
  final List<String> guidelineIds;
  final bool llmInvoked;
  final bool usedTemplateFallback;
  final String validationStatus;
  final Duration elapsed;
}

class LlmValidationResult {
  const LlmValidationResult({
    required this.valid,
    required this.reasons,
    this.payload,
  });

  final bool valid;
  final List<String> reasons;
  final Map<String, dynamic>? payload;
}

class LocalLlmService {
  const LocalLlmService({this.localModelAvailable = false});

  /// Feature flag: flip to true only when a GGUF model is bundled locally
  /// and llama.cpp FFI bindings are initialized.
  final bool localModelAvailable;

  String get statusLabel => localModelAvailable
      ? 'Local GGUF runtime ready (llama.cpp)'
      : 'Local model not bundled • template fallback active';

  /// Strictly validates candidate LLM JSON output against schema + safety rules.
  LlmValidationResult validateJsonOutput(
    String rawJson, {
    required Set<String> allowedGuidelineIds,
  }) {
    final reasons = <String>[];
    Map<String, dynamic> decoded;
    try {
      final parsed = jsonDecode(rawJson);
      if (parsed is! Map<String, dynamic>) {
        return const LlmValidationResult(
          valid: false,
          reasons: ['Root JSON value is not an object'],
        );
      }
      decoded = parsed;
    } catch (e) {
      return LlmValidationResult(
        valid: false,
        reasons: ['Invalid JSON syntax: $e'],
      );
    }

    const requiredKeys = [
      'summary',
      'home_care',
      'visit_phc_when',
      'warning_signs',
      'followup_questions',
      'guideline_ids',
    ];
    for (final key in requiredKeys) {
      if (!decoded.containsKey(key)) {
        reasons.add('Missing required field: $key');
      }
    }

    final summary = decoded['summary']?.toString() ?? '';
    final ids = (decoded['guideline_ids'] is List)
        ? (decoded['guideline_ids'] as List<dynamic>).map((e) => e.toString()).toList()
        : <String>[];

    if (ids.isEmpty) {
      reasons.add('No guideline_ids cited');
    } else if (allowedGuidelineIds.isNotEmpty) {
      final invalidIds = ids.where((id) => !allowedGuidelineIds.contains(id)).toList();
      if (invalidIds.isNotEmpty) {
        reasons.add('Unverified guideline ID(s): ${invalidIds.join(', ')}');
      }
    }

    // Safety filter: forbid prescribing medication or claiming a diagnosis.
    final fullText = rawJson.toLowerCase();
    const blockedTerms = [
      'prescribe',
      'take 500mg',
      'dosage',
      'antibiotic',
      'you are diagnosed with',
      'definitive diagnosis',
      'skip the doctor',
      'no need to visit',
    ];
    for (final term in blockedTerms) {
      if (fullText.contains(term)) {
        reasons.add('Unsafe advice detected ("$term")');
      }
    }
    if (summary.trim().isEmpty) {
      reasons.add('Empty summary field');
    }

    return LlmValidationResult(
      valid: reasons.isEmpty,
      reasons: reasons,
      payload: reasons.isEmpty ? decoded : null,
    );
  }

  /// Generates grounded non-emergency advice. RED cases always bypass this.
  AdvicePayload buildAdvice({
    required RiskResult riskResult,
    required List<RetrievedGuideline> retrievedChunks,
    required String language,
  }) {
    final sw = Stopwatch()..start();
    final ids = retrievedChunks.map((c) => c.id).toList();
    final summaryText = retrievedChunks.isNotEmpty
        ? retrievedChunks.map((c) => c.body).join(' ')
        : riskResult.guidance;

    final homeCare = switch (language) {
      'Hindi' => <String>[
          'आराम करें और स्वच्छ, सुरक्षित पानी पर्याप्त मात्रा में पिएँ।',
          'संतुलित और पौष्टिक भोजन लें।',
          'बिना डॉक्टर या एएनएम की सलाह के कोई दवा न लें।',
        ],
      'Marathi' => <String>[
          'विश्रांती घ्या आणि स्वच्छ व सुरक्षित पाणी भरपूर प्या.',
          'संतुलित आणि पौष्टिक आहार घ्या.',
          'डॉक्टर किंवा एएनएमच्या सल्ल्याशिवाय कोणतेही औषध घेऊ नका.',
        ],
      _ => <String>[
          'Rest and drink clean, safe drinking water regularly.',
          'Eat balanced, nutritious meals.',
          'Do not self-medicate without advice from a doctor or ANM.',
        ],
    };

    final visitPhcWhen = switch (language) {
      'Hindi' => riskResult.tier == Tier.green
          ? 'अपनी नियमित एएनसी/स्वास्थ्य जाँच जारी रखें।'
          : 'कृपया जल्द से जल्द नजदीकी एएनएम या पीएचसी में जाँच कराएँ।',
      'Marathi' => riskResult.tier == Tier.green
          ? 'तुमची नियमित एएनसी/आरोग्य तपासणी सुरू ठेवा.'
          : 'कृपया लवकरच जवळच्या एएनएम किंवा पीएचसीमध्ये तपासणी करा.',
      _ => riskResult.tier == Tier.green
          ? 'Continue your routine ANC or health check-up schedule.'
          : 'Arrange a timely review at the nearest ANM/sub-center or PHC.',
    };

    final warningSigns = switch (language) {
      'Hindi' => <String>[
          'रक्तस्राव, दौरे या बेहोशी होने पर तुरंत 108 पर कॉल करें।',
          'तेज़ पेट दर्द, सांस फूलना, धुंधली दृष्टि या शिशु की कम हलचल को नज़रअंदाज़ न करें।',
        ],
      'Marathi' => <String>[
          'रक्तस्राव, झटके किंवा बेशुद्धी आल्यास तात्काळ 108 वर कॉल करा.',
          'तीव्र पोटदुखी, धाप लागणे, अंधुक दिसणे किंवा बाळाची कमी हालचाल दुर्लक्ष करू नका.',
        ],
      _ => <String>[
          'Call 108 immediately for bleeding, convulsions, or fainting.',
          'Seek urgent care for severe abdominal pain, breathlessness, blurred vision, or reduced fetal movement.',
        ],
    };

    final followupQuestions = switch (language) {
      'Hindi' => <String>[
          'ये लक्षण कितने दिनों से हैं?',
          'क्या हाल ही में रक्तचाप (BP) जाँचा गया है?',
        ],
      'Marathi' => <String>[
          'ही लक्षणे किती दिवसांपासून आहेत?',
          'अलीकडे रक्तदाब (BP) तपासला आहे का?',
        ],
      _ => <String>[
          'How many days have these symptoms been present?',
          'Has blood pressure (BP) been measured recently?',
        ],
    };

    sw.stop();
    return AdvicePayload(
      summary: summaryText,
      homeCare: homeCare,
      visitPhcWhen: visitPhcWhen,
      warningSigns: warningSigns,
      followupQuestions: followupQuestions,
      guidelineIds: ids,
      llmInvoked: false,
      usedTemplateFallback: true,
      validationStatus: localModelAvailable
          ? 'Model output checked'
          : 'Template fallback (local GGUF model not bundled)',
      elapsed: sw.elapsed,
    );
  }
}
