import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/user.dart';

class ProfileApi {
  Future<User> getProfile() async {
    final res = await dio.get<Map<String, dynamic>>('/profile');
    return User.fromJson(res.data!);
  }

  Future<User> updateProfile({String? fullName, String? username}) async {
    final data = <String, dynamic>{};
    if (fullName != null) data['fullName'] = fullName;
    if (username != null) data['username'] = username;
    final res = await dio.put<Map<String, dynamic>>('/profile', data: data);
    return User.fromJson(res.data!);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await dio.put('/profile/password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] as String?;
      if (msg != null) throw Exception(msg);
      if (e.response?.statusCode == 400) throw Exception('Thông tin không hợp lệ.');
      throw Exception('Đổi mật khẩu thất bại. Vui lòng thử lại.');
    }
  }
}

final profileApi = ProfileApi();
