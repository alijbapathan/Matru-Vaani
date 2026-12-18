/// Pure-Dart parser for blood pressure, pregnancy duration, symptom duration,
/// and bleeding quantity in English, Hindi, and Marathi.
/// Supports both Latin and Devanagari numerals.

import 'normalizer.dart';

class ParsedVitals {
  const ParsedVitals({
    this.systolic,
    this.diastolic,
    this.invalidBp = false,
    this.rawBpText,
    this.pregnancyWeeks,
    this.symptomDurationDays,
    this.heavyBleedingMentioned = false,
  });

  final int? systolic;
  final int? diastolic;
  final bool invalidBp;
  final String? rawBpText;
  final int? pregnancyWeeks;
  final int? symptomDurationDays;
  final bool heavyBleedingMentioned;

  bool get hasValidBp => systolic != null && diastolic != null && !invalidBp;
  bool get hasAnyMeasurement =>
      hasValidBp ||
      pregnancyWeeks != null ||
      symptomDurationDays != null ||
      heavyBleedingMentioned;

  String formattedSummary() {
    final parts = <String>[];
    if (hasValidBp) {
      parts.add('BP $systolic/$diastolic mmHg');
    } else if (invalidBp && rawBpText != null) {
      parts.add('Invalid BP ($rawBpText)');
    }
    if (pregnancyWeeks != null) {
      parts.add('$pregnancyWeeks weeks');
    }
    if (symptomDurationDays != null) {
      parts.add('Duration: $symptomDurationDays day(s)');
    }
    return parts.isEmpty ? 'Not entered' : parts.join(' • ');
  }
}

ParsedVitals parseVitals(String source) {
  final text = normalizeText(source);

  int? systolic;
  int? diastolic;
  bool invalidBp = false;
  String? rawBpText;

  final bpRegex = RegExp(
    r'(?<!\d)(\d{2,3})\s*(?:/|over|बाय|भागे)\s*(\d{2,3})(?!\d)',
    caseSensitive: false,
  );
  final bpMatch = bpRegex.firstMatch(text);
  if (bpMatch != null) {
    rawBpText = bpMatch.group(0);
    final sys = int.tryParse(bpMatch.group(1)!);
    final dia = int.tryParse(bpMatch.group(2)!);
    if (sys != null &&
        dia != null &&
        sys >= 50 &&
        sys <= 260 &&
        dia >= 30 &&
        dia <= 180 &&
        sys > dia) {
      systolic = sys;
      diastolic = dia;
    } else {
      invalidBp = true;
    }
  }

  int? pregnancyWeeks;
  final weekMatch = RegExp(
    r'(?<!\d)(\d{1,2})\s*(?:weeks?|wks?|सप्ताह|हफ्ते|हफ़्ते|आठवडे|आठवड्यांचे)',
    caseSensitive: false,
  ).firstMatch(text);
  if (weekMatch != null) {
    final weeks = int.tryParse(weekMatch.group(1)!);
    if (weeks != null && weeks >= 1 && weeks <= 45) {
      pregnancyWeeks = weeks;
    }
  } else {
    final monthMatch = RegExp(
      r'(?<!\d)(\d{1,2})\s*(?:months?|mos?|महीने|महिने|महिना|माह)',
      caseSensitive: false,
    ).firstMatch(text);
    if (monthMatch != null) {
      final months = int.tryParse(monthMatch.group(1)!);
      if (months != null && months >= 1 && months <= 10) {
        pregnancyWeeks = months * 4;
      }
    }
  }

  int? durationDays;
  final dayMatch = RegExp(
    r'(?<!\d)(\d{1,3})\s*(?:days?|दिन|दिवस)',
    caseSensitive: false,
  ).firstMatch(text);
  if (dayMatch != null) {
    durationDays = int.tryParse(dayMatch.group(1)!);
  }

  final heavyBleedingMentioned = RegExp(
    r'(soaking\s+\d*\s*pads?|heavy\s+period|अधिक\s+पैड|जास्त\s+पॅड|खूप\s+रक्तस्राव|अधिक\s+रक्तस्राव)',
    caseSensitive: false,
  ).hasMatch(text);

  return ParsedVitals(
    systolic: systolic,
    diastolic: diastolic,
    invalidBp: invalidBp,
    rawBpText: rawBpText,
    pregnancyWeeks: pregnancyWeeks,
    symptomDurationDays: durationDays,
    heavyBleedingMentioned: heavyBleedingMentioned,
  );
}
