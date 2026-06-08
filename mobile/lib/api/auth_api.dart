import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/user.dart';

class AuthResponse {
  final String token;
  final User user;
  AuthResponse({required this.token, required this.user});
}

class AuthApi {
  Future<AuthResponse> login(String email, String password) async {
    final res = await dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return AuthResponse(
      token: res.data['token'] as String,
      user: User.fromJson(res.data['user'] as Map<String, dynamic>),
    );
  }
}

final authApi = AuthApi();
