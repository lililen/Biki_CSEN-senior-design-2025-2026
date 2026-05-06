import 'package:shared_preferences/shared_preferences.dart';

class UserService{
  static const String _keyCurrentUser = 'currentUser';

  static Future<void> setCurrentUser(String username) async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, username);
  }

  static Future<void> getCurrentUser() async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUser);
  }
}