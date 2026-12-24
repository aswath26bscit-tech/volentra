enum GuideSeverity {
  critical('Critical'),
  high('High'),
  moderate('Moderate');

  const GuideSeverity(this.label);
  final String label;
}

class ResponseStep {
  const ResponseStep({
    required this.order,
    required this.title,
    required this.instruction,
    this.isCritical = false,
  });

  final int order;
  final String title;
  final String instruction;
  final bool isCritical;
}

class ResponseGuide {
  const ResponseGuide({
    required this.id,
    required this.hazardType,
    required this.title,
    required this.summary,
    required this.severity,
    required this.steps,
    required this.doList,
    required this.dontList,
    this.lastReviewedAt,
  });

  final String id;
  final String hazardType;
  final String title;
  final String summary;
  final GuideSeverity severity;
  final List<ResponseStep> steps;
  final List<String> doList;
  final List<String> dontList;
  final DateTime? lastReviewedAt;

  ResponseGuide copyWith({DateTime? lastReviewedAt}) {
    return ResponseGuide(
      id: id,
      hazardType: hazardType,
      title: title,
      summary: summary,
      severity: severity,
      steps: steps,
      doList: doList,
      dontList: dontList,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }
}
