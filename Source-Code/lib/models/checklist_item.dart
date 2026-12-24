enum ChecklistCategory {
  routes('Routes'),
  kit('Emergency Kit'),
  contacts('Contacts'),
  roles('Roles');

  const ChecklistCategory(this.label);
  final String label;
}

enum SafetyPriority {
  critical('Critical', 3),
  high('High', 2),
  normal('Standard', 1);

  const SafetyPriority(this.label, this.weight);
  final String label;
  final int weight;
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.priority,
    this.isCompleted = false,
    this.updatedAt,
  });

  final String id;
  final ChecklistCategory category;
  final String title;
  final String description;
  final SafetyPriority priority;
  final bool isCompleted;
  final DateTime? updatedAt;

  ChecklistItem copyWith({
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return ChecklistItem(
      id: id,
      category: category,
      title: title,
      description: description,
      priority: priority,
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toStateJson() {
    return <String, dynamic>{
      'isCompleted': isCompleted,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  ChecklistItem applyState(Map<String, dynamic>? state) {
    if (state == null) {
      return this;
    }
    final rawDate = state['updatedAt'];
    return copyWith(
      isCompleted: state['isCompleted'] == true,
      updatedAt: rawDate is String ? DateTime.tryParse(rawDate) : null,
    );
  }
}
