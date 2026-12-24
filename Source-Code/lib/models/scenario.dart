enum RiskLevel {
  low('Low risk'),
  medium('Moderate risk'),
  high('High risk');

  const RiskLevel(this.label);
  final String label;
}

class ScenarioOption {
  const ScenarioOption({
    required this.id,
    required this.label,
    required this.isRecommended,
    required this.riskLevel,
    required this.feedback,
  });

  final String id;
  final String label;
  final bool isRecommended;
  final RiskLevel riskLevel;
  final String feedback;
}

class EvacuationScenario {
  const EvacuationScenario({
    required this.id,
    required this.title,
    required this.context,
    required this.hazardType,
    required this.options,
  });

  final String id;
  final String title;
  final String context;
  final String hazardType;
  final List<ScenarioOption> options;
}
