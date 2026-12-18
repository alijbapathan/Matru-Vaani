// Backward-compatible wrapper around the modular symptom extractor and vital parser.

import 'normalizer.dart' as norm;
import 'symptom_extractor.dart';

export 'bp_parser.dart' show ParsedVitals, parseVitals;
export 'symptom_extractor.dart'
    show SymptomMention, SymptomAlias, defaultSymptomAliases, parseAliasesJson;

class ParsedIntake {
  const ParsedIntake({
    required this.mentions,
    this.systolic,
    this.diastolic,
    this.invalidBp = false,
    this.rawBpText,
    this.pregnancyWeeks,
    this.symptomDurationDays,
    this.elapsed = Duration.zero,
  });

  final List<SymptomMention> mentions;
  final int? systolic;
  final int? diastolic;
  final bool invalidBp;
  final String? rawBpText;
  final int? pregnancyWeeks;
  final int? symptomDurationDays;
  final Duration elapsed;

  bool get hasMeasurements => systolic != null || pregnancyWeeks != null || symptomDurationDays != null;
}

ParsedIntake parseIntake(String source, {List<SymptomAlias> aliases = defaultSymptomAliases}) {
  final extracted = extractSymptoms(source, aliases: aliases);
  return ParsedIntake(
    mentions: extracted.mentions,
    systolic: extracted.vitals.systolic,
    diastolic: extracted.vitals.diastolic,
    invalidBp: extracted.vitals.invalidBp,
    rawBpText: extracted.vitals.rawBpText,
    pregnancyWeeks: extracted.vitals.pregnancyWeeks,
    symptomDurationDays: extracted.vitals.symptomDurationDays,
    elapsed: extracted.elapsed,
  );
}

String normalizeDigits(String value) => norm.normalizeDigits(value);
