import '../core/api_client.dart';
import '../models/event.dart';
import '../models/group.dart';
import '../models/song.dart';

class GroupsApi {
  // ── Groups ────────────────────────────────────────────────────────────────

  Future<List<Group>> listMyGroups() async {
    final res = await dio.get<List<dynamic>>('/groups');
    return res.data!.map((e) => Group.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Group> getGroup(int id) async {
    final res = await dio.get<Map<String, dynamic>>('/groups/$id');
    return Group.fromJson(res.data!);
  }

  Future<Group> createGroup(String name) async {
    final res = await dio.post<Map<String, dynamic>>('/groups', data: {'name': name});
    return Group.fromJson(res.data!);
  }

  Future<Group> updateGroup(int groupId, String name) async {
    final res = await dio.put<Map<String, dynamic>>('/groups/$groupId', data: {'name': name});
    return Group.fromJson(res.data!);
  }

  Future<void> deleteGroup(int groupId) async {
    await dio.delete('/groups/$groupId');
  }

  Future<Group> joinGroup(String inviteCode) async {
    final res = await dio.post<Map<String, dynamic>>(
        '/groups/join', data: {'inviteCode': inviteCode});
    return Group.fromJson(res.data!);
  }

  Future<Group> regenerateInviteCode(int groupId) async {
    final res = await dio.post<Map<String, dynamic>>('/groups/$groupId/invite/regenerate');
    return Group.fromJson(res.data!);
  }

  // ── Members ───────────────────────────────────────────────────────────────

  Future<List<GroupMember>> listMembers(int groupId) async {
    final res = await dio.get<List<dynamic>>('/groups/$groupId/members');
    return res.data!.map((e) => GroupMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> removeMember(int groupId, int userId) async {
    await dio.delete('/groups/$groupId/members/$userId');
  }

  Future<void> promoteMember(int groupId, int userId) async {
    await dio.post('/groups/$groupId/members/$userId/promote');
  }

  // ── Group songs ───────────────────────────────────────────────────────────

  Future<List<Song>> listGroupSongs(int groupId) async {
    final res = await dio.get<List<dynamic>>('/groups/$groupId/songs');
    return res.data!.map((e) => Song.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Song> addSongToGroup(int groupId, int songId) async {
    final res = await dio.post<Map<String, dynamic>>('/groups/$groupId/songs/$songId');
    return Song.fromJson(res.data!);
  }

  Future<void> removeSongFromGroup(int groupId, int songId) async {
    await dio.delete('/groups/$groupId/songs/$songId');
  }

  // ── Events ────────────────────────────────────────────────────────────────

  Future<List<MusicEvent>> listEvents(int groupId) async {
    final res = await dio.get<List<dynamic>>('/groups/$groupId/events');
    return res.data!.map((e) => MusicEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<MusicEvent> getEvent(int groupId, int eventId) async {
    final res = await dio.get<Map<String, dynamic>>('/groups/$groupId/events/$eventId');
    return MusicEvent.fromJson(res.data!);
  }

  Future<MusicEvent> createEvent(int groupId, String name, String? eventDate) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/groups/$groupId/events',
      data: {
        'name': name,
        if (eventDate != null && eventDate.isNotEmpty) 'eventDate': eventDate,
      },
    );
    return MusicEvent.fromJson(res.data!);
  }

  Future<void> deleteEvent(int groupId, int eventId) async {
    await dio.delete('/groups/$groupId/events/$eventId');
  }

  // ── Event songs ───────────────────────────────────────────────────────────

  Future<EventSong> addSongToEvent(
      int groupId, int eventId, int songId, String section) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/groups/$groupId/events/$eventId/songs',
      data: {'songId': songId, 'section': section},
    );
    return EventSong.fromJson(res.data!);
  }

  Future<void> removeEventSong(int groupId, int eventId, int eventSongId) async {
    await dio.delete('/groups/$groupId/events/$eventId/songs/$eventSongId');
  }
}

final groupsApi = GroupsApi();
