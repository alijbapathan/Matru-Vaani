/// Bilingual A4 referral slip formatter (Spec Sec 8, Screen 11).
/// Produces clean plain text (copy/share) and printable A4 HTML (Save as PDF).

import '../engine/risk_engine.dart';

class ReferralSlipData {
  const ReferralSlipData({
    required this.patientReference,
    required this.patientCategory,
    required this.assessedAt,
    required this.tier,
    required this.symptoms,
    required this.measurements,
    required this.matchedRuleIds,
    required this.guidance,
    required this.guidelineIds,
    required this.language,
    this.facilityName,
    this.facilityAddress,
    this.facilityPhone,
    this.workerNote,
  });

  final String patientReference;
  final String patientCategory;
  final DateTime assessedAt;
  final Tier tier;
  final List<String> symptoms;
  final String measurements;
  final List<String> matchedRuleIds;
  final String guidance;
  final List<String> guidelineIds;
  final String language;
  final String? facilityName;
  final String? facilityAddress;
  final String? facilityPhone;
  final String? workerNote;
}

String formatReferralSlipText(ReferralSlipData data) {
  final dateStr =
      '${data.assessedAt.day.toString().padLeft(2, '0')}/${data.assessedAt.month.toString().padLeft(2, '0')}/${data.assessedAt.year} '
      '${data.assessedAt.hour.toString().padLeft(2, '0')}:${data.assessedAt.minute.toString().padLeft(2, '0')}';
  final tierLabel = switch (data.tier) {
    Tier.red => 'RED — URGENT / आपातकालीन / तात्काळ',
    Tier.yellow => 'YELLOW — ASSESSMENT ADVISED / जाँच की सलाह / तपासणीचा सल्ला',
    Tier.green => 'GREEN — ROUTINE FOLLOW-UP / नियमित जाँच / नियमित तपासणी',
    Tier.unknown => 'UNKNOWN — MORE INFO NEEDED / अधिक जानकारी / अधिक माहिती',
  };

  final buf = StringBuffer()
    ..writeln('========================================')
    ..writeln('MATRU-VAANI REFERRAL SLIP (A4 DRAFT)')
    ..writeln('========================================')
    ..writeln('Date / दिनांक: $dateStr')
    ..writeln('Patient Ref ID / संदर्भ क्र.: ${data.patientReference}')
    ..writeln('Category / श्रेणी: ${data.patientCategory}')
    ..writeln('Risk Tier / जोखिम स्तर: $tierLabel')
    ..writeln('----------------------------------------')
    ..writeln(
        'Confirmed Symptoms / लक्षणे: ${data.symptoms.isEmpty ? 'None listed' : data.symptoms.join(', ')}')
    ..writeln('Measurements / मोजमाप: ${data.measurements}')
    ..writeln('Matched Rule IDs: ${data.matchedRuleIds.join(', ')}')
    ..writeln(
        'Guideline Refs: ${data.guidelineIds.isEmpty ? 'Not used (RED bypass)' : data.guidelineIds.join(', ')}')
    ..writeln('----------------------------------------')
    ..writeln('Guidance / मार्गदर्शन:')
    ..writeln(data.guidance);

  if (data.facilityName != null && data.facilityName!.trim().isNotEmpty) {
    buf
      ..writeln('----------------------------------------')
      ..writeln('Referral Facility / रेफरल केंद्र: ${data.facilityName}')
      ..writeln('Address: ${data.facilityAddress ?? '—'}')
      ..writeln('Phone: ${data.facilityPhone ?? '—'}');
  } else {
    buf
      ..writeln('----------------------------------------')
      ..writeln('Emergency Ambulance: 108 (India National Emergency)');
  }

  if (data.workerNote != null && data.workerNote!.trim().isNotEmpty) {
    buf.writeln('ASHA/ANM Note: ${data.workerNote}');
  }

  buf
    ..writeln('----------------------------------------')
    ..writeln(
        'DISCLAIMER: Matru-Vaani is a referral aid prototype. It does not diagnose, prescribe, or replace qualified medical care.')
    ..writeln(
        'अस्वीकरण: मातृ-वाणी एक रेफरल सहायता प्रोटोटाइप है। यह निदान या उपचार का विकल्प नहीं है।');

  return buf.toString();
}
