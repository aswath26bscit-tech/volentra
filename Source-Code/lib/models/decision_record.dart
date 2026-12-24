enum DecisionType {
  scenario('Scenario'),
  guideReviewed('Guide Reviewed'),
  checklistMilestone('Milestone');

  const DecisionType(this.label);
  final String label;
}

class DecisionRecord {
  const DecisionRecord({
    required this.id,
    required this.type,
    required this.refId,
    required this.title,
    required this.selectedOption,
    required this.outcomeNote,
    required this.wasRecommended,
    required this.recordedAt,
  });

  final String id;
  final DecisionType type;
  final String refId;
  final String title;
  final String selectedOption;
  final String outcomeNote;
  final bool wasRecommended;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'refId': refId,
      'title': title,
      'selectedOption': selectedOption,
      'outcomeNote': outcomeNote,
      'wasRecommended': wasRecommended,
      'recordedAt': recordedAt.toIso8601String(),
    };
  }

  factory DecisionRecord.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? DecisionType.scenario.name;
    final parsedType = DecisionType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => DecisionType.scenario,
    );
    return DecisionRecord(
      id: json['id'] as String? ?? '',
      type: parsedType,
      refId: json['refId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      selectedOption: json['selectedOption'] as String? ?? '',
      outcomeNote: json['outcomeNote'] as String? ?? '',
      wasRecommended: json['wasRecommended'] == true,
      recordedAt: DateTime.tryParse(json['recordedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
