import 'package:flutter_test/flutter_test.dart';
import 'package:matru_vaani/engine/risk_engine.dart';
import 'package:matru_vaani/services/llm_service.dart';
import 'package:matru_vaani/services/referral_slip.dart';
import 'package:matru_vaani/services/retrieval_service.dart';

void main() {
  group('Offline Retrieval', () {
    test('Retrieves matching English chunk for fever', () {
      final out = retrieveGuidelines(
        symptomKeys: {'fever'},
        language: 'English',
      );
      expect(out.chunks, isNotEmpty);
      expect(out.chunkIds.first, 'GL-FEV-02');
    });

    test('Retrieves Marathi chunk for headache/swelling', () {
      final out = retrieveGuidelines(
        symptomKeys: {'severeHeadache', 'swelling'},
        language: 'Marathi',
      );
      expect(out.chunks, isNotEmpty);
      expect(out.chunkIds.first, 'GL-ANC-01-MR');
    });
  });

  group('LLM JSON Validator', () {
    const service = LocalLlmService();

    test('Rejects unsafe diagnosing/prescribing JSON with fake guideline ID', () {
      const bad = '''
      {
        "summary": "You are diagnosed with infection. Take 500mg antibiotic.",
        "home_care": [],
        "visit_phc_when": "Never",
        "warning_signs": [],
        "followup_questions": [],
        "guideline_ids": ["FAKE-999"]
      }
      ''';
      final res = service.validateJsonOutput(
        bad,
        allowedGuidelineIds: {'GL-FEV-02'},
      );
      expect(res.valid, isFalse);
      expect(res.reasons.any((r) => r.contains('Unverified guideline ID')), isTrue);
      expect(res.reasons.any((r) => r.contains('Unsafe advice')), isTrue);
    });

    test('Accepts valid schema-compliant grounded JSON', () {
      const good = '''
      {
        "summary": "Please consult your nearest ANM or PHC for assessment.",
        "home_care": ["Rest", "Drink clean water"],
        "visit_phc_when": "Today or tomorrow",
        "warning_signs": ["Heavy bleeding"],
        "followup_questions": ["How many days of fever?"],
        "guideline_ids": ["GL-FEV-02"]
      }
      ''';
      final res = service.validateJsonOutput(
        good,
        allowedGuidelineIds: {'GL-FEV-02'},
      );
      expect(res.valid, isTrue);
      expect(res.reasons, isEmpty);
    });
  });

  group('Referral Slip Formatter', () {
    test('Includes disclaimer, tier, rule IDs, and 108 fallback', () {
      final text = formatReferralSlipText(
        ReferralSlipData(
          patientReference: 'MV-101',
          patientCategory: 'Pregnant woman',
          assessedAt: DateTime(2026, 12, 18, 22, 30),
          tier: Tier.red,
          symptoms: const ['Heavy bleeding'],
          measurements: 'BP 160/105 mmHg',
          matchedRuleIds: const ['CAND-R-01', 'CAND-R-04'],
          guidance: 'Immediate referral required.',
          guidelineIds: const [],
          language: 'Marathi',
        ),
      );
      expect(text, contains('MV-101'));
      expect(text, contains('CAND-R-04'));
      expect(text, contains('108'));
      expect(text, contains('DISCLAIMER'));
    });
  });
}
