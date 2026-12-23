import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class OrderDatabase {
  OrderDatabase._();

  static final OrderDatabase instance = OrderDatabase._();
  static const _databaseName = 'grocery_orders.db';
  static const _databaseVersion = 1;
  static const _tableName = 'orders';

  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      join(databasePath, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            itemName TEXT NOT NULL,
            price REAL NOT NULL,
            addons TEXT NOT NULL,
            totalCost REAL NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertOrder({
    required String itemName,
    required double price,
    required List<String> addons,
    required double totalCost,
  }) async {
    final db = await database;
    return db.insert(_tableName, {
      'itemName': itemName,
      'price': price,
      'addons': addons.isEmpty ? 'None' : addons.join(', '),
      'totalCost': totalCost,
    });
  }

  Future<List<Map<String, Object?>>> getRecentOrders() async {
    final db = await database;
    return db.query(_tableName, orderBy: 'id DESC', limit: 5);
  }
}
