import 'package:flutter_test/flutter_test.dart';
import 'package:matru_vaani/engine/risk_engine.dart';

void main() {
  group('Deterministic Rule Engine', () {
    test('Empty input with no BP returns UNKNOWN (never GREEN)', () {
      final res = assess({});
      expect(res.tier, Tier.unknown);
      expect(res.reasons, contains('INPUT-01'));
      expect(res.missingVitals, isNotEmpty);
    });

    test('Confirming none WITHOUT BP still returns UNKNOWN', () {
      final res = assess({'none'}, confirmNoSymptoms: true);
      expect(res.tier, Tier.unknown);
      expect(res.missingVitals.any((m) => m.contains('Blood pressure')), isTrue);
    });

    test('Confirming none WITH normal BP < 140/90 returns GREEN', () {
      final res = assess(
        {},
        systolic: 118,
        diastolic: 76,
        pregnancyWeeks: 24,
        confirmNoSymptoms: true,
      );
      expect(res.tier, Tier.green);
      expect(res.reasons, contains('CAND-G-01'));
      expect(res.llmBypassed, isFalse);
    });

    test('Severe hypertension BP 160/110 triggers RED and bypasses LLM', () {
      final res = assess({}, systolic: 162, diastolic: 98);
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-01'));
      expect(res.llmBypassed, isTrue);
    });

    test('Severe diastolic BP >= 110 triggers RED', () {
      final res = assess({}, systolic: 138, diastolic: 112);
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-01'));
      expect(res.llmBypassed, isTrue);
    });

    test('Elevated BP 140/90 WITH headache triggers RED (CAND-R-02)', () {
      final res = assess({'severeHeadache'}, systolic: 145, diastolic: 92);
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-02'));
      expect(res.llmBypassed, isTrue);
    });

    test('Elevated BP 140/90 WITHOUT danger symptoms triggers YELLOW', () {
      final res = assess({}, systolic: 142, diastolic: 88);
      expect(res.tier, Tier.yellow);
      expect(res.reasons, contains('CAND-Y-01'));
      expect(res.llmBypassed, isFalse);
    });

    test('Bleeding triggers RED (CAND-R-04) and bypasses LLM', () {
      final res = assess({'bleeding'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-04'));
      expect(res.llmBypassed, isTrue);
    });

    test('Convulsions/fainting triggers RED (CAND-R-03)', () {
      final res = assess({'fainting'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-03'));
    });

    test('Reduced fetal movement triggers RED (CAND-R-05)', () {
      final res = assess({'reducedFetalMovement'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-05'));
    });

    test('Fluid leakage triggers RED (CAND-R-06)', () {
      final res = assess({'fluidLeakage'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-06'));
    });

    test('Difficulty breathing triggers RED (CAND-R-07)', () {
      final res = assess({'breathless'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-07'));
    });

    test('Severe abdominal pain triggers RED (CAND-R-08)', () {
      final res = assess({'pain'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-08'));
    });

    test('Severe headache + blurred vision triggers RED (CAND-R-09)', () {
      final res = assess({'severeHeadache', 'blurredVision'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-09'));
    });

    test('Severe headache + swelling triggers RED (CAND-R-10)', () {
      final res = assess({'severeHeadache', 'swelling'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-10'));
    });

    test('Heavy menstrual bleeding triggers RED (CAND-R-11)', () {
      final res = assess({'heavyMenstrualBleeding'});
      expect(res.tier, Tier.red);
      expect(res.reasons, contains('CAND-R-11'));
    });

    test('Fever alone triggers YELLOW (not RED)', () {
      final res = assess({'fever'});
      expect(res.tier, Tier.yellow);
      expect(res.llmBypassed, isFalse);
    });

    test('RED takes priority over YELLOW when both match', () {
      final res = assess({'fever', 'bleeding'});
      expect(res.tier, Tier.red);
      expect(res.llmBypassed, isTrue);
    });

    test('Marathi & Hindi localized guidance returned for RED', () {
      final hi = assess({'bleeding'}, language: 'Hindi');
      final mr = assess({'bleeding'}, language: 'Marathi');
      expect(hi.guidance, contains('108'));
      expect(mr.guidance, contains('108'));
      expect(hi.guidance, contains('रक्तस्राव'));
      expect(mr.guidance, contains('रक्तस्राव'));
    });
  });
}
