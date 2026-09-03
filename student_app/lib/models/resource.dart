class ResourceItem {
  final String id;
  final String title;
  final String? titleAm;
  final String? description;
  final String? fileType;
  final String? thumbnailUrl;
  final String? externalUrl;
  final String language;
  final int viewCount;
  final int downloadCount;
  final String createdAt;
  final String categoryName;
  final String? categoryIcon;
  final String shareId;
  final String? shareNote;
  final bool isPinned;
  final String sharedAt;
  final String source;

  ResourceItem({
    required this.id,
    required this.title,
    this.titleAm,
    this.description,
    this.fileType,
    this.thumbnailUrl,
    this.externalUrl,
    required this.language,
    required this.viewCount,
    required this.downloadCount,
    required this.createdAt,
    required this.categoryName,
    this.categoryIcon,
    required this.shareId,
    this.shareNote,
    required this.isPinned,
    required this.sharedAt,
    required this.source,
  });

  factory ResourceItem.fromJson(Map<String, dynamic> json) {
    return ResourceItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      titleAm: json['title_am'] as String?,
      description: json['description'] as String?,
      fileType: json['file_type'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      externalUrl: json['external_url'] as String?,
      language: json['language'] as String? ?? '',
      viewCount: json['view_count'] as int? ?? 0,
      downloadCount: json['download_count'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      categoryName: json['category_name'] as String? ?? '',
      categoryIcon: json['category_icon'] as String?,
      shareId: json['share_id'] as String? ?? '',
      shareNote: json['share_note'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      sharedAt: json['shared_at'] as String? ?? '',
      source: json['source'] as String? ?? '',
    );
  }
}

class ResourceAccess {
  final String url;
  final String type;
  final String? mimeType;

  ResourceAccess({required this.url, required this.type, this.mimeType});

  factory ResourceAccess.fromJson(Map<String, dynamic> json) {
    return ResourceAccess(
      url: json['url'] as String? ?? '',
      type: json['type'] as String? ?? '',
      mimeType: json['mime_type'] as String?,
    );
  }
}
