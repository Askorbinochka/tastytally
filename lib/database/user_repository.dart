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

    return User.fromRow(row);
  }
  
  Future<User?> updateProfile(
    User user, {
    required String name,
    required String email,
    String? bio,
    String? avatarPath,
  }) async {
    final db = await AppDatabase.instance.database;
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanBio = (bio == null || bio.trim().isEmpty) ? null : bio.trim();

    try {
      await db.update(
        'users',
        {
          'name': cleanName,
          'email': cleanEmail,
          'bio': cleanBio,
          'avatar_path': avatarPath,
        },
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return null; // email зайнятий
      rethrow;
    }

    return User(
      id: user.id,
      name: cleanName,
      email: cleanEmail,
      avatarPath: avatarPath,
      bio: cleanBio,
    );
  }
}