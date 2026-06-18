import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/user.dart';

class AuthResponse {
  final String token;
  final User user;

  AuthResponse({required this.token, required this.user});
}

class AuthApi {
  /// [identifier] là email hoặc username alias — backend nhận qua field "username"
  Future<AuthResponse> login(String identifier, String password) async {
    try {
      final res = await dio.post<Map<String, dynamic>>('/auth/login', data: {
        'username': identifier,
        'password': password,
      });
      final data = res.data!;
      return AuthResponse(
        token: data['token'] as String,
        user: User.fromAuthJson(data),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 400) {
        throw Exception('Email hoặc mật khẩu không đúng.');
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw Exception('Không kết nối được server. Kiểm tra mạng.');
      }
      throw Exception('Đăng nhập thất bại. Vui lòng thử lại.');
    }
  }

  /// Tự đăng ký tài khoản thành viên (MEMBER role) — dùng trên mobile
  Future<void> register({
    required String email,
    required String username,
    required String password,
    String? fullName,
  }) async {
    try {
      await dio.post('/auth/register', data: {
        'email': email,
        'username': username,
        'password': password,
        if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
      });
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] as String?;
      if (msg != null) throw Exception(msg);
      final status = e.response?.statusCode;
      if (status == 400) throw Exception('Thông tin đăng ký không hợp lệ.');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw Exception('Không kết nối được server. Kiểm tra mạng.');
      }
      throw Exception('Đăng ký thất bại. Vui lòng thử lại.');
    }
  }
}

final authApi = AuthApi();
