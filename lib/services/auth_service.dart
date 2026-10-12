import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';

class AuthService {
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';

  // Hash password using SHA-256
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // Sign up a new user. Returns null on success, or an error message.
  static Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty) return 'Name cannot be empty';
    if (email.trim().isEmpty) return 'Email cannot be empty';
    if (password.length < 6) return 'Password must be at least 6 characters';

    final existing = await DatabaseHelper.instance.getUserByEmail(
      email.trim().toLowerCase(),
    );
    if (existing != null) return 'An account with this email already exists';

    try {
      final user = User(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        passwordHash: _hashPassword(password),
      );

      final id = await DatabaseHelper.instance.insertUser(user);

      // Save session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyUserId, id);
      await prefs.setString(_keyUserName, user.name);
      await prefs.setString(_keyUserEmail, user.email);

      return null; // success
    } catch (e) {
      return 'Error creating account: $e';
    }
  }

  // Login. Returns null on success, or an error message.
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty) return 'Email cannot be empty';
    if (password.isEmpty) return 'Password cannot be empty';

    final user = await DatabaseHelper.instance.getUserByEmail(
      email.trim().toLowerCase(),
    );
    if (user == null) return 'No account found with this email';

    final hash = _hashPassword(password);
    if (hash != user.passwordHash) return 'Incorrect password';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, user.id!);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setString(_keyUserEmail, user.email);

    return null;
  }

  // Check if a user is currently logged in.
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId) != null;
  }

  // Get the current user's name.
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Get the current user's email.
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  // Log out.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Log an activity for the currently logged-in user.
  static Future<void> logActivity({
    required String action,
    required String details,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keyUserEmail);
    if (email == null) return; // no user logged in
    await DatabaseHelper.instance.logActivity(
      userEmail: email,
      action: action,
      details: details,
    );
  }
}
