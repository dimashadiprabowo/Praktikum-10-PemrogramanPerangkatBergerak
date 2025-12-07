import 'package:shared_preferences/shared_preferences.dart';

class SessionManage {
  static const String keyUsername = 'username';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyLoginTime = 'login_time';

  static Future<void> saveUserSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUsername, username);
    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyLoginTime, DateTime.now().toString());
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUsername);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
