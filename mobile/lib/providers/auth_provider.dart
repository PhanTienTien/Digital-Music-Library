import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/auth_api.dart';
import '../core/constants.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  /// Khôi phục session từ storage khi app khởi động
  Future<void> tryAutoLogin() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    final userRaw = await _storage.read(key: AppConstants.userKey);
    if (token != null && userRaw != null) {
      try {
        _user = User.fromJson(jsonDecode(userRaw) as Map<String, dynamic>);
        notifyListeners();
      } catch (_) {
        // Dữ liệu hỏng — xoá và yêu cầu login lại
        await _clearStorage();
      }
    }
  }

  /// [identifier] là email hoặc username alias
  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await authApi.login(identifier.trim(), password);
      await _storage.write(key: AppConstants.tokenKey, value: res.token);
      await _storage.write(
        key: AppConstants.userKey,
        value: jsonEncode(res.user.toJson()),
      );
      _user = res.user;
      return true;
    } on Exception catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser(User user) async {
    _user = user;
    await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    await _clearStorage();
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<void> _clearStorage() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userKey);
  }
}
