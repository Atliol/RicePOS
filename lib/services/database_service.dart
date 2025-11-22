// ignore: depend_on_referenced_packages
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart'; // Model ကို လှမ်းချိတ်ရန်
import '../models/transaction.dart';


class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('rice_shop.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await _ensureTransactionColumns(db);
      },
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
    CREATE TABLE products (
      id $idType,
      name $textType,
      category $textType,
      buyingPrice $realType,
      sellingPrice $realType,
      stock $intType
    )
    ''');

    await db.execute('''
    CREATE TABLE transactions (
      id $idType,
      productId $intType,
      productName $textType,
      quantity $intType,
      totalCost $realType,
      totalRevenue $realType,
      profit $realType,
      discount $realType,
      customerName $textType,
      paymentType $textType,
      amountReceived $realType,
      balance $realType,
      date $textType
    )
    ''');
  }

  // Migration helper: add new columns if missing (safe for older DBs)
  Future<void> _ensureTransactionColumns(Database db) async {
    try {
      final cols = await db.rawQuery("PRAGMA table_info(transactions)");
      final names = cols.map((r) => r['name'] as String).toList();

      if (!names.contains('discount')) {
        await db.execute('ALTER TABLE transactions ADD COLUMN discount REAL DEFAULT 0.0');
      }
      if (!names.contains('customerName')) {
        await db.execute("ALTER TABLE transactions ADD COLUMN customerName TEXT DEFAULT ''");
      }
      if (!names.contains('paymentType')) {
        await db.execute("ALTER TABLE transactions ADD COLUMN paymentType TEXT DEFAULT 'cash'");
      }
      if (!names.contains('amountReceived')) {
        await db.execute('ALTER TABLE transactions ADD COLUMN amountReceived REAL DEFAULT 0.0');
      }
      if (!names.contains('balance')) {
        await db.execute('ALTER TABLE transactions ADD COLUMN balance REAL DEFAULT 0.0');
      }
    } catch (e) {
      // If transactions table doesn't exist yet, ignore - will be created on onCreate
    }
  }

  // --- Product Operations ---
  Future<Product> createProduct(Product product) async {
    final db = await instance.database;
    final id = await db.insert('products', product.toMap());
    return Product(
      id: id,
      name: product.name,
      category: product.category,
      buyingPrice: product.buyingPrice,
      sellingPrice: product.sellingPrice,
      stock: product.stock,
    );
  }

  Future<Product?> readProduct(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      columns: ['id', 'name', 'category', 'buyingPrice', 'sellingPrice', 'stock'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<List<Product>> readAllProducts() async {
    final db = await instance.database;
    final orderBy = 'name ASC';
    final result = await db.query('products', orderBy: orderBy);
    return result.map((json) => Product.fromMap(json)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Transaction Operations ---
  Future<SaleTransaction> createTransaction(SaleTransaction transaction) async {
    final db = await instance.database;
    final id = await db.insert('transactions', transaction.toMap());
    return SaleTransaction(
        id: id,
        productId: transaction.productId,
        productName: transaction.productName,
        quantity: transaction.quantity,
        totalCost: transaction.totalCost,
        totalRevenue: transaction.totalRevenue,
        profit: transaction.profit,
        discount: transaction.discount,
        customerName: transaction.customerName,
        paymentType: transaction.paymentType,
        amountReceived: transaction.amountReceived,
        balance: transaction.balance,
        date: transaction.date
    );
  }

  Future<List<SaleTransaction>> readTransactionsByDate(String datePrefix) async {
    final db = await instance.database;
    // Simple string matching for YYYY-MM-DD
    final result = await db.query(
      'transactions',
      where: 'date LIKE ?',
      whereArgs: ['$datePrefix%'],
      orderBy: 'date DESC'
    );
    return result.map((json) => SaleTransaction.fromMap(json)).toList();
  }

  // Read transactions between two ISO date-time strings (inclusive)
  Future<List<SaleTransaction>> readTransactionsBetween(String startIso, String endIso) async {
    final db = await instance.database;
    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startIso, endIso],
      orderBy: 'date DESC',
    );
    return result.map((json) => SaleTransaction.fromMap(json)).toList();
  }
}