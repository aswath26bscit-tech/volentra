enum IncidentType {
  fire('Fire / Smoke'),
  blockedExit('Blocked Exit'),
  electrical('Electrical Hazard'),
  medical('Medical'),
  spill('Spill / Slip'),
  security('Security'),
  other('Other');

  const IncidentType(this.label);
  final String label;
}

enum IncidentSeverity {
  critical('Critical'),
  high('High'),
  moderate('Moderate');

  const IncidentSeverity(this.label);
  final String label;
}

enum IncidentStatus {
  open('Open'),
  inProgress('In Review'),
  resolved('Resolved');

  const IncidentStatus(this.label);
  final String label;
}

class IncidentReport {
  const IncidentReport({
    required this.id,
    required this.title,
    required this.type,
    required this.severity,
    required this.status,
    required this.location,
    required this.description,
    this.reportedBy = '',
    required this.reportedAt,
  });

  final String id;
  final String title;
  final IncidentType type;
  final IncidentSeverity severity;
  final IncidentStatus status;
  final String location;
  final String description;
  final String reportedBy;
  final DateTime reportedAt;

  IncidentReport copyWith({
    IncidentStatus? status,
  }) {
    return IncidentReport(
      id: id,
      title: title,
      type: type,
      severity: severity,
      status: status ?? this.status,
      location: location,
      description: description,
      reportedBy: reportedBy,
      reportedAt: reportedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'type': type.name,
      'severity': severity.name,
      'status': status.name,
      'location': location,
      'description': description,
      'reportedBy': reportedBy,
      'reportedAt': reportedAt.toIso8601String(),
    };
  }

  factory IncidentReport.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? IncidentType.other.name;
    final severityName =
        json['severity'] as String? ?? IncidentSeverity.moderate.name;
    final statusName = json['status'] as String? ?? IncidentStatus.open.name;

    return IncidentReport(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: IncidentType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => IncidentType.other,
      ),
      severity: IncidentSeverity.values.firstWhere(
        (value) => value.name == severityName,
        orElse: () => IncidentSeverity.moderate,
      ),
      status: IncidentStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => IncidentStatus.open,
      ),
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      reportedBy: json['reportedBy'] as String? ?? '',
      reportedAt: DateTime.tryParse(json['reportedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
