import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  AppUser? _currentUser;
  final List<Map<String, dynamic>> _registeredUsers = [];
  String? _rememberedEmail;
  bool _rememberMe = true;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isStaff => _currentUser?.isStaff ?? false;
  String? get rememberedEmail => _rememberedEmail;
  bool get rememberMe => _rememberMe;

  static const String _legacyUserPrefsKey = 'most_printing_current_user';
  static const String _userPrefsKey = 'most_printing_current_user_v2';
  static const String _registeredUsersKey = 'most_printing_registered_users_v2';
  static const String _rememberedEmailKey = 'most_printing_remembered_email_v2';
  static const String _rememberMeKey = 'most_printing_remember_me_v2';

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear any legacy demo session key
      if (prefs.containsKey(_legacyUserPrefsKey)) {
        await prefs.remove(_legacyUserPrefsKey);
      }

      // Load registered users list
      final usersJsonStr = prefs.getString(_registeredUsersKey);
      _registeredUsers.clear();
      if (usersJsonStr != null && usersJsonStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(usersJsonStr);
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _registeredUsers.add(item);
          }
        }
      }

      // Load remember-me preferences
      _rememberMe = prefs.getBool(_rememberMeKey) ?? true;
      _rememberedEmail = prefs.getString(_rememberedEmailKey);

      // Load persisted active session (remembers signed-in user across restarts)
      final userJsonStr = prefs.getString(_userPrefsKey);
      if (userJsonStr != null && userJsonStr.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(userJsonStr);
        _currentUser = AppUser.fromJson(data);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing AuthService: $e');
    }
  }

  Future<({bool success, String? error})> login(
    String email,
    String password, {
    bool rememberMe = true,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final normalizedEmail = email.trim().toLowerCase();
    final matched = _registeredUsers.cast<Map<String, dynamic>?>().firstWhere(
      (u) => (u?['email'] as String? ?? '').trim().toLowerCase() == normalizedEmail,
      orElse: () => null,
    );

    if (matched == null) {
      _isLoading = false;
      notifyListeners();
      return (
        success: false,
        error: 'Account not found. Please register an account first.',
      );
    }

    final savedPassword = matched['password'] as String? ?? '';
    if (savedPassword != password) {
      _isLoading = false;
      notifyListeners();
      return (
        success: false,
        error: 'Incorrect password. Please try again.',
      );
    }

    _currentUser = AppUser.fromJson(matched);
    _rememberMe = rememberMe;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, rememberMe);

    if (rememberMe) {
      _rememberedEmail = _currentUser!.email;
      await prefs.setString(_rememberedEmailKey, _rememberedEmail!);
      await _saveUserToPrefs(_currentUser!);
    } else {
      _rememberedEmail = null;
      await prefs.remove(_rememberedEmailKey);
      await prefs.remove(_userPrefsKey);
    }

    _isLoading = false;
    notifyListeners();
    return (success: true, error: null);
  }

  Future<({bool success, String? error})> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
    String? matricNumber,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final normalizedEmail = email.trim().toLowerCase();
    final alreadyExists = _registeredUsers.any(
      (u) => (u['email'] as String? ?? '').trim().toLowerCase() == normalizedEmail,
    );

    if (alreadyExists) {
      _isLoading = false;
      notifyListeners();
      return (
        success: false,
        error: 'An account with this email is already registered. Please sign in.',
      );
    }

    final newUser = AppUser(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      role: role,
      phoneNumber: phone.trim(),
      matricNumber: matricNumber?.trim(),
    );

    final record = {
      ...newUser.toJson(),
      'password': password,
    };

    _registeredUsers.add(record);
    _currentUser = newUser;
    _rememberMe = true;
    _rememberedEmail = newUser.email;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_registeredUsersKey, jsonEncode(_registeredUsers));
    await prefs.setBool(_rememberMeKey, true);
    await prefs.setString(_rememberedEmailKey, newUser.email);
    await _saveUserToPrefs(newUser);

    _isLoading = false;
    notifyListeners();
    return (success: true, error: null);
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userPrefsKey);
    notifyListeners();
  }

  Future<void> _saveUserToPrefs(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userPrefsKey, jsonEncode(user.toJson()));
  }
}
