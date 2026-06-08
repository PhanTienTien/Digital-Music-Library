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

  Future<void> tryAutoLogin() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    // Token tồn tại nhưng chưa decode user — coi như đã login
    // (server sẽ trả 401 nếu expired)
    if (token != null) {
      // Tạm thời dùng placeholder user; screens sẽ xử lý 401
      _user = User(id: 0, email: '', role: 'MEMBER');
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await authApi.login(email, password);
      await _storage.write(key: AppConstants.tokenKey, value: res.token);
      _user = res.user;
      return true;
    } on Exception catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    _user = null;
    notifyListeners();
  }

  String _parseError(Exception e) {
    final msg = e.toString();
    if (msg.contains('401')) return 'Email hoặc mật khẩu không đúng.';
    if (msg.contains('SocketException') || msg.contains('connect')) {
      return 'Không kết nối được server. Kiểm tra mạng.';
    }
    return 'Đăng nhập thất bại. Vui lòng thử lại.';
  }
}
