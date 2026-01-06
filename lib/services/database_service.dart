import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/menu_item.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final path = join(await getDatabasesPath(), 'brewview.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE menu_items(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL,
            isHot INTEGER DEFAULT 1,
            isIced INTEGER DEFAULT 0,
            isDecaf INTEGER DEFAULT 0,
            isNew INTEGER DEFAULT 0,
            isFavorite INTEGER DEFAULT 0
          )
        ''');
        
        // Insert sample data
        await insertSampleData(db);
      },
    );
  }

  Future<void> insertSampleData(Database db) async {
    final menuItems = [
      MenuItem(
        id: 1,
        name: 'Espresso',
        category: 'Coffee',
        description: 'Strong and concentrated coffee shot',
        price: 3.50,
        isHot: true,
        isIced: false,
      ),
      MenuItem(
        id: 2,
        name: 'Cappuccino',
        category: 'Coffee',
        description: 'Espresso with steamed milk and foam',
        price: 4.75,
        isHot: true,
        isIced: true,
      ),
      MenuItem(
        id: 3,
        name: 'Iced Americano',
        category: 'Coffee',
        description: 'Espresso with cold water over ice',
        price: 4.25,
        isHot: false,
        isIced: true,
      ),
      MenuItem(
        id: 4,
        name: 'Green Tea',
        category: 'Tea',
        description: 'Premium Japanese green tea leaves',
        price: 3.00,
        isHot: true,
        isIced: true,
      ),
      MenuItem(
        id: 5,
        name: 'Blueberry Muffin',
        category: 'Pastry',
        description: 'Freshly baked muffin with blueberries',
        price: 3.25,
        isHot: false,
        isIced: false,
      ),
      MenuItem(
        id: 6,
        name: 'Decaf Latte',
        category: 'Coffee',
        description: 'Decaffeinated espresso with steamed milk',
        price: 5.00,
        isHot: true,
        isIced: true,
        isDecaf: true,
      ),
      MenuItem(
        id: 7,
        name: 'Hot Chocolate',
        category: 'Other',
        description: 'Rich chocolate drink with whipped cream',
        price: 4.50,
        isHot: true,
        isIced: false,
      ),
      MenuItem(
        id: 8,
        name: 'Croissant',
        category: 'Pastry',
        description: 'Flaky French pastry',
        price: 3.75,
        isHot: false,
        isIced: false,
      ),
    ];

    for (var item in menuItems) {
      await db.insert('menu_items', item.toMap());
    }
  }

  Future<List<MenuItem>> getAllMenuItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('menu_items');
    return List.generate(maps.length, (i) => MenuItem.fromMap(maps[i]));
  }

  Future<List<MenuItem>> getItemsByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'menu_items',
      where: 'category = ?',
      whereArgs: [category],
    );
    return List.generate(maps.length, (i) => MenuItem.fromMap(maps[i]));
  }

  Future<List<MenuItem>> getFavoriteItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'menu_items',
      where: 'isFavorite = 1',
    );
    return List.generate(maps.length, (i) => MenuItem.fromMap(maps[i]));
  }

  Future<List<String>> getCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT category FROM menu_items',
    );
    return List.generate(maps.length, (i) => maps[i]['category'] as String);
  }

  Future<List<MenuItem>> searchItems(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'menu_items',
      where: 'name LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => MenuItem.fromMap(maps[i]));
  }

  Future<void> updateFavorite(int id, bool isFavorite) async {
    final db = await database;
    await db.update(
      'menu_items',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}