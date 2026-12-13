import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  AuthService._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'token';
  static const String _userIdKey = 'user_id';
  static const String _usernameKey = 'username';
  static const String _isAdminKey = 'is_admin';

  static const List<String> _allKeys = [
    _tokenKey,
    _userIdKey,
    _usernameKey,
    _isAdminKey,
  ];

  static Future<void> saveSession({
    required String token,
    required int userId,
    required String username,
    bool isAdmin = false,
  }) async {
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _userIdKey, value: userId.toString()),
      _storage.write(key: _usernameKey, value: username),
      _storage.write(key: _isAdminKey, value: isAdmin.toString()),
    ]);
  }

  static Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() => _storage.read(key: _tokenKey);

  static Future<int?> getUserId() async {
    final value = await _storage.read(key: _userIdKey);
    return value != null ? int.tryParse(value) : null;
  }

  static Future<String?> getUsername() => _storage.read(key: _usernameKey);

  static Future<bool> isAdmin() async {
    final value = await _storage.read(key: _isAdminKey);
    return value == 'true';
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final userId = await getUserId();
    return token != null && token.isNotEmpty && userId != null;
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<void> logout() async {
    await Future.wait(_allKeys.map((key) => _storage.delete(key: key)));
  }
}