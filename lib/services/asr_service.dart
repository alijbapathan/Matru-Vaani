// Feature-flagged offline ASR contract for `whisper.cpp` (Spec Sec 18).
// Does NOT claim live Whisper inference when model weights are absent.

class SampleVoiceScenario {
  const SampleVoiceScenario({
    required this.id,
    required this.title,
    required this.language,
    required this.transcript,
    required this.approxSeconds,
  });

  final String id;
  final String title;
  final String language;
  final String transcript;
  final int approxSeconds;
}

const List<SampleVoiceScenario> sampleVoiceScenarios = <SampleVoiceScenario>[
  SampleVoiceScenario(
    id: 'VOICE-MR-01',
    title: 'Marathi • Elevated BP + negation',
    language: 'Marathi',
    transcript: 'BP १६०/११०, मला रक्तस्राव नाही, तीव्र डोकेदुखी आहे',
    approxSeconds: 4,
  ),
  SampleVoiceScenario(
    id: 'VOICE-HI-02',
    title: 'Hindi • Fever for 2 days',
    language: 'Hindi',
    transcript: 'बुखार २ दिन से है और कमजोरी लग रही है',
    approxSeconds: 3,
  ),
  SampleVoiceScenario(
    id: 'VOICE-EN-03',
    title: 'English • Heavy bleeding alert',
    language: 'English',
    transcript: 'I have heavy bleeding and severe stomach pain, 28 weeks',
    approxSeconds: 4,
  ),
];

class AsrService {
  const AsrService({this.whisperModelAvailable = false});

  final bool whisperModelAvailable;

  String get statusLabel => whisperModelAvailable
      ? 'Offline Whisper model ready (whisper.cpp)'
      : 'Whisper weights not bundled • interactive pipeline demo available';

  String unavailableMessage(String language) => switch (language) {
        'Hindi' =>
          'इस बिल्ड में ऑफ़लाइन Whisper मॉडल शामिल नहीं है। आप सैंपल वॉइस पाइपलाइन डेमो चला सकते हैं या नीचे टेक्स्ट लिख सकते हैं।',
        'Marathi' =>
          'या बिल्डमध्ये ऑफलाइन Whisper मॉडेल जोडलेले नाही. तुम्ही सॅम्पल व्हॉइस पाइपलाइन डेमो चालवू शकता किंवा खाली मजकूर लिहू शकता.',
        _ =>
          'Offline Whisper model is not bundled in this build. You can run the sample voice pipeline demo or type notes below.',
      };
}
