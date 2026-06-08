import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'product_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('abicell.db');

    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,

      onCreate: _createDB,

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE products ADD COLUMN barcode TEXT');
        }

        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE transactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              type TEXT,
              amount INTEGER,
              method TEXT,
              date TEXT
            )
          ''');
        }
      },
    );
  }

  Future _createDB(Database db, int version) async {
    // TABLE PRODUCTS
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        barcode TEXT NOT NULL,
        description TEXT,
        unit TEXT,
        stock INTEGER,
        buyPrice INTEGER,
        sellPrice INTEGER
      )
    ''');

    // TABLE TRANSACTIONS
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        type TEXT,
        amount INTEGER,
        method TEXT,
        date TEXT
      )
    ''');
  }

  // =========================
  // UPDATE STOCK
  // =========================

  Future<void> updateProductStock(int productId, int newStock) async {
    final db = await database;

    int count = await db.update(
      'products',
      {'stock': newStock},
      where: 'id = ?',
      whereArgs: [productId],
    );

    print("Update berhasil untuk ID: $productId. Baris terupdate: $count");
  }

  // =========================
  // UPDATE PRODUCT
  // =========================

  Future<void> updateProduct(Product product) async {
    final db = await database;

    await db.update(
      'products',
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // =========================
  // INSERT PRODUCT
  // =========================

  Future<int> insertProduct(Product product) async {
    final db = await instance.database;

    return await db.insert('products', product.toJson());
  }

  // =========================
  // READ PRODUCTS
  // =========================

  Future<List<Product>> readAllProducts() async {
    final db = await instance.database;

    final result = await db.query('products', orderBy: 'name ASC');

    return result.map((json) => Product.fromJson(json)).toList();
  }

  // =========================
  // DELETE PRODUCT
  // =========================

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;

    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // =========================
  // INSERT TRANSACTION
  // =========================

  Future<int> insertTransaction(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert('transactions', data);
  }

  

  // =========================
  // READ ALL TRANSACTIONS
  // =========================

  Future<List<Map<String, dynamic>>> readTransactions() async {
    final db = await database;

    return await db.query('transactions', orderBy: 'id DESC');
  }
  
  // =========================
  // SEARCH PRODUCT BY BARCODE
  // =========================

  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await instance.database;

    final result = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Product.fromJson(result.first);
    } else {
      return null;
    }
  }
}
