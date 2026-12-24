enum AnnouncementPriority {
  urgent('Urgent'),
  advisory('Advisory'),
  allClear('All Clear');

  const AnnouncementPriority(this.label);
  final String label;
}

class EmergencyAnnouncement {
  const EmergencyAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.priority,
    required this.author,
    required this.issuedAt,
    this.isPinned = false,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String audience;
  final AnnouncementPriority priority;
  final String author;
  final DateTime issuedAt;
  final bool isPinned;
  final bool isRead;

  EmergencyAnnouncement copyWith({
    bool? isPinned,
    bool? isRead,
  }) {
    return EmergencyAnnouncement(
      id: id,
      title: title,
      message: message,
      audience: audience,
      priority: priority,
      author: author,
      issuedAt: issuedAt,
      isPinned: isPinned ?? this.isPinned,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'message': message,
      'audience': audience,
      'priority': priority.name,
      'author': author,
      'issuedAt': issuedAt.toIso8601String(),
      'isPinned': isPinned,
      'isRead': isRead,
    };
  }

  factory EmergencyAnnouncement.fromJson(Map<String, dynamic> json) {
    final priorityName =
        json['priority'] as String? ?? AnnouncementPriority.advisory.name;
    return EmergencyAnnouncement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      audience: json['audience'] as String? ?? 'All Floors',
      priority: AnnouncementPriority.values.firstWhere(
        (value) => value.name == priorityName,
        orElse: () => AnnouncementPriority.advisory,
      ),
      author: json['author'] as String? ?? 'Safety Team',
      issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
          DateTime.now(),
      isPinned: json['isPinned'] == true,
      isRead: json['isRead'] == true,
    );
  }
}
