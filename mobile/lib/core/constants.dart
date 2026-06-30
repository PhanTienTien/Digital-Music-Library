class AppConstants {
  // Android emulator → dùng 10.0.2.2 (alias trỏ về localhost máy host)
  // Physical device  → dùng IP LAN của máy tính (cùng WiFi)
  static const bool _isEmulator = false;

  static const String baseUrl = _isEmulator
      ? 'http://10.0.2.2:8080/api'
      : 'http://192.168.1.203:8080/api';

  static const String tokenKey = 'ml_token';
  static const String userKey  = 'ml_user';
}
