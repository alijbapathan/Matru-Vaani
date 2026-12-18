/// Conservative, confirmation-first text extraction for the prototype.
/// It suggests canonical symptom keys; callers must not treat suggestions as
/// confirmed until a person reviews and selects them.
class SymptomMention {
  const SymptomMention(
      {required this.key,
      required this.phrase,
      required this.negated,
      this.contradictory = false});

  final String key;
  final String phrase;
  final bool negated;
  final bool contradictory;
}

class ParsedIntake {
  const ParsedIntake(
      {required this.mentions,
      this.systolic,
      this.diastolic,
      this.pregnancyWeeks});

  final List<SymptomMention> mentions;
  final int? systolic;
  final int? diastolic;
  final int? pregnancyWeeks;

  bool get hasMeasurements => systolic != null || pregnancyWeeks != null;
}

class _Alias {
  const _Alias(this.key, this.phrase);
  final String key;
  final String phrase;
}

const _aliases = <_Alias>[
  _Alias('bleeding', 'heavy bleeding'),
  _Alias('bleeding', 'vaginal bleeding'),
  _Alias('bleeding', 'bleeding'),
  _Alias('bleeding', 'अधिक रक्तस्राव'),
  _Alias('bleeding', 'खून बहना'),
  _Alias('bleeding', 'रक्तस्राव'),
  _Alias('bleeding', 'जास्त रक्तस्राव'),
  _Alias('bleeding', 'योनीतून रक्तस्राव'),
  _Alias('severeHeadache', 'severe headache'),
  _Alias('severeHeadache', 'headache'),
  _Alias('severeHeadache', 'तेज़ सिरदर्द'),
  _Alias('severeHeadache', 'सिरदर्द'),
  _Alias('severeHeadache', 'तीव्र डोकेदुखी'),
  _Alias('severeHeadache', 'डोकेदुखी'),
  _Alias('blurredVision', 'blurred vision'),
  _Alias('blurredVision', 'धुंधली दृष्टि'),
  _Alias('blurredVision', 'धुंधला दिखना'),
  _Alias('blurredVision', 'अंधुक दिसणे'),
  _Alias('blurredVision', 'अंधुक दिसते'),
  _Alias('swelling', 'face swelling'),
  _Alias('swelling', 'hand swelling'),
  _Alias('swelling', 'चेहरे में सूजन'),
  _Alias('swelling', 'हाथ में सूजन'),
  _Alias('swelling', 'चेहरा सुजणे'),
  _Alias('swelling', 'हात सुजणे'),
  _Alias('fever', 'fever'),
  _Alias('fever', 'बुखार'),
  _Alias('fever', 'ताप'),
  _Alias('fainting', 'fainting'),
  _Alias('fainting', 'convulsions'),
  _Alias('fainting', 'बेहोशी'),
  _Alias('fainting', 'दौरे'),
  _Alias('fainting', 'बेशुद्धी'),
  _Alias('fainting', 'झटके'),
  _Alias('pain', 'severe abdominal pain'),
  _Alias('pain', 'stomach pain'),
  _Alias('pain', 'पेट में तेज़ दर्द'),
  _Alias('pain', 'पेट दर्द'),
  _Alias('pain', 'तीव्र पोटदुखी'),
  _Alias('pain', 'पोटदुखी'),
  _Alias('vomiting', 'persistent vomiting'),
  _Alias('vomiting', 'vomiting'),
  _Alias('vomiting', 'लगातार उल्टी'),
  _Alias('vomiting', 'उल्टी'),
  _Alias('vomiting', 'सतत उलट्या'),
  _Alias('vomiting', 'उलट्या'),
  _Alias('breathless', 'difficulty breathing'),
  _Alias('breathless', 'shortness of breath'),
  _Alias('breathless', 'सांस लेने में कठिनाई'),
  _Alias('breathless', 'सांस फूलना'),
  _Alias('breathless', 'श्वास घेण्यास त्रास'),
  _Alias('breathless', 'धाप लागणे'),
];

ParsedIntake parseIntake(String source) {
  final text = normalizeDigits(source.toLowerCase());
  final mentions = <String, SymptomMention>{};
  final contradictoryKeys = <String>{};

  for (final alias in _aliases) {
    final needle = alias.phrase.toLowerCase();
    var start = 0;
    while (true) {
      final index = text.indexOf(needle, start);
      if (index < 0) break;
      final negated = _isNegated(text, index, index + needle.length);
      final existing = mentions[alias.key];
      if (existing != null && existing.negated != negated) {
        contradictoryKeys.add(alias.key);
      }
      if (existing == null || (existing.negated && !negated)) {
        mentions[alias.key] = SymptomMention(
          key: alias.key,
          phrase: alias.phrase,
          negated: negated,
        );
      }
      start = index + needle.length;
    }
  }

  final bpMatch = RegExp(r'(?<!\d)(\d{2,3})\s*(?:/|over)\s*(\d{2,3})(?!\d)',
          caseSensitive: false)
      .firstMatch(text);
  final weekMatch =
      RegExp(r'(\d{1,2})\s*(?:weeks?|wks?|सप्ताह|हफ्ते|आठवडे|आठवड्यांचे)')
          .firstMatch(text);

  return ParsedIntake(
    mentions: mentions.entries
        .map((entry) => SymptomMention(
              key: entry.value.key,
              phrase: entry.value.phrase,
              negated: entry.value.negated,
              contradictory: contradictoryKeys.contains(entry.key),
            ))
        .toList(),
    systolic: bpMatch == null ? null : int.tryParse(bpMatch.group(1)!),
    diastolic: bpMatch == null ? null : int.tryParse(bpMatch.group(2)!),
    pregnancyWeeks:
        weekMatch == null ? null : int.tryParse(weekMatch.group(1)!),
  );
}

String normalizeDigits(String value) {
  const devanagari = '०१२३४५६७८९';
  const latin = '0123456789';
  final output = StringBuffer();
  for (final rune in value.runes) {
    final character = String.fromCharCode(rune);
    final index = devanagari.indexOf(character);
    output.write(index < 0 ? character : latin[index]);
  }
  return output.toString();
}

bool _isNegated(String text, int start, int end) {
  final prefixStart =
      text.lastIndexOf(RegExp(r'[.!?;\n]'), start > 0 ? start - 1 : 0) + 1;
  final prefix = text.substring(prefixStart, start).trimRight();
  final suffixEnd = end + 18 < text.length ? end + 18 : text.length;
  final suffix = text.substring(end, suffixEnd).trimLeft();

  const prefixNegations = [
    'no',
    'not',
    'never',
    'without',
    "don't have",
    'do not have',
    'denies',
    'नहीं',
    'नही',
    'नाही',
    'नसून',
  ];
  const suffixNegations = ['नहीं', 'नही', 'नाही', 'नाहीये'];

  if (prefixNegations.any((word) =>
      RegExp(r'(?:^|\s)' + RegExp.escape(word) + r'\s*$', caseSensitive: false)
          .hasMatch(prefix))) {
    return true;
  }
  return suffixNegations.any((word) => suffix.startsWith(word));
}
