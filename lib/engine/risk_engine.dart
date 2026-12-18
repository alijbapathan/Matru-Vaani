/// Prototype rule evaluator. These demo patterns have not been reviewed by a
/// clinician and must not be presented as a validated triage protocol.
enum Tier { red, yellow, green, unknown }

class RiskResult {
  const RiskResult(this.tier, this.reasons, this.guidance);

  final Tier tier;
  final List<String> reasons;
  final String guidance;
}

RiskResult assess(Set<String> keys) {
  final all = {...keys};
  if (all.contains('none')) {
    return const RiskResult(Tier.unknown, ['INPUT-02'],
        'Please clarify which symptoms and measurements were checked. Missing information cannot be treated as low risk.');
  }

  const rules = <String, Set<String>>{
    'DEMO-R-01': {'bleeding'},
    'DEMO-R-02': {'fainting'},
    'DEMO-R-03': {'breathless'},
    'DEMO-R-04': {'pain'},
    'DEMO-R-05': {'severeHeadache', 'blurredVision'},
    'DEMO-R-06': {'severeHeadache', 'swelling'},
  };
  final matched = <String>[];
  for (final rule in rules.entries) {
    if (rule.value.every(all.contains)) matched.add(rule.key);
  }
  if (matched.isNotEmpty) {
    return RiskResult(Tier.red, matched,
        'A prototype danger pattern was selected. Arrange immediate medical assessment. Call 108 for emergency help.');
  }
  if (all.isEmpty) {
    return const RiskResult(Tier.unknown, ['INPUT-01'],
        'Please select or describe at least one symptom. Missing information cannot be treated as low risk.');
  }
  return const RiskResult(Tier.yellow, ['DEMO-R-OTHER'],
      'Please contact an ANM or PHC for assessment. Seek urgent care if symptoms worsen.');
}
