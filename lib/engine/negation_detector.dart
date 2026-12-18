/// Pure-Dart multilingual negation detection (English, Hindi, Marathi).
/// Ensures negated phrases like "मला रक्तस्राव नाही" or "no bleeding"
/// are never misinterpreted as positive danger signs.

const _prefixNegations = <String>[
  'no',
  'not',
  'never',
  'without',
  'negative for',
  "don't have",
  'do not have',
  'no history of',
  'denies',
  'nahi',
  'naahi',
  'नहीं',
  'नही',
  'नाही',
  'नसून',
  'बिना',
];

const _suffixNegations = <String>[
  'नहीं',
  'नही',
  'नाही',
  'नाहीये',
  'नहीं है',
  'नही है',
  'नाही आहे',
  'nahi',
  'naahi',
  'absent',
  'ruled out',
];

/// Returns true if the match `[start, end)` in normalized `text` appears negated
/// within its local clause.
bool isNegatedInClause(String text, int start, int end) {
  final boundary = RegExp(r'[.!?;\n,]');
  var prefixStart = 0;
  for (var i = start - 1; i >= 0; i--) {
    if (boundary.hasMatch(text[i])) {
      prefixStart = i + 1;
      break;
    }
  }
  var suffixEnd = text.length;
  for (var i = end; i < text.length; i++) {
    if (boundary.hasMatch(text[i])) {
      suffixEnd = i;
      break;
    }
  }

  final prefix = text.substring(prefixStart, start).trimRight();
  final suffix = text.substring(end, suffixEnd).trimLeft();

  // Keep only a short trailing window so distant "no" does not negate a later symptom.
  final prefixWindow = prefix.length > 32 ? prefix.substring(prefix.length - 32) : prefix;
  final suffixWindow = suffix.length > 24 ? suffix.substring(0, 24) : suffix;

  for (final word in _prefixNegations) {
    final pattern = RegExp(
      r'(?:^|\s)' + RegExp.escape(word) + r'(?:\s+\S+){0,2}\s*$',
      caseSensitive: false,
    );
    if (pattern.hasMatch(prefixWindow)) {
      return true;
    }
  }

  for (final word in _suffixNegations) {
    if (suffixWindow.startsWith(word)) {
      return true;
    }
  }

  return false;
}
