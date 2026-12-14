import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'app_database.dart';

class UserRepository {
  UserRepository._();
  static final UserRepository instance = UserRepository._();

  String _newSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hash(String password, String salt) {
    final bytes = utf8.encode(salt + password);
    return sha256.convert(bytes).toString();
  }

  
  Future<User?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await AppDatabase.instance.database;
    final cleanEmail = email.trim().toLowerCase();
    final salt = _newSalt();

    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': cleanEmail,
        'password_hash': '$salt:${_hash(password, salt)}',
        'created_at': DateTime.now().toIso8601String(),
      });
      return User(id: id, name: name.trim(), email: cleanEmail);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return null; // такий email уже є
      rethrow;
    }
  }

  // Повертає користувача або null, якщо email чи пароль не підійшли.
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final parts = (row['password_hash'] as String).split(':');
    final salt = parts[0];
    final storedHash = parts[1];

    if (_hash(password, salt) != storedHash) return null;

    return User(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
    );
  }
  Future<User> updateName(User user, String newName) async {
    final db = await AppDatabase.instance.database;
    final clean = newName.trim();
    await db.update(
      'users',
      {'name': clean},
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return User(id: user.id, name: clean, email: user.email);
  }
}