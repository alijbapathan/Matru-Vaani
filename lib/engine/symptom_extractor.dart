/// Pure-Dart multilingual symptom extractor with alias matching,
/// bounded fuzzy matching, negation detection, and JSON dictionary loading.
/// Suggestions MUST be reviewed/confirmed by the user before triage runs.

import 'dart:convert';

import 'bp_parser.dart';
import 'negation_detector.dart';
import 'normalizer.dart';

class SymptomAlias {
  const SymptomAlias(this.key, this.phrase);
  final String key;
  final String phrase;
}

class SymptomMention {
  const SymptomMention({
    required this.key,
    required this.phrase,
    required this.negated,
    this.contradictory = false,
    this.fuzzyMatched = false,
  });

  final String key;
  final String phrase;
  final bool negated;
  final bool contradictory;
  final bool fuzzyMatched;
}

class ExtractedIntake {
  const ExtractedIntake({
    required this.normalizedText,
    required this.mentions,
    required this.vitals,
    required this.elapsed,
  });

  final String normalizedText;
  final List<SymptomMention> mentions;
  final ParsedVitals vitals;
  final Duration elapsed;

  int? get systolic => vitals.systolic;
  int? get diastolic => vitals.diastolic;
  int? get pregnancyWeeks => vitals.pregnancyWeeks;
  bool get hasMeasurements => vitals.hasAnyMeasurement;

  List<String> get positiveKeys =>
      mentions.where((m) => !m.negated && !m.contradictory).map((m) => m.key).toList();
}

/// Default built-in aliases synchronized with `assets/data/aliases.json`.
/// Enables pure-Dart unit tests and fallback if asset loading is unavailable.
const List<SymptomAlias> defaultSymptomAliases = <SymptomAlias>[
  SymptomAlias('bleeding', 'heavy bleeding'),
  SymptomAlias('bleeding', 'vaginal bleeding'),
  SymptomAlias('bleeding', 'bleeding'),
  SymptomAlias('bleeding', 'spotting blood'),
  SymptomAlias('bleeding', 'अधिक रक्तस्राव'),
  SymptomAlias('bleeding', 'खून बहना'),
  SymptomAlias('bleeding', 'रक्तस्राव'),
  SymptomAlias('bleeding', 'जास्त रक्तस्राव'),
  SymptomAlias('bleeding', 'योनीतून रक्तस्राव'),
  SymptomAlias('bleeding', 'रक्तस्त्राव'),
  SymptomAlias('heavyMenstrualBleeding', 'heavy period'),
  SymptomAlias('heavyMenstrualBleeding', 'heavy menstrual bleeding'),
  SymptomAlias('heavyMenstrualBleeding', 'soaking pads'),
  SymptomAlias('heavyMenstrualBleeding', 'माहवारी में अधिक खून'),
  SymptomAlias('heavyMenstrualBleeding', 'जास्त मासिक पाळी'),
  SymptomAlias('heavyMenstrualBleeding', 'पाळीत जास्त रक्तस्राव'),
  SymptomAlias('severeHeadache', 'severe headache'),
  SymptomAlias('severeHeadache', 'bad headache'),
  SymptomAlias('severeHeadache', 'headache'),
  SymptomAlias('severeHeadache', 'तेज़ सिरदर्द'),
  SymptomAlias('severeHeadache', 'तेज सिरदर्द'),
  SymptomAlias('severeHeadache', 'सिरदर्द'),
  SymptomAlias('severeHeadache', 'तीव्र डोकेदुखी'),
  SymptomAlias('severeHeadache', 'डोकेदुखी'),
  SymptomAlias('blurredVision', 'blurred vision'),
  SymptomAlias('blurredVision', 'blurry vision'),
  SymptomAlias('blurredVision', 'धुंधली दृष्टि'),
  SymptomAlias('blurredVision', 'धुंधला दिखना'),
  SymptomAlias('blurredVision', 'अंधुक दिसणे'),
  SymptomAlias('blurredVision', 'अंधुक दिसते'),
  SymptomAlias('swelling', 'face swelling'),
  SymptomAlias('swelling', 'hand swelling'),
  SymptomAlias('swelling', 'swollen face'),
  SymptomAlias('swelling', 'swelling'),
  SymptomAlias('swelling', 'चेहरे में सूजन'),
  SymptomAlias('swelling', 'हाथ में सूजन'),
  SymptomAlias('swelling', 'सूजन'),
  SymptomAlias('swelling', 'चेहरा सुजणे'),
  SymptomAlias('swelling', 'हात सुजणे'),
  SymptomAlias('swelling', 'सूज'),
  SymptomAlias('fever', 'high fever'),
  SymptomAlias('fever', 'fever'),
  SymptomAlias('fever', 'तेज़ बुखार'),
  SymptomAlias('fever', 'बुखार'),
  SymptomAlias('fever', 'तीव्र ताप'),
  SymptomAlias('fever', 'ताप'),
  SymptomAlias('fainting', 'fainting'),
  SymptomAlias('fainting', 'fainted'),
  SymptomAlias('fainting', 'convulsions'),
  SymptomAlias('fainting', 'seizure'),
  SymptomAlias('fainting', 'fits'),
  SymptomAlias('fainting', 'बेहोशी'),
  SymptomAlias('fainting', 'दौरे'),
  SymptomAlias('fainting', 'बेशुद्धी'),
  SymptomAlias('fainting', 'झटके'),
  SymptomAlias('pain', 'severe abdominal pain'),
  SymptomAlias('pain', 'severe stomach pain'),
  SymptomAlias('pain', 'abdominal pain'),
  SymptomAlias('pain', 'stomach pain'),
  SymptomAlias('pain', 'पेट में तेज़ दर्द'),
  SymptomAlias('pain', 'तेज पेट दर्द'),
  SymptomAlias('pain', 'पेट दर्द'),
  SymptomAlias('pain', 'तीव्र पोटदुखी'),
  SymptomAlias('pain', 'पोटदुखी'),
  SymptomAlias('vomiting', 'persistent vomiting'),
  SymptomAlias('vomiting', 'vomiting'),
  SymptomAlias('vomiting', 'लगातार उल्टी'),
  SymptomAlias('vomiting', 'उल्टी'),
  SymptomAlias('vomiting', 'सतत उलट्या'),
  SymptomAlias('vomiting', 'उलट्या'),
  SymptomAlias('breathless', 'difficulty breathing'),
  SymptomAlias('breathless', 'shortness of breath'),
  SymptomAlias('breathless', 'breathless'),
  SymptomAlias('breathless', 'सांस लेने में कठिनाई'),
  SymptomAlias('breathless', 'सांस फूलना'),
  SymptomAlias('breathless', 'श्वास घेण्यास त्रास'),
  SymptomAlias('breathless', 'धाप लागणे'),
  SymptomAlias('reducedFetalMovement', 'reduced fetal movement'),
  SymptomAlias('reducedFetalMovement', 'baby not moving'),
  SymptomAlias('reducedFetalMovement', 'बच्चे की हलचल कम'),
  SymptomAlias('reducedFetalMovement', 'शिशु की हलचल कम'),
  SymptomAlias('reducedFetalMovement', 'बाळाची हालचाल कमी'),
  SymptomAlias('reducedFetalMovement', 'बाळ हलत नाही'),
  SymptomAlias('fluidLeakage', 'fluid leakage'),
  SymptomAlias('fluidLeakage', 'water leaking'),
  SymptomAlias('fluidLeakage', 'पानी छूटना'),
  SymptomAlias('fluidLeakage', 'तरल रिसाव'),
  SymptomAlias('fluidLeakage', 'पाणी जाणे'),
  SymptomAlias('fluidLeakage', 'पाण्याचा स्राव'),
  SymptomAlias('dizziness', 'dizziness'),
  SymptomAlias('dizziness', 'dizzy'),
  SymptomAlias('dizziness', 'चक्कर आना'),
  SymptomAlias('dizziness', 'चक्कर'),
  SymptomAlias('dizziness', 'चक्कर येणे'),
  SymptomAlias('weakness', 'severe weakness'),
  SymptomAlias('weakness', 'weakness'),
  SymptomAlias('weakness', 'fatigue'),
  SymptomAlias('weakness', 'कमजोरी'),
  SymptomAlias('weakness', 'थकान'),
  SymptomAlias('weakness', 'अशक्तपणा'),
  SymptomAlias('weakness', 'थकवा'),
  SymptomAlias('burningUrine', 'burning urine'),
  SymptomAlias('burningUrine', 'painful urination'),
  SymptomAlias('burningUrine', 'पेशाब में जलन'),
  SymptomAlias('burningUrine', 'लघवीत जळजळ'),
  SymptomAlias('paleSkin', 'pale skin'),
  SymptomAlias('paleSkin', 'anemia'),
  SymptomAlias('paleSkin', 'पीलापन'),
  SymptomAlias('paleSkin', 'फिकटपणा'),
  SymptomAlias('foulDischarge', 'foul discharge'),
  SymptomAlias('foulDischarge', 'बदबूदार स्राव'),
  SymptomAlias('foulDischarge', 'दुर्गंधीयुक्त स्राव'),
  SymptomAlias('chestPain', 'chest pain'),
  SymptomAlias('chestPain', 'सीने में दर्द'),
  SymptomAlias('chestPain', 'छातीत दुखणे'),
  SymptomAlias('painfulPeriod', 'painful period'),
  SymptomAlias('painfulPeriod', 'period cramps'),
  SymptomAlias('painfulPeriod', 'माहवारी में दर्द'),
  SymptomAlias('painfulPeriod', 'पाळीतील वेदना'),
  SymptomAlias('irregularPeriod', 'irregular period'),
  SymptomAlias('irregularPeriod', 'missed period'),
  SymptomAlias('irregularPeriod', 'अनियमित माहवारी'),
  SymptomAlias('irregularPeriod', 'अनियमित मासिक पाळी'),
];

