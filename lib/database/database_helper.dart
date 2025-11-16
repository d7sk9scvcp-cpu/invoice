import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'invoices.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Таблица категорий
    await db.execute('''
      CREATE TABLE categories(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        color TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Таблица товаров
    await db.execute('''
      CREATE TABLE products(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        price REAL NOT NULL,
        unit TEXT NOT NULL,
        description TEXT,
        barcode TEXT,
        createdAt INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (categoryId) REFERENCES categories (id)
      )
    ''');

    // Таблица накладных
    await db.execute('''
      CREATE TABLE invoices(
        id TEXT PRIMARY KEY,
        number TEXT NOT NULL,
        toCompany TEXT NOT NULL,
        fromCompany TEXT NOT NULL,
        date INTEGER NOT NULL,
        deliveredBy TEXT,
        receivedBy TEXT,
        createdAt INTEGER NOT NULL
      )
    ''');

    // Таблица позиций в накладных
    await db.execute('''
      CREATE TABLE invoice_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoiceId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        total REAL NOT NULL,
        categoryId TEXT,
        isEmpty INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (invoiceId) REFERENCES invoices (id) ON DELETE CASCADE,
        FOREIGN KEY (productId) REFERENCES products (id)
      )
    ''');

    // Создаем индексы для ускорения запросов
    await db.execute('CREATE INDEX idx_products_category ON products(categoryId)');
    await db.execute('CREATE INDEX idx_products_active ON products(isActive)');
    await db.execute('CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoiceId)');
    await db.execute('CREATE INDEX idx_invoices_date ON invoices(date)');
  }

  // Закрытие базы данных
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}