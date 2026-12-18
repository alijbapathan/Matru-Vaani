/// Offline guideline chunk retrieval (pure Dart, zero network dependency).
/// Loads from `assets/data/guideline_chunks.json` (with built-in defaults for
/// pure-Dart unit tests) and ranks by keyword/tag match.

import 'dart:convert';

class RetrievedGuideline {
  const RetrievedGuideline({
    required this.id,
    required this.language,
    required this.topic,
    required this.tags,
    required this.body,
    required this.source,
  });

  final String id;
  final String language;
  final String topic;
  final List<String> tags;
  final String body;
  final String source;

  factory RetrievedGuideline.fromJson(Map<String, dynamic> json) =>
      RetrievedGuideline(
        id: json['id'] as String? ?? 'GL-UNKNOWN',
        language: json['language'] as String? ?? 'en',
        topic: json['topic'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
        body: json['body'] as String? ?? '',
        source: json['source'] as String? ?? '',
      );
}

class RetrievalOutcome {
  const RetrievalOutcome({
    required this.chunks,
    required this.elapsed,
  });

  final List<RetrievedGuideline> chunks;
  final Duration elapsed;

  List<String> get chunkIds => chunks.map((c) => c.id).toList();
}

const List<RetrievedGuideline> defaultGuidelineChunks = <RetrievedGuideline>[
  RetrievedGuideline(
    id: 'GL-ANC-01',
    language: 'en',
    topic: 'Headache, swelling and blood pressure monitoring',
    tags: ['severeHeadache', 'swelling', 'blurredVision', 'bp', 'pregnancy'],
    body:
        'During pregnancy, blood pressure should be checked at routine ANC visits. Headache, face/hand swelling, or blurred vision should always be assessed promptly by an ANM or doctor.',
    source: 'NHM/MoHFW MCP Card & WHO ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-ANC-01-HI',
    language: 'hi',
    topic: 'सिरदर्द, सूजन और रक्तचाप जाँच',
    tags: ['severeHeadache', 'swelling', 'blurredVision', 'bp', 'pregnancy'],
    body:
        'गर्भावस्था के दौरान प्रत्येक नियमित एएनसी विज़िट पर रक्तचाप की जाँच कराएँ। सिरदर्द, चेहरे/हाथ में सूजन या धुंधली दृष्टि होने पर तुरंत एएनएम या डॉक्टर को दिखाएँ।',
    source: 'NHM/MoHFW MCP Card & WHO ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-ANC-01-MR',
    language: 'mr',
    topic: 'डोकेदुखी, सूज आणि रक्तदाब तपासणी',
    tags: ['severeHeadache', 'swelling', 'blurredVision', 'bp', 'pregnancy'],
    body:
        'गर्भधारणेदरम्यान नियमित एएनसी भेटींमध्ये रक्तदाब तपासणे गरजेचे आहे. डोकेदुखी, चेहरा/हातावर सूज किंवा अंधुक दिसल्यास तात्काळ एएनएम किंवा डॉक्टरांना दाखवा.',
    source: 'NHM/MoHFW MCP Card & WHO ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-FEV-02',
    language: 'en',
    topic: 'Fever and infection precautions',
    tags: ['fever', 'burningUrine', 'foulDischarge', 'vomiting'],
    body:
        'Drink clean boiled/safe water, rest, and consult the nearest ANM/PHC if fever, persistent vomiting, burning urination, or unusual discharge occurs. Avoid self-medication.',
    source: 'NHM/MoHFW National ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-FEV-02-HI',
    language: 'hi',
    topic: 'बुखार और संक्रमण में सावधानी',
    tags: ['fever', 'burningUrine', 'foulDischarge', 'vomiting'],
    body:
        'स्वच्छ पानी पिएँ, आराम करें और बुखार, लगातार उल्टी, पेशाब में जलन या असामान्य स्राव होने पर नजदीकी एएनएम/पीएचसी से मिलें। बिना सलाह दवा न लें।',
    source: 'NHM/MoHFW National ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-FEV-02-MR',
    language: 'mr',
    topic: 'ताप आणि संसर्गाची काळजी',
    tags: ['fever', 'burningUrine', 'foulDischarge', 'vomiting'],
    body:
        'स्वच्छ पाणी प्या, विश्रांती घ्या आणि ताप, सतत उलट्या, लघवीत जळजळ किंवा असामान्य स्राव असल्यास जवळच्या एएनएम/पीएचसीला भेटा. डॉक्टरांशिवाय औषध घेऊ नका.',
    source: 'NHM/MoHFW National ANC Guidance (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-RKSK-03',
    language: 'en',
    topic: 'Weakness, dizziness and adolescent nutrition',
    tags: [
      'weakness',
      'dizziness',
      'paleSkin',
      'painfulPeriod',
      'irregularPeriod',
      'adolescent'
    ],
    body:
        'Persistent weakness, dizziness, or pale appearance may need screening for anemia at a PHC/sub-center. Balanced iron-rich meals (green leafy vegetables, dal, jaggery, lemon) support general health. Painful or irregular periods should be discussed with a health worker.',
    source: 'RKSK Adolescent Health Materials (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-RKSK-03-HI',
    language: 'hi',
    topic: 'कमजोरी, चक्कर और किशोर स्वास्थ्य',
    tags: [
      'weakness',
      'dizziness',
      'paleSkin',
      'painfulPeriod',
      'irregularPeriod',
      'adolescent'
    ],
    body:
        'लगातार कमजोरी, चक्कर या पीलापन होने पर पीएचसी/उप-केंद्र में एनीमिया की जाँच कराएँ। हरी पत्तेदार सब्जियाँ, दाल, गुड़ और नींबू जैसे पोषक आहार लें। अनियमित या दर्दनाक माहवारी के लिए स्वास्थ्य कार्यकर्ता से बात करें।',
    source: 'RKSK Adolescent Health Materials (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-RKSK-03-MR',
    language: 'mr',
    topic: 'अशक्तपणा, चक्कर आणि किशोरवयीन आरोग्य',
    tags: [
      'weakness',
      'dizziness',
      'paleSkin',
      'painfulPeriod',
      'irregularPeriod',
      'adolescent'
    ],
    body:
        'सतत अशक्तपणा, चक्कर किंवा फिकटपणा असल्यास पीएचसी/उपकेंद्रात रक्ताल्पता तपासणी करा. हिरव्या पालेभाज्या, डाळ, गूळ आणि लिंबू यांचा आहारात समावेश करा. अनियमित किंवा वेदनादायक पाळीसाठी आरोग्य सेविकेशी बोला.',
    source: 'RKSK Adolescent Health Materials (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-GEN-04',
    language: 'en',
    topic: 'General maternal & adolescent wellness follow-up',
    tags: ['green', 'routine', 'followup', 'general'],
    body:
        'Maintain routine ANC/health check-ups, stay hydrated, eat balanced meals, and keep emergency contact 108 accessible. Seek urgent care immediately if bleeding, convulsions, severe pain, difficulty breathing, or reduced fetal movement appear.',
    source: 'WHO ANC & NHM/MoHFW Safe Motherhood (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-GEN-04-HI',
    language: 'hi',
    topic: 'सामान्य मातृ एवं किशोर स्वास्थ्य फॉलो-अप',
    tags: ['green', 'routine', 'followup', 'general'],
    body:
        'नियमित स्वास्थ्य जाँच कराते रहें, पर्याप्त पानी पिएँ और संतुलित भोजन लें। आपातकालीन नंबर 108 तैयार रखें। रक्तस्राव, दौरे, तेज़ दर्द, सांस फूलना या शिशु की कम हलचल दिखने पर तुरंत अस्पताल जाएँ।',
    source: 'WHO ANC & NHM/MoHFW Safe Motherhood (draft summary)',
  ),
  RetrievedGuideline(
    id: 'GL-GEN-04-MR',
    language: 'mr',
    topic: 'सामान्य मातृ व किशोर आरोग्य पाठपुरावा',
    tags: ['green', 'routine', 'followup', 'general'],
    body:
        'नियमित आरोग्य तपासणी सुरू ठेवा, भरपूर पाणी प्या आणि संतुलित आहार घ्या. आपत्कालीन नंबर 108 जवळ ठेवा. रक्तस्राव, झटके, तीव्र पोटदुखी, धाप लागणे किंवा बाळाची कमी हालचाल दिसल्यास तात्काळ रुग्णालयात जा.',
    source: 'WHO ANC & NHM/MoHFW Safe Motherhood (draft summary)',
  ),
];

List<RetrievedGuideline> parseGuidelineChunksJson(String jsonSource) {
  final decoded = jsonDecode(jsonSource) as Map<String, dynamic>;
  final list = decoded['chunks'] as List<dynamic>? ?? const [];
  return list
      .map((item) => RetrievedGuideline.fromJson(item as Map<String, dynamic>))
      .toList();
}

String _langCode(String language) => switch (language) {
      'Hindi' => 'hi',
      'Marathi' => 'mr',
      _ => 'en',
    };

RetrievalOutcome retrieveGuidelines({
  required Set<String> symptomKeys,
  required String language,
  String? tierName,
  List<RetrievedGuideline> corpus = defaultGuidelineChunks,
  int limit = 3,
}) {
  final sw = Stopwatch()..start();
  final lang = _langCode(language);
  final candidates = corpus.where((c) => c.language == lang).toList();
  final pool = candidates.isNotEmpty ? candidates : corpus.where((c) => c.language == 'en').toList();

  final scored = <({RetrievedGuideline chunk, int score})>[];
  for (final chunk in pool) {
    var score = 0;
    for (final key in symptomKeys) {
      if (chunk.tags.contains(key)) score += 3;
      if (chunk.body.toLowerCase().contains(key.toLowerCase())) score += 1;
    }
    if (tierName != null && chunk.tags.contains(tierName)) score += 2;
    if (chunk.tags.contains('general')) score += 1;
    if (score > 0) scored.add((chunk: chunk, score: score));
  }

  scored.sort((a, b) => b.score.compareTo(a.score));
  var top = scored.take(limit).map((e) => e.chunk).toList();
  if (top.isEmpty && pool.isNotEmpty) {
    top = [pool.last];
  }
  sw.stop();
  return RetrievalOutcome(chunks: top, elapsed: sw.elapsed);
}
