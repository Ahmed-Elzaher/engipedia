import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  Future<void> saveUserData({
    required String token,
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    await Future.wait([
      _prefs.setString(_tokenKey, token),
      _prefs.setString(_userIdKey, userId),
      _prefs.setString(_userNameKey, userName),
      _prefs.setString(_userEmailKey, userEmail),
    ]);
  }

  String? getToken() => _prefs.getString(_tokenKey);

  String? getUserId() => _prefs.getString(_userIdKey);

  String? getUserName() => _prefs.getString(_userNameKey);

  String? getUserEmail() => _prefs.getString(_userEmailKey);

  bool isLoggedIn() => getToken() != null && getToken()!.isNotEmpty;

  Future<void> logout() async {
    await Future.wait([
      _prefs.remove(_tokenKey),
      _prefs.remove(_userIdKey),
      _prefs.remove(_userNameKey),
      _prefs.remove(_userEmailKey),
    ]);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
