import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'app_database.dart';

// Запам'ятовує, хто зараз увійшов у програму.
class Session {
  static const _key = 'user_id';

  static Future<void> save(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, user.id);
  }

  // Забути користувача 
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  
  static Future<User?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_key);
    if (id == null) return null;

    final db = await AppDatabase.instance.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) {
      await clear(); // користувача вже немає в базі
      return null;
    }

    final row = rows.first;
    return User(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
    );
  }
}