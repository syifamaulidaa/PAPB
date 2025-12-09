// lib/features/auth/data/auth_repository.dart
import 'package:drift/drift.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final AppDatabase db;
  final SharedPreferences prefs;
  static const String _userSessionKey = 'user_id';

  AuthRepository({required this.db, required this.prefs});

  // Cek sesi login saat ini
  Future<User?> getCurrentUser() async {
    final userId = prefs.getInt(_userSessionKey);
    if (userId == null) {
      return null;
    }
    // Ambil data user dari DB berdasarkan ID yang tersimpan
    return (db.select(db.users)..where((u) => u.id.equals(userId))).getSingleOrNull();
  }

  // Logic Register (DIPERBARUI)
  Future<User> register(String username, String email, String password) async {
    // Cek jika username sudah ada
    final existingUsername = await (db.select(db.users)
      ..where((u) => u.username.equals(username)))
        .getSingleOrNull();

    if (existingUsername != null) {
      throw Exception('Username sudah digunakan');
    }

    // Cek jika email sudah ada
    final existingEmail = await (db.select(db.users)
      ..where((u) => u.email.equals(email)))
        .getSingleOrNull();

    if (existingEmail != null) {
      throw Exception('Email sudah digunakan');
    }

    // Buat user baru (DIPERBARUI)
    final companion = UsersCompanion(
      username: Value(username),
      email: Value(email), // <-- Tambahkan email
      password: Value(password), // Ingat: HASH INI di aplikasi produksi!
    );
    final user = await db.into(db.users).insertReturning(companion);

    // Simpan sesi
    await prefs.setInt(_userSessionKey, user.id);
    return user;
  }

  // Logic Login (DIPERBARUI)
  Future<User> login(String loginIdentifier, String password) async {
    // Cek username ATAU email
    final user = await (db.select(db.users)
      ..where((u) =>
      (u.username.equals(loginIdentifier) | u.email.equals(loginIdentifier)) &
      u.password.equals(password)))
        .getSingleOrNull();

    if (user == null) {
      throw Exception('Username/Email atau password salah');
    }

    // Simpan sesi
    await prefs.setInt(_userSessionKey, user.id);
    return user;
  }

  // Logic Logout
  Future<void> logout() async {
    await prefs.remove(_userSessionKey);
  }
}