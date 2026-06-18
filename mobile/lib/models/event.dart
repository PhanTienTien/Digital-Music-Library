class EventSong {
  final int id;
  final int songId;
  final String songTitle;
  final String? songComposer;
  final String section;
  final int position;

  const EventSong({
    required this.id,
    required this.songId,
    required this.songTitle,
    this.songComposer,
    required this.section,
    required this.position,
  });

  factory EventSong.fromJson(Map<String, dynamic> json) => EventSong(
        id: json['id'] as int,
        songId: json['songId'] as int,
        songTitle: json['songTitle'] as String,
        songComposer: json['songComposer'] as String?,
        section: json['section'] as String,
        position: json['position'] as int,
      );
}

class MusicEvent {
  final int id;
  final int groupId;
  final String name;
  final String? eventDate; // 'YYYY-MM-DD'
  final String createdAt;
  final List<EventSong> songs;

  const MusicEvent({
    required this.id,
    required this.groupId,
    required this.name,
    this.eventDate,
    required this.createdAt,
    required this.songs,
  });

  factory MusicEvent.fromJson(Map<String, dynamic> json) => MusicEvent(
        id: json['id'] as int,
        groupId: json['groupId'] as int,
        name: json['name'] as String,
        eventDate: json['eventDate'] as String?,
        createdAt: json['createdAt'] as String,
        songs: (json['songs'] as List<dynamic>? ?? [])
            .map((e) => EventSong.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
