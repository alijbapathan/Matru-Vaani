/// Deterministic clinical rule engine (pure Dart, zero Flutter dependency).
/// Loads structured JSON rules matching Master Build Spec v2.0 (Sec 14–15).
///
/// IMPORTANT: Candidate rules are NOT clinician-reviewed. Do not claim
/// clinical validation until signed off by a qualified clinician.

import 'dart:convert';

enum Tier { red, yellow, green, unknown }

class ClinicalRule {
  const ClinicalRule({
    required this.id,
    required this.condition,
    required this.requiredSymptoms,
    this.requiredMode = 'all',
    this.minSystolic,
    this.minDiastolic,
    this.bpOperator = 'or',
    required this.tier,
    required this.explanationEn,
    required this.explanationHi,
    required this.explanationMr,
    required this.sourceDocument,
    required this.sourceSection,
    this.reviewerStatus = 'pending_clinician_review',
  });

  final String id;
  final String condition;
  final List<String> requiredSymptoms;
  final String requiredMode; // 'all' or 'any'
  final int? minSystolic;
  final int? minDiastolic;
  final String bpOperator; // 'or' or 'and'
  final Tier tier;
  final String explanationEn;
  final String explanationHi;
  final String explanationMr;
  final String sourceDocument;
  final String sourceSection;
  final String reviewerStatus;

  factory ClinicalRule.fromJson(Map<String, dynamic> json) {
    final tierStr = (json['tier'] as String? ?? 'yellow').toLowerCase();
    final tier = switch (tierStr) {
      'red' => Tier.red,
      'yellow' => Tier.yellow,
      'green' => Tier.green,
      _ => Tier.unknown,
    };
    return ClinicalRule(
      id: json['id'] as String? ?? 'RULE-UNKNOWN',
      condition: json['condition'] as String? ?? '',
      requiredSymptoms:
          (json['required_symptoms'] as List<dynamic>? ?? const []).cast<String>(),
      requiredMode: json['required_mode'] as String? ?? 'all',
      minSystolic: json['min_systolic'] as int?,
      minDiastolic: json['min_diastolic'] as int?,
      bpOperator: json['bp_operator'] as String? ?? 'or',
      tier: tier,
      explanationEn: json['explanation_en'] as String? ?? '',
      explanationHi: json['explanation_hi'] as String? ?? json['explanation_en'] as String? ?? '',
      explanationMr: json['explanation_mr'] as String? ?? json['explanation_en'] as String? ?? '',
      sourceDocument: json['source_document'] as String? ?? 'Pending source verification',
      sourceSection: json['source_section'] as String? ?? 'Pending clinician citation',
      reviewerStatus: json['reviewer_status'] as String? ?? 'pending_clinician_review',
    );
  }

  String localizedExplanation(String language) => switch (language) {
        'Hindi' => explanationHi,
        'Marathi' => explanationMr,
        _ => explanationEn,
      };

  bool matches(Set<String> symptoms, int? systolic, int? diastolic) {
    final hasBpThreshold = minSystolic != null || minDiastolic != null;
    if (hasBpThreshold) {
      if (systolic == null && diastolic == null) return false;
      final sysHit = minSystolic != null && systolic != null && systolic >= minSystolic!;
      final diaHit = minDiastolic != null && diastolic != null && diastolic >= minDiastolic!;
      final bpMatch = bpOperator == 'and' ? (sysHit && diaHit) : (sysHit || diaHit);
      if (!bpMatch) return false;
    }

    if (requiredSymptoms.isEmpty) {
      return hasBpThreshold;
    }
    if (requiredMode == 'any') {
      return requiredSymptoms.any(symptoms.contains);
    }
    return requiredSymptoms.every(symptoms.contains);
  }
}

class RiskResult {
  const RiskResult(
    this.tier,
    this.reasons,
    this.guidance, {
    this.matchedRules = const [],
    this.missingVitals = const [],
    this.llmBypassed = false,
    this.sourceReferences = const [],
    this.elapsed = Duration.zero,
  });

