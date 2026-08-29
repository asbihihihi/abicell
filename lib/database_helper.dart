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
      version: 4,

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

        if (oldVersion < 4) {
          await db.execute('ALTER TABLE transactions ADD COLUMN customer TEXT');
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN paidAmount INTEGER',
          );
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN changeAmount INTEGER',
          );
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
              date TEXT,
              customer TEXT,
              paidAmount INTEGER,
              changeAmount INTEGER
      )
    ''');
  }

  // =========================
  // UPDATE STOCK
  // =========================

  Future<void> updateProductStock(int productId, int newStock) async {
    final db = await database;

    await db.update(
      'products',
      {'stock': newStock},
      where: 'id = ?',
      whereArgs: [productId],
    );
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

  Future<CashSale> completeCashSale({
    required List<CartItem> items,
    required int totalAmount,
    required int paidAmount,
    required String customer,
  }) async {
    if (items.isEmpty) {
      throw const SaleException('Keranjang kosong.');
    }
    if (paidAmount < totalAmount) {
      throw const SaleException('Uang pembayaran kurang.');
    }

    final db = await database;
    return db.transaction((txn) async {
      final quantities = <int, int>{};
      final productNames = <int, String>{};
      for (final item in items) {
        final productId = item.product.id;
        if (productId == null) {
          throw const SaleException('Produk tidak memiliki ID database.');
        }
        if (item.quantity <= 0) {
          throw const SaleException('Jumlah produk harus lebih dari nol.');
        }
        quantities[productId] = (quantities[productId] ?? 0) + item.quantity;
        productNames[productId] = item.product.name;
      }

      for (final entry in quantities.entries) {
        final rows = await txn.query(
          'products',
          columns: ['stock'],
          where: 'id = ?',
          whereArgs: [entry.key],
          limit: 1,
        );
        final stock = rows.isEmpty ? 0 : (rows.first['stock'] as int? ?? 0);
        if (stock < entry.value) {
          throw SaleException(
            'Stok ${productNames[entry.key] ?? 'produk'} tidak mencukupi.',
          );
        }
      }

      for (final entry in quantities.entries) {
        final updatedRows = await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? '
          'WHERE id = ? AND stock >= ?',
          [entry.value, entry.key, entry.value],
        );
        if (updatedRows != 1) {
          throw SaleException(
            'Stok ${productNames[entry.key] ?? 'produk'} tidak mencukupi.',
          );
        }
      }

      final date = DateTime.now().toIso8601String();
      final normalizedCustomer = customer.trim().isEmpty
          ? 'Umum'
          : customer.trim();
      final transactionId = await txn.insert('transactions', {
        'title': 'Pembelian Barang',
        'type': 'Barang',
        'amount': totalAmount,
        'method': 'Cash',
        'date': date,
        'customer': normalizedCustomer,
        'paidAmount': paidAmount,
        'changeAmount': paidAmount - totalAmount,
      });
      return CashSale(
        id: transactionId,
        totalAmount: totalAmount,
        paidAmount: paidAmount,
        changeAmount: paidAmount - totalAmount,
        customer: normalizedCustomer,
        date: date,
      );
    });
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

class SaleException implements Exception {
  final String message;

  const SaleException(this.message);

  @override
  String toString() => message;
}

class CashSale {
  final int id;
  final int totalAmount;
  final int paidAmount;
  final int changeAmount;
  final String customer;
  final String date;

  const CashSale({
    required this.id,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    required this.customer,
    required this.date,
  });
}
