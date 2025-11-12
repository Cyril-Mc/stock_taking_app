import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Future<void> updateItemQuantity(int id, int quantity) async {
    final db = await getDB();
    await db.update(
      "stock",
      {"quantity": quantity},
      where: "id = ?",
      whereArgs: [id],
    );
  }
  static Future<void> updateItemCategory(int id, String category) async {
    final db = await getDB();
    await db.update(
      "stock",
      {"category": category},
      where: "id = ?",
      whereArgs: [id],
    );
  }
  static Map<String, dynamic>? currentUser;
  static Database? _db;

  static Future<Database> getDB() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), "stock.db"),
      version: 3,
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE stock(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, quantity INTEGER, category TEXT)",
        );
        await db.execute(
          "CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, email TEXT UNIQUE, password TEXT)",
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute("ALTER TABLE stock ADD COLUMN category TEXT");
        }
      },
    );
    return _db!;
  }

    static Future<Map<String, dynamic>?> getUserByNameAndPassword(String name, String password) async {
    final db = await getDB();
    final result = await db.query(
      "users",
      where: "name = ? AND password = ?",
      whereArgs: [name, password],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  static Future<void> registerUser(String name, String email, String password) async {
    final db = await getDB();
    await db.insert(
      "users",
      {"name": name, "email": email, "password": password},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getUserByEmailAndPassword(String email, String password) async {
    final db = await getDB();
    final result = await db.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  static Future<void> insertItem(String name, int quantity) async {
    final db = await getDB();
    await db.insert('stock', {
      'name': name,
      'quantity': quantity,
      'category': 'Other', // Default category for now
    });
  }

  static Future<List<Map<String, dynamic>>> getItems() async {
    final db = await getDB();
    return db.query("stock");
  }

  static Future<void> deleteItem(int id) async {
    final db = await getDB();
    await db.delete("stock", where: "id = ?", whereArgs: [id]);
  }

}
