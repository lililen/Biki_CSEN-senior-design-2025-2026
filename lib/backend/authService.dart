import 'package:shared_preferences/shared_preferences.dart';

class AuthService{
  static String? _currentUserId;

  static Future<void> loadCurrentUser() async{
    final prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getString('currentUser');
  }

  static String get currentUserId{
    if (_currentUserId == null){
      throw Exception('User not logged in');
    }
    return _currentUserId!;
  }

  static Future<void> logout() async{
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    await prefs.setBool('isLoggedIn', false);
    _currentUserId = null;
  }

  static Future<bool> isLoggedIn() async{
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
}