import 'package:flutter_test/flutter_test.dart';
import 'package:matru_vaani/engine/bp_parser.dart';
import 'package:matru_vaani/engine/normalizer.dart';
import 'package:matru_vaani/engine/symptom_extractor.dart';

void main() {
  group('Normalizer & BP Parser', () {
    test('Converts Devanagari digits to Latin', () {
      expect(normalizeDigits('१६०/११०'), '160/110');
      expect(normalizeDigits('२८ आठवडे'), '28 आठवडे');
    });

    test('Parses valid BP with slash and over', () {
      final a = parseVitals('BP 145/92 today');
      expect(a.hasValidBp, isTrue);
      expect(a.systolic, 145);
      expect(a.diastolic, 92);

      final b = parseVitals('bp १६० over १०५');
      expect(b.hasValidBp, isTrue);
      expect(b.systolic, 160);
      expect(b.diastolic, 105);
    });

    test('Flags invalid BP where diastolic >= systolic', () {
      final invalid = parseVitals('BP 90/140');
      expect(invalid.hasValidBp, isFalse);
      expect(invalid.invalidBp, isTrue);
    });

    test('Parses pregnancy weeks and months in EN/HI/MR', () {
      expect(parseVitals('28 weeks pregnant').pregnancyWeeks, 28);
      expect(parseVitals('३२ आठवडे').pregnancyWeeks, 32);
      expect(parseVitals('7 months').pregnancyWeeks, 28);
      expect(parseVitals('६ महीने').pregnancyWeeks, 24);
    });

    test('Parses symptom duration in days', () {
      expect(parseVitals('fever for 3 days').symptomDurationDays, 3);
      expect(parseVitals('ताप २ दिवस').symptomDurationDays, 2);
    });
  });

  group('Multilingual Symptom Extractor & Negation', () {
    test('Marathi negation "मला रक्तस्राव नाही" is negated', () {
      final res = extractSymptoms('मला रक्तस्राव नाही');
      final bleeding = res.mentions.firstWhere((m) => m.key == 'bleeding');
      expect(bleeding.negated, isTrue);
      expect(res.positiveKeys, isNot(contains('bleeding')));
    });

    test('Hindi negation "रक्तस्राव नहीं है, तेज़ सिरदर्द है" scopes per clause', () {
      final res = extractSymptoms('रक्तस्राव नहीं है, तेज़ सिरदर्द है');
      final bleeding = res.mentions.firstWhere((m) => m.key == 'bleeding');
      final headache = res.mentions.firstWhere((m) => m.key == 'severeHeadache');
      expect(bleeding.negated, isTrue);
      expect(headache.negated, isFalse);
    });

    test('English negation "no bleeding, blurred vision" scopes per clause', () {
      final res = extractSymptoms('no bleeding, blurred vision');
      expect(res.positiveKeys, contains('blurredVision'));
      expect(res.positiveKeys, isNot(contains('bleeding')));
    });

    test('Contradictory mention is flagged', () {
      final res = extractSymptoms('no bleeding. heavy bleeding today.');
      final bleeding = res.mentions.firstWhere((m) => m.key == 'bleeding');
      expect(bleeding.contradictory, isTrue);
    });

    test('Fuzzy match catches minor Latin typo without overriding negation', () {
      final res = extractSymptoms('having bleedng since morning');
      final match = res.mentions.firstWhere((m) => m.key == 'bleeding');
      expect(match.fuzzyMatched, isTrue);
      expect(match.negated, isFalse);
    });
  });
}
