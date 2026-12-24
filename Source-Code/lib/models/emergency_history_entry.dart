enum EmergencyHistoryCategory {
  evacuation('Evacuation'),
  fireDrill('Fire Drill'),
  medical('Medical'),
  powerOutage('Power Outage'),
  hazard('Hazard'),
  allClear('All Clear');

  const EmergencyHistoryCategory(this.label);
  final String label;
}

enum EmergencyHistoryOutcome {
  completed('Completed'),
  resolved('Resolved'),
  escalated('Escalated');

  const EmergencyHistoryOutcome(this.label);
  final String label;
}

class EmergencyHistoryEntry {
  const EmergencyHistoryEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.outcome,
    required this.location,
    required this.summary,
    required this.occurredAt,
    this.durationMinutes,
    this.evacueesCount,
    this.recordedBy = 'Safety Team',
  });

  final String id;
  final String title;
  final EmergencyHistoryCategory category;
  final EmergencyHistoryOutcome outcome;
  final String location;
  final String summary;
  final DateTime occurredAt;
  final int? durationMinutes;
  final int? evacueesCount;
  final String recordedBy;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category.name,
      'outcome': outcome.name,
      'location': location,
      'summary': summary,
      'occurredAt': occurredAt.toIso8601String(),
      'durationMinutes': durationMinutes,
      'evacueesCount': evacueesCount,
      'recordedBy': recordedBy,
    };
  }

  factory EmergencyHistoryEntry.fromJson(Map<String, dynamic> json) {
    final categoryName =
        json['category'] as String? ?? EmergencyHistoryCategory.fireDrill.name;
    final outcomeName =
        json['outcome'] as String? ?? EmergencyHistoryOutcome.resolved.name;
    return EmergencyHistoryEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: EmergencyHistoryCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => EmergencyHistoryCategory.fireDrill,
      ),
      outcome: EmergencyHistoryOutcome.values.firstWhere(
        (value) => value.name == outcomeName,
        orElse: () => EmergencyHistoryOutcome.resolved,
      ),
      location: json['location'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      occurredAt: DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
          DateTime.now(),
      durationMinutes: json['durationMinutes'] as int?,
      evacueesCount: json['evacueesCount'] as int?,
      recordedBy: json['recordedBy'] as String? ?? 'Safety Team',
    );
  }
}
