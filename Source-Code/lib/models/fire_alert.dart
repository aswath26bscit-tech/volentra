enum FireAlertSeverity {
  emergency('Emergency'),
  warning('Warning'),
  drill('Drill'),
  allClear('All Clear');

  const FireAlertSeverity(this.label);
  final String label;
}

class FireAlert {
  const FireAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.location,
    required this.severity,
    required this.issuedAt,
    this.isAcknowledged = false,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String message;
  final String location;
  final FireAlertSeverity severity;
  final DateTime issuedAt;
  final bool isAcknowledged;
  final bool isActive;

  FireAlert copyWith({
    bool? isAcknowledged,
    bool? isActive,
  }) {
    return FireAlert(
      id: id,
      title: title,
      message: message,
      location: location,
      severity: severity,
      issuedAt: issuedAt,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'message': message,
      'location': location,
      'severity': severity.name,
      'issuedAt': issuedAt.toIso8601String(),
      'isAcknowledged': isAcknowledged,
      'isActive': isActive,
    };
  }

  factory FireAlert.fromJson(Map<String, dynamic> json) {
    final severityName =
        json['severity'] as String? ?? FireAlertSeverity.warning.name;
    final parsedSeverity = FireAlertSeverity.values.firstWhere(
      (value) => value.name == severityName,
      orElse: () => FireAlertSeverity.warning,
    );
    return FireAlert(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      location: json['location'] as String? ?? '',
      severity: parsedSeverity,
      issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
          DateTime.now(),
      isAcknowledged: json['isAcknowledged'] == true,
      isActive: json['isActive'] != false,
    );
  }
}
