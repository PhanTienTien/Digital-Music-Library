class User {
  final int id;
  final String email;
  final String? username;
  final String? fullName;
  final String role;

  const User({
    required this.id,
    required this.email,
    this.username,
    this.fullName,
    required this.role,
  });

  bool get isAdmin => role == 'ADMIN';

  /// Tên hiển thị: ưu tiên fullName → username alias → email
  String get displayName => fullName ?? username ?? email;

  /// Parse từ POST /auth/login response (flat, dùng userId)
  factory User.fromAuthJson(Map<String, dynamic> json) => User(
        id: json['userId'] as int,
        email: json['email'] as String,
        username: json['username'] as String?,
        fullName: json['fullName'] as String?,
        role: json['role'] as String,
      );

  /// Parse từ GET /users response (dùng id)
  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        email: json['email'] as String,
        username: json['username'] as String?,
        fullName: json['fullName'] as String?,
        role: json['role'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'username': username,
        'fullName': fullName,
        'role': role,
      };
}
