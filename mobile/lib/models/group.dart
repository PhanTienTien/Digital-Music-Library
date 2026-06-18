class Group {
  final int id;
  final String name;
  final String inviteCode;
  final int? createdById;
  final String? createdByName;
  final String createdAt;
  final int memberCount;
  final String? myRole; // 'ADMIN' | 'MEMBER' | null

  const Group({
    required this.id,
    required this.name,
    required this.inviteCode,
    this.createdById,
    this.createdByName,
    required this.createdAt,
    required this.memberCount,
    this.myRole,
  });

  bool get isGroupAdmin => myRole == 'ADMIN';

  factory Group.fromJson(Map<String, dynamic> json) => Group(
        id: json['id'] as int,
        name: json['name'] as String,
        inviteCode: json['inviteCode'] as String,
        createdById: json['createdById'] as int?,
        createdByName: json['createdByName'] as String?,
        createdAt: json['createdAt'] as String,
        memberCount: json['memberCount'] as int,
        myRole: json['myRole'] as String?,
      );
}

class GroupMember {
  final int userId;
  final String? fullName;
  final String? email;
  final String? username;
  final String groupRole; // 'ADMIN' | 'MEMBER'
  final String joinedAt;

  const GroupMember({
    required this.userId,
    this.fullName,
    this.email,
    this.username,
    required this.groupRole,
    required this.joinedAt,
  });

  String get displayName => fullName ?? username ?? email ?? 'Thành viên';
  bool get isAdmin => groupRole == 'ADMIN';

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
        userId: json['userId'] as int,
        fullName: json['fullName'] as String?,
        email: json['email'] as String?,
        username: json['username'] as String?,
        groupRole: json['groupRole'] as String,
        joinedAt: json['joinedAt'] as String,
      );
}
