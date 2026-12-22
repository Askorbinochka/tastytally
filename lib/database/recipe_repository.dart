import 'package:sqflite/sqflite.dart';
import '../models/recipe.dart';
import 'app_database.dart';
import 'dart:io';

class RecipeRepository {
  RecipeRepository._();
  static final RecipeRepository instance = RecipeRepository._();

  Future<void> seedIfEmpty() async {
    final db = await AppDatabase.instance.database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM recipes'),
        ) ??
        0;
    if (count > 0) return;

    for (final recipe in sampleRecipes) {
      await insert(recipe);
    }
  }

  Future<int> insert(Recipe recipe, {int? userId}) async {
    final db = await AppDatabase.instance.database;

    return db.transaction((txn) async {
      final recipeId = await txn.insert('recipes', {
        'user_id': userId,
        'title': recipe.title,
        'category': recipe.category,
        'minutes': recipe.minutes,
        'difficulty': recipe.difficulty,
        'base_servings': recipe.baseServings,
        'image_path': recipe.imagePath,
      });

      for (final ing in recipe.ingredients) {
        await txn.insert('ingredients', {
          'recipe_id': recipeId,
          'amount': ing.amount,
          'unit': ing.unit,
          'name': ing.name,
        });
      }

      for (var i = 0; i < recipe.steps.length; i++) {
        await txn.insert('steps', {
          'recipe_id': recipeId,
          'position': i,
          'description': recipe.steps[i],
          'timer_minutes': recipe.stepTimers[i], // null, якщо таймера немає
        });
      }

      return recipeId;
    });
  }

    Future<List<Recipe>> getAll({int? userId}) async {
    final db = await AppDatabase.instance.database;

    final rows = userId == null
        ? await db.query('recipes', where: 'user_id IS NULL', orderBy: 'id')
        : await db.query(
            'recipes',
            where: 'user_id IS NULL OR user_id = ?',
            whereArgs: [userId],
            orderBy: 'id',
          );
    final result = <Recipe>[];

    for (final row in rows) {
      final id = row['id'] as int;

      final ingRows = await db.query(
        'ingredients',
        where: 'recipe_id = ?',
        whereArgs: [id],
        orderBy: 'id',
      );
      final stepRows = await db.query(
        'steps',
        where: 'recipe_id = ?',
        whereArgs: [id],
        orderBy: 'position',
      );

      final steps = <String>[];
      final timers = <int, int>{};
      for (var i = 0; i < stepRows.length; i++) {
        steps.add(stepRows[i]['description'] as String);
        final t = stepRows[i]['timer_minutes'] as int?;
        if (t != null) timers[i] = t;
      }

      result.add(Recipe(
        id: id,
        userId: row['user_id'] as int?,
        title: row['title'] as String,
        category: row['category'] as String,
        minutes: row['minutes'] as int,
        difficulty: row['difficulty'] as String,
        baseServings: row['base_servings'] as int,
        imagePath: row['image_path'] as String?,
        ingredients: [
          for (final r in ingRows)
            Ingredient(
              (r['amount'] as num).toDouble(),
              r['unit'] as String,
              r['name'] as String,
            ),
        ],
        steps: steps,
        stepTimers: timers,
      ));
    }
    return result;
  }

  Future<Set<int>> savedIds(int userId) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'saved_recipes',
      columns: ['recipe_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return {for (final r in rows) r['recipe_id'] as int};
  }

  // Додає рецепт у збережене або прибирає.
  Future<bool> toggleSaved(int userId, int recipeId) async {
    final db = await AppDatabase.instance.database;
    final exists = await db.query(
      'saved_recipes',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
    );
    if (exists.isEmpty) {
      await db.insert('saved_recipes', {'user_id': userId, 'recipe_id': recipeId});
      return true;
    }
    await db.delete(
      'saved_recipes',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
    );
    return false;
  }

  Future<List<Recipe>> getSaved(int userId) async {
    final ids = await savedIds(userId);
    final all = await getAll(userId: userId);
    return all.where((r) => ids.contains(r.id)).toList();
  }

    // створені рецепти користувача
  Future<int> countCreated(int userId) async {
    final db = await AppDatabase.instance.database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM recipes WHERE user_id = ?',
            [userId],
          ),
        ) ??
        0;
  }

  // збережені користувача
  Future<int> countSaved(int userId) async {
    final db = await AppDatabase.instance.database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM saved_recipes WHERE user_id = ?',
            [userId],
          ),
        ) ??
        0;
  }
  
  Future<void> delete(int recipeId, int userId) async {
    final db = await AppDatabase.instance.database;

    final rows = await db.query(
      'recipes',
      columns: ['image_path'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [recipeId, userId],
    );

    
    await db.delete(
      'recipes',
      where: 'id = ? AND user_id = ?',
      whereArgs: [recipeId, userId],
    );

    if (rows.isNotEmpty) {
      final path = rows.first['image_path'] as String?;
      if (path != null && !path.startsWith('assets/')) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
    }
  }

  Future<void> update(Recipe recipe, int userId) async {
    final id = recipe.id;
    if (id == null) return;
    final db = await AppDatabase.instance.database;

    await db.transaction((txn) async {
      final changed = await txn.update(
        'recipes',
        {
          'title': recipe.title,
          'category': recipe.category,
          'minutes': recipe.minutes,
          'difficulty': recipe.difficulty,
          'base_servings': recipe.baseServings,
          'image_path': recipe.imagePath,
        },
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );
      if (changed == 0) return; 

      await txn.delete('ingredients', where: 'recipe_id = ?', whereArgs: [id]);
      await txn.delete('steps', where: 'recipe_id = ?', whereArgs: [id]);

      for (final ing in recipe.ingredients) {
        await txn.insert('ingredients', {
          'recipe_id': id,
          'amount': ing.amount,
          'unit': ing.unit,
          'name': ing.name,
        });
      }
      for (var i = 0; i < recipe.steps.length; i++) {
        await txn.insert('steps', {
          'recipe_id': id,
          'position': i,
          'description': recipe.steps[i],
          'timer_minutes': recipe.stepTimers[i],
        });
      }
    });
  }

  Future<List<Recipe>> getCreated(int userId) async {
    final all = await getAll(userId: userId);
    return all.where((r) => r.userId == userId).toList();
  }
}