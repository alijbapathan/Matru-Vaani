/// Feature-flagged offline TTS contract (Spec Sec 12–13).
/// Does NOT claim offline speech works until voice data is bundled & verified.

class TtsService {
  const TtsService({this.offlineVoiceAvailable = false});

  final bool offlineVoiceAvailable;

  String get statusLabel => offlineVoiceAvailable
      ? 'Offline voice output ready'
      : 'Offline TTS voice pack not bundled';

  String unavailableMessage(String language) => switch (language) {
        'Hindi' =>
          'ऑफ़लाइन आवाज़ पैक इस प्रोटोटाइप बिल्ड में शामिल नहीं है। कृपया स्क्रीन पर दिया गया मार्गदर्शन पढ़ें।',
        'Marathi' =>
          'ऑफलाइन आवाज पॅक या प्रोटोटाइप बिल्डमध्ये नाही. कृपया स्क्रीनवरील मार्गदर्शन वाचा.',
        _ =>
          'Offline TTS voice pack is not bundled in this prototype build. Please follow the on-screen guidance.',
      };
}
