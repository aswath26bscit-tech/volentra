enum EvacuationStatus {
  safe('Safe'),
  evacuating('Evacuating'),
  needsHelp('Needs Help'),
  unaccounted('Unaccounted');

  const EvacuationStatus(this.label);
  final String label;
}

class EmployeeStatusEntry {
  const EmployeeStatusEntry({
    required this.id,
    required this.name,
    required this.department,
    required this.floor,
    required this.status,
    this.locationNote = '',
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String department;
  final String floor;
  final EvacuationStatus status;
  final String locationNote;
  final DateTime updatedAt;

  EmployeeStatusEntry copyWith({
    EvacuationStatus? status,
    String? locationNote,
    DateTime? updatedAt,
  }) {
    return EmployeeStatusEntry(
      id: id,
      name: name,
      department: department,
      floor: floor,
      status: status ?? this.status,
      locationNote: locationNote ?? this.locationNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'department': department,
      'floor': floor,
      'status': status.name,
      'locationNote': locationNote,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory EmployeeStatusEntry.fromJson(Map<String, dynamic> json) {
    final statusName =
        json['status'] as String? ?? EvacuationStatus.unaccounted.name;
    return EmployeeStatusEntry(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      department: json['department'] as String? ?? 'General',
      floor: json['floor'] as String? ?? '',
      status: EvacuationStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => EvacuationStatus.unaccounted,
      ),
      locationNote: json['locationNote'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
