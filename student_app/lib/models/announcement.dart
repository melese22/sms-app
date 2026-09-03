class Announcement {
  final String id;
  final String title;
  final String content;
  final String priority;
  final String targetRole;
  final String createdAt;
  final String? expiresAt;
  final String authorFirstName;
  final String authorLastName;

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.priority,
    required this.targetRole,
    required this.createdAt,
    this.expiresAt,
    required this.authorFirstName,
    required this.authorLastName,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      priority: json['priority'] as String? ?? 'normal',
      targetRole: json['target_role'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      expiresAt: json['expires_at'] as String?,
      authorFirstName: json['author_first_name'] as String? ?? '',
      authorLastName: json['author_last_name'] as String? ?? '',
    );
  }

  bool get isUrgent => priority == 'urgent';
  String get authorName => '$authorFirstName $authorLastName';
}
