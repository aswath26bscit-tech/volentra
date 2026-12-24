enum EmergencyContactCategory {
  emergency('Emergency'),
  security('Security'),
  warden('Floor Warden'),
  medical('Medical'),
  facilities('Facilities'),
  other('Other');

  const EmergencyContactCategory(this.label);
  final String label;
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.category,
    this.roleOrLocation = '',
  });

  final String id;
  final String name;
  final String phone;
  final EmergencyContactCategory category;
  final String roleOrLocation;

  EmergencyContact copyWith({
    String? name,
    String? phone,
    EmergencyContactCategory? category,
    String? roleOrLocation,
  }) {
    return EmergencyContact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      category: category ?? this.category,
      roleOrLocation: roleOrLocation ?? this.roleOrLocation,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'category': category.name,
      'roleOrLocation': roleOrLocation,
    };
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    final categoryName =
        json['category'] as String? ?? EmergencyContactCategory.other.name;
    final parsedCategory = EmergencyContactCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => EmergencyContactCategory.other,
    );
    return EmergencyContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      category: parsedCategory,
      roleOrLocation: json['roleOrLocation'] as String? ?? '',
    );
  }
}
