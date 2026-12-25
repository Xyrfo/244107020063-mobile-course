import '../../domain/entities/announcement.dart';

/// Representasi data luar (mis. JSON) + mapping ke entity.
/// Mapping hanya boleh hidup di layer data.
class AnnouncementModel extends Announcement {
  const AnnouncementModel({
    required super.id,
    required super.title,
    required super.body,
    super.category,
    super.publishedAt,
    super.isPinned,
    super.readMinutes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'category': category.name,
    if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
    'isPinned': isPinned,
    'readMinutes': readMinutes,
  };

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final publishedRaw = json['publishedAt']?.toString();
    return AnnouncementModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      category: AnnouncementCategoryX.fromName(json['category']?.toString()),
      publishedAt: publishedRaw == null || publishedRaw.isEmpty
          ? null
          : DateTime.tryParse(publishedRaw),
      isPinned: json['isPinned'] == true,
      readMinutes: json['readMinutes'] is int ? json['readMinutes'] as int : 2,
    );
  }

  Announcement toEntity() => Announcement(
    id: id,
    title: title,
    body: body,
    category: category,
    publishedAt: publishedAt,
    isPinned: isPinned,
    readMinutes: readMinutes,
  );
}
