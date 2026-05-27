import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';

class AuthService {
  UserModel? _currentUser;
  static const _userKey = 'microfit_current_user';
  static const _isLoggedInKey = 'microfit_is_logged_in';

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (isLoggedIn) {
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
      }
    }
    if (_currentUser == null) {
      _currentUser = UserModel(id: 'local_${DateTime.now().millisecondsSinceEpoch}');
    }
  }

  Future<void> updateUser(UserModel user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  Future<void> signInWithGoogle() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = UserModel(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Google User',
      email: 'user@gmail.com',
    );
    await prefs.setString(_userKey, jsonEncode(_currentUser!.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }
}
