import 'attachment.dart';

class Song {
  final int id;
  final String title;
  final String? composer;
  final String? keySig;
  final String? category;
  final String? notes;
  final List<Attachment> attachments;

  const Song({
    required this.id,
    required this.title,
    this.composer,
    this.keySig,
    this.category,
    this.notes,
    required this.attachments,
  });

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as int,
        title: json['title'] as String,
        composer: json['composer'] as String?,
        keySig: json['keySig'] as String?,
        category: json['category'] as String?,
        notes: json['notes'] as String?,
        attachments: (json['attachments'] as List<dynamic>? ?? [])
            .map((e) => Attachment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SongPage {
  final List<Song> content;
  final int totalElements;
  final int totalPages;
  final int page;

  const SongPage({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.page,
  });

  factory SongPage.fromJson(Map<String, dynamic> json) => SongPage(
        content: (json['content'] as List<dynamic>)
            .map((e) => Song.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalElements: json['totalElements'] as int,
        totalPages: json['totalPages'] as int,
        // Spring standard Page sends 'number'; custom endpoints (FavoriteController) send 'page'
        page: (json['page'] ?? json['number'] ?? 0) as int,
      );
}
