import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _usersKey = 'registered_users';

  static Future<Map<String, dynamic>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_usersKey);
    if (jsonString == null || jsonString.isEmpty) {
      return {};
    }
    final raw = jsonDecode(jsonString);
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return {};
  }

  static Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<String?> registerUser({
    required String username,
    required String email,
    required String password,
  }) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || username.trim().isEmpty || password.isEmpty) {
      return 'Semua kolom harus diisi.';
    }
    if (users.containsKey(normalizedEmail)) {
      return 'Email ini sudah terdaftar.';
    }
    final usernameExists = users.values.any((value) {
      if (value is Map<String, dynamic>) {
        return value['username']?.toString().toLowerCase() == username.trim().toLowerCase();
      }
      return false;
    });
    if (usernameExists) {
      return 'Username sudah digunakan. Silakan pilih yang lain.';
    }

    users[normalizedEmail] = {
      'username': username.trim(),
      'password': password,
    };

    await _saveUsers(users);
    return null;
  }

  static Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      return 'Email dan password harus diisi.';
    }

    if (!users.containsKey(normalizedEmail)) {
      return 'Akun tidak ditemukan. Silakan registrasi terlebih dahulu.';
    }

    final rawUser = users[normalizedEmail];
    if (rawUser is! Map<String, dynamic>) {
      return 'Terjadi kesalahan data akun.';
    }

    final storedPassword = rawUser['password']?.toString() ?? '';
    if (storedPassword != password) {
      return 'Email atau password salah.';
    }

    return null;
  }
}