  final Tier tier;
  final List<String> reasons;
  final String guidance;
  final List<ClinicalRule> matchedRules;
  final List<String> missingVitals;
  final bool llmBypassed;
  final List<String> sourceReferences;
  final Duration elapsed;
}

List<ClinicalRule> parseRulesJson(String jsonSource) {
  final decoded = jsonDecode(jsonSource) as Map<String, dynamic>;
  final list = decoded['rules'] as List<dynamic>? ?? const [];
  return list
      .map((item) => ClinicalRule.fromJson(item as Map<String, dynamic>))
      .toList();
}

/// Built-in default candidate rules synced with `assets/data/rules.json`.
const List<ClinicalRule> defaultClinicalRules = <ClinicalRule>[
  ClinicalRule(
    id: 'CAND-R-01',
    condition: 'Severe hypertension (BP >= 160/110 mmHg)',
    requiredSymptoms: [],
    minSystolic: 160,
    minDiastolic: 110,
    tier: Tier.red,
    explanationEn:
        'Severely elevated blood pressure reading (≥160/110 mmHg) requires urgent medical evaluation.',
    explanationHi:
        'बहुत अधिक रक्तचाप (≥160/110 mmHg) के लिए तुरंत चिकित्सीय जाँच आवश्यक है।',
    explanationMr:
        'अत्यधिक वाढलेला रक्तदाब (≥160/110 mmHg) यासाठी तात्काळ वैद्यकीय तपासणी आवश्यक आहे.',
    sourceDocument: 'NHM/MoHFW MCP Card & PMSMA High-Risk Guidance (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-02',
    condition: 'Elevated BP (>= 140/90 mmHg) with danger symptoms',
    requiredSymptoms: ['severeHeadache', 'blurredVision', 'swelling', 'pain'],
    requiredMode: 'any',
    minSystolic: 140,
    minDiastolic: 90,
    tier: Tier.red,
    explanationEn:
        'Elevated blood pressure (≥140/90 mmHg) combined with headache, blurred vision, swelling, or abdominal pain needs immediate assessment.',
    explanationHi:
        'बढ़े हुए रक्तचाप (≥140/90 mmHg) के साथ सिरदर्द, धुंधली दृष्टि, सूजन या पेट दर्द के लिए तुरंत जाँच कराएँ।',
    explanationMr:
        'वाढलेला रक्तदाब (≥140/90 mmHg) आणि डोकेदुखी, अंधुक दिसणे, सूज किंवा पोटदुखी एकत्र असल्यास तात्काळ तपासणी करा.',
    sourceDocument: 'WHO Antenatal Care & PMSMA Guidance (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-03',
    condition: 'Convulsions or fainting',
    requiredSymptoms: ['fainting'],
    tier: Tier.red,
    explanationEn:
        'Convulsions, seizures, or fainting are emergency warning signs requiring immediate medical attention.',
    explanationHi:
        'दौरे या बेहोशी गंभीर आपातकालीन संकेत हैं। तुरंत चिकित्सकीय सहायता लें।',
    explanationMr:
        'झटके किंवा बेशुद्धी ही गंभीर धोक्याची लक्षणे आहेत. तात्काळ वैद्यकीय मदत घ्या.',
    sourceDocument: 'NHM/MoHFW Safe Motherhood / MCP Card (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-04',
    condition: 'Vaginal bleeding during pregnancy or heavy bleeding',
    requiredSymptoms: ['bleeding'],
    tier: Tier.red,
    explanationEn:
        'Heavy bleeding or vaginal bleeding requires immediate referral to a health facility.',
    explanationHi:
        'अधिक रक्तस्राव या योनि से रक्तस्राव होने पर तुरंत स्वास्थ्य केंद्र में रेफर करें।',
    explanationMr:
        'जास्त रक्तस्राव किंवा योनीतून रक्तस्राव होत असल्यास तात्काळ आरोग्य केंद्रात रेफर करा.',
    sourceDocument: 'NHM/MoHFW SUMAN & MCP Card (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-05',
    condition: 'Reduced or absent fetal movement',
    requiredSymptoms: ['reducedFetalMovement'],
    tier: Tier.red,
    explanationEn:
        'Noticeably reduced fetal movement should be evaluated urgently by a doctor or ANM.',
    explanationHi:
        'गर्भ में शिशु की हलचल कम होने पर तुरंत डॉक्टर या एएनएम से जाँच कराएँ।',
    explanationMr:
        'गर्भातील बाळाची हालचाल कमी झाल्यास तात्काळ डॉक्टर किंवा एएनएमकडून तपासणी करा.',
    sourceDocument: 'WHO Antenatal Care Recommendations (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-06',
    condition: 'Leakage of fluid before term',
    requiredSymptoms: ['fluidLeakage'],
    tier: Tier.red,
    explanationEn:
        'Water/fluid leakage before term requires immediate medical assessment.',
    explanationHi:
        'समय से पहले पानी या तरल रिसाव होने पर तुरंत चिकित्सीय जाँच आवश्यक है।',
    explanationMr:
        'वेळेआधी पाण्याचा स्राव झाल्यास तात्काळ वैद्यकीय तपासणी आवश्यक आहे.',
    sourceDocument: 'WHO Pregnancy, Childbirth & Postpartum Guidance (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-07',
    condition: 'Difficulty breathing',
    requiredSymptoms: ['breathless'],
    tier: Tier.red,
    explanationEn:
        'Difficulty breathing or severe shortness of breath requires immediate emergency care.',
    explanationHi:
        'सांस लेने में कठिनाई होने पर तुरंत आपातकालीन चिकित्सा लें।',
    explanationMr:
        'श्वास घेण्यास त्रास होत असल्यास तात्काळ आपत्कालीन उपचार घ्या.',
    sourceDocument: 'NHM/MoHFW Safe Motherhood (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-08',
    condition: 'Severe abdominal pain',
    requiredSymptoms: ['pain'],
    tier: Tier.red,
    explanationEn:
        'Severe abdominal pain needs urgent clinical evaluation to rule out serious causes.',
    explanationHi:
        'तेज़ पेट दर्द की तुरंत चिकित्सकीय जाँच आवश्यक है।',
    explanationMr:
        'तीव्र पोटदुखीची तात्काळ वैद्यकीय तपासणी आवश्यक आहे.',
    sourceDocument: 'NHM/MoHFW MCP Card (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-09',
    condition: 'Severe headache with blurred vision',
    requiredSymptoms: ['severeHeadache', 'blurredVision'],
    tier: Tier.red,
    explanationEn:
        'Severe headache combined with blurred vision is a serious danger pattern requiring urgent assessment.',
    explanationHi:
        'तेज़ सिरदर्द और धुंधली दृष्टि एक साथ होना गंभीर संकेत है। तुरंत जाँच कराएँ।',
    explanationMr:
        'तीव्र डोकेदुखी आणि अंधुक दिसणे एकत्र असल्यास तात्काळ वैद्यकीय तपासणी करा.',
    sourceDocument: 'NHM/MoHFW PMSMA & MCP Card (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-10',
    condition: 'Severe headache with face/hand swelling',
    requiredSymptoms: ['severeHeadache', 'swelling'],
    tier: Tier.red,
    explanationEn:
        'Severe headache combined with face or hand swelling requires prompt medical evaluation.',
    explanationHi:
        'तेज़ सिरदर्द के साथ चेहरे या हाथ में सूजन होने पर तुरंत जाँच कराएँ।',
    explanationMr:
        'तीव्र डोकेदुखीसह चेहरा किंवा हातावर सूज असल्यास तात्काळ तपासणी करा.',
    sourceDocument: 'NHM/MoHFW PMSMA & MCP Card (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-R-11',
    condition: 'Heavy postpartum or heavy menstrual bleeding',
    requiredSymptoms: ['heavyMenstrualBleeding'],
    tier: Tier.red,
    explanationEn:
        'Very heavy bleeding (soaking pads rapidly) requires urgent medical evaluation.',
    explanationHi:
        'अत्यधिक माहवारी या प्रसवोत्तर रक्तस्राव के लिए तुरंत जाँच कराएँ।',
    explanationMr:
        'अत्यधिक मासिक पाळीचा किंवा प्रसूतीनंतरचा रक्तस्राव असल्यास तात्काळ तपासणी करा.',
    sourceDocument: 'RKSK Adolescent Health Materials (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-Y-01',
    condition: 'Elevated blood pressure without listed danger symptoms (BP >= 140/90)',
    requiredSymptoms: [],
    minSystolic: 140,
    minDiastolic: 90,
    tier: Tier.yellow,
    explanationEn:
        'Blood pressure reading is elevated (≥140/90 mmHg). Recheck and arrange timely ANM/PHC review.',
    explanationHi:
        'रक्तचाप बढ़ा हुआ (≥140/90 mmHg) है। दोबारा जाँचें और एएनएम/पीएचसी से परामर्श लें।',
    explanationMr:
        'रक्तदाब वाढलेला (≥140/90 mmHg) आहे. पुन्हा तपासा आणि एएनएम/पीएचसीचा सल्ला घ्या.',
    sourceDocument: 'WHO Antenatal Care Recommendations (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
  ClinicalRule(
    id: 'CAND-Y-02',
    condition: 'Other reported maternal or adolescent symptoms',
    requiredSymptoms: [
      'fever',
      'vomiting',
      'dizziness',
      'weakness',
      'swelling',
      'severeHeadache',
      'blurredVision',
      'burningUrine',
      'paleSkin',
      'foulDischarge',
      'chestPain',
      'irregularPeriod',
      'painfulPeriod',
    ],
    requiredMode: 'any',
    tier: Tier.yellow,
    explanationEn:
        'Reported symptoms warrant medical assessment at the nearest ANM/PHC. Seek urgent care immediately if symptoms worsen.',
    explanationHi:
        'बताए गए लक्षणों के लिए नजदीकी एएनएम/पीएचसी में जाँच कराएँ। लक्षण बढ़ने पर तुरंत आपातकालीन सहायता लें।',
    explanationMr:
        'सांगितलेल्या लक्षणांसाठी जवळच्या एएनएम/पीएचसीमध्ये तपासणी करा. लक्षणे वाढल्यास तात्काळ वैद्यकीय मदत घ्या.',
    sourceDocument: 'NHM/MoHFW National ANC & RKSK Guidance (candidate)',
    sourceSection: 'Pending clinician citation verification',
  ),
];

/// Evaluates confirmed symptom keys and optional vital measurements.
/// Strict priority: RED > YELLOW > UNKNOWN > GREEN.
/// Missing vitals are NEVER treated as normal.
RiskResult assess(
  Set<String> keys, {
  int? systolic,
  int? diastolic,
  int? pregnancyWeeks,
  bool confirmNoSymptoms = false,
  String language = 'English',
  List<ClinicalRule> rules = defaultClinicalRules,
}) {
  final sw = Stopwatch()..start();
  final symptoms = {...keys}..remove('none');
  final missingVitals = <String>[];
  if (systolic == null || diastolic == null) {
    missingVitals.add('Blood pressure (systolic/diastolic)');
  }
  if (pregnancyWeeks == null) {
    missingVitals.add('Pregnancy weeks (if applicable)');
  }

  final matched = rules
      .where((rule) => rule.matches(symptoms, systolic, diastolic))
      .toList();

  final redMatches = matched.where((r) => r.tier == Tier.red).toList();
  if (redMatches.isNotEmpty) {
    sw.stop();
    final primary = redMatches.first;
    final guidance = language == 'Hindi'
        ? '${primary.explanationHi} तुरंत आपातकालीन सेवा 108 पर संपर्क करें।'
        : language == 'Marathi'
            ? '${primary.explanationMr} तात्काळ आपत्कालीन सेवा 108 वर संपर्क करा.'
            : '${primary.explanationEn} Call 108 for emergency help immediately.';
    return RiskResult(
      Tier.red,
      redMatches.map((r) => r.id).toList(),
      guidance,
      matchedRules: redMatches,
      missingVitals: missingVitals,
      llmBypassed: true,
      sourceReferences: redMatches.map((r) => r.sourceDocument).toSet().toList(),
      elapsed: sw.elapsed,
    );
  }

  final yellowMatches = matched.where((r) => r.tier == Tier.yellow).toList();
  if (yellowMatches.isNotEmpty) {
    sw.stop();
    final primary = yellowMatches.first;
    return RiskResult(
      Tier.yellow,
      yellowMatches.map((r) => r.id).toList(),
      primary.localizedExplanation(language),
      matchedRules: yellowMatches,
      missingVitals: missingVitals,
      llmBypassed: false,
      sourceReferences: yellowMatches.map((r) => r.sourceDocument).toSet().toList(),
      elapsed: sw.elapsed,
    );
  }

  // Only allow GREEN if user explicitly confirmed no symptoms AND valid BP is recorded below threshold.
  final explicitlyNoSymptoms = keys.contains('none') || confirmNoSymptoms;
  if (explicitlyNoSymptoms && systolic != null && diastolic != null && systolic < 140 && diastolic < 90) {
    sw.stop();
    final guidance = language == 'Hindi'
        ? 'दर्ज किए गए लक्षणों और रक्तचाप में कोई तत्काल लाल संकेत नहीं मिला। नियमित स्वास्थ्य जाँच जारी रखें और कोई भी खतरा संकेत दिखने पर तुरंत अस्पताल जाएँ।'
        : language == 'Marathi'
            ? 'नोंदवलेल्या लक्षणांमध्ये व रक्तदाबामध्ये कोणतेही तात्काळ लाल संकेत आढळले नाहीत. नियमित तपासणी सुरू ठेवा आणि धोक्याचे लक्षण दिसल्यास तात्काळ रुग्णालयात जा.'
            : 'No immediate danger rule matched based on confirmed inputs and recorded BP. Continue routine check-ups and seek urgent care if any warning signs appear.';
    return RiskResult(
      Tier.green,
      const ['CAND-G-01'],
      guidance,
      missingVitals: missingVitals,
      llmBypassed: false,
      sourceReferences: const ['WHO ANC & NHM/MoHFW Safe Motherhood (candidate)'],
      elapsed: sw.elapsed,
    );
  }

  if (keys.contains('none') || symptoms.isEmpty) {
    sw.stop();
    final code = keys.contains('none') ? 'INPUT-02' : 'INPUT-01';
    final guidance = language == 'Hindi'
        ? 'अधिक जानकारी चाहिए। बिना रक्तचाप और पुष्टि किए गए विवरण के इसे सामान्य नहीं माना जा सकता।'
        : language == 'Marathi'
            ? 'अधिक माहिती आवश्यक आहे. रक्तदाब आणि निश्चित तपशिलाशिवाय याला सामान्य मानता येत नाही.'
            : 'More information is needed. Missing symptoms or blood pressure readings cannot be treated as low risk.';
    return RiskResult(
      Tier.unknown,
      [code],
      guidance,
      missingVitals: missingVitals,
      llmBypassed: false,
      elapsed: sw.elapsed,
    );
  }

  sw.stop();
  final guidance = language == 'Hindi'
      ? 'कृपया नजदीकी एएनएम या पीएचसी में जाँच कराएँ।'
      : language == 'Marathi'
          ? 'कृपया जवळच्या एएनएम किंवा पीएचसीमध्ये तपासणी करा.'
          : 'Please contact an ANM or PHC for assessment. Seek urgent care if symptoms worsen.';
  return RiskResult(
    Tier.yellow,
    const ['CAND-Y-OTHER'],
    guidance,
    missingVitals: missingVitals,
    llmBypassed: false,
    elapsed: sw.elapsed,
  );
}
