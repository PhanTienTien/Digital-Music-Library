import '../core/api_client.dart';
import '../models/event.dart';
import '../models/group.dart';

class GroupsApi {
  Future<List<Group>> listMyGroups() async {
    final res = await dio.get<List<dynamic>>('/groups');
    return res.data!
        .map((e) => Group.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Group> createGroup(String name) async {
    final res = await dio.post<Map<String, dynamic>>('/groups', data: {'name': name});
    return Group.fromJson(res.data!);
  }

  Future<Group> joinGroup(String inviteCode) async {
    final res = await dio.post<Map<String, dynamic>>(
        '/groups/join', data: {'inviteCode': inviteCode});
    return Group.fromJson(res.data!);
  }

  Future<Group> getGroup(int id) async {
    final res = await dio.get<Map<String, dynamic>>('/groups/$id');
    return Group.fromJson(res.data!);
  }

  Future<List<GroupMember>> listMembers(int groupId) async {
    final res = await dio.get<List<dynamic>>('/groups/$groupId/members');
    return res.data!
        .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MusicEvent>> listEvents(int groupId) async {
    final res = await dio.get<List<dynamic>>('/groups/$groupId/events');
    return res.data!
        .map((e) => MusicEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MusicEvent> getEvent(int groupId, int eventId) async {
    final res = await dio.get<Map<String, dynamic>>('/groups/$groupId/events/$eventId');
    return MusicEvent.fromJson(res.data!);
  }
}

final groupsApi = GroupsApi();