List<SymptomAlias> parseAliasesJson(String jsonSource) {
  final decoded = jsonDecode(jsonSource) as Map<String, dynamic>;
  final symptoms = decoded['symptoms'] as List<dynamic>? ?? const [];
  final result = <SymptomAlias>[];
  for (final item in symptoms) {
    final map = item as Map<String, dynamic>;
    final key = map['key'] as String?;
    final aliasesMap = map['aliases'] as Map<String, dynamic>?;
    if (key == null || aliasesMap == null) continue;
    for (final langList in aliasesMap.values) {
      if (langList is List<dynamic>) {
        for (final phrase in langList) {
          if (phrase is String && phrase.trim().isNotEmpty) {
            result.add(SymptomAlias(key, phrase.trim()));
          }
        }
      }
    }
  }
  return result.isEmpty ? defaultSymptomAliases : result;
}

ExtractedIntake extractSymptoms(
  String source, {
  List<SymptomAlias> aliases = defaultSymptomAliases,
}) {
  final sw = Stopwatch()..start();
  final text = normalizeText(source);
  final mentions = <String, SymptomMention>{};
  final contradictoryKeys = <String>{};

  // Prefer longer aliases first so specific terms win cleanly.
  final sortedAliases = [...aliases]
    ..sort((a, b) => b.phrase.length.compareTo(a.phrase.length));

  for (final alias in sortedAliases) {
    final needle = alias.phrase.toLowerCase();
    var start = 0;
    while (true) {
      final index = text.indexOf(needle, start);
      if (index < 0) break;
      final negated = isNegatedInClause(text, index, index + needle.length);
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

  // Bounded fuzzy match for Latin single-word typos (distance <= 1 for len >= 6).
  // Never overrides an existing exact or negated match.
  final tokens = text.split(RegExp(r'[\s.,!?;:\-]+')).where((t) => t.length >= 6).toList();
  for (final alias in sortedAliases) {
    if (mentions.containsKey(alias.key)) continue;
    final needle = alias.phrase.toLowerCase();
    if (needle.contains(' ') || needle.length < 6 || !_isAscii(needle)) continue;
    for (final token in tokens) {
      if (!_isAscii(token)) continue;
      if ((token.length - needle.length).abs() > 1) continue;
      if (_levenshtein(token, needle) == 1) {
        final index = text.indexOf(token);
        final negated = index >= 0 && isNegatedInClause(text, index, index + token.length);
        mentions[alias.key] = SymptomMention(
          key: alias.key,
          phrase: alias.phrase,
          negated: negated,
          fuzzyMatched: true,
        );
        break;
      }
    }
  }

  final vitals = parseVitals(source);
  sw.stop();

  return ExtractedIntake(
    normalizedText: text,
    mentions: mentions.entries
        .map(
          (entry) => SymptomMention(
            key: entry.value.key,
            phrase: entry.value.phrase,
            negated: entry.value.negated,
            contradictory: contradictoryKeys.contains(entry.key),
            fuzzyMatched: entry.value.fuzzyMatched,
          ),
        )
        .toList(),
    vitals: vitals,
    elapsed: sw.elapsed,
  );
}

bool _isAscii(String value) => value.codeUnits.every((c) => c < 128);

int _levenshtein(String a, String b) {
  final m = a.length;
  final n = b.length;
  final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
  for (var i = 0; i <= m; i++) {
    dp[i][0] = i;
  }
  for (var j = 0; j <= n; j++) {
    dp[0][j] = j;
  }
  for (var i = 1; i <= m; i++) {
    for (var j = 1; j <= n; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final del = dp[i - 1][j] + 1;
      final ins = dp[i][j - 1] + 1;
      final sub = dp[i - 1][j - 1] + cost;
      dp[i][j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
    }
  }
  return dp[m][n];
}
