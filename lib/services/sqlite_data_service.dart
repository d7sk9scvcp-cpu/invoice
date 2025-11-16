import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/invoice.dart';

class SqliteDataService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // ========== ОБЩИЕ МЕТОДЫ ==========
  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  // ========== КАТЕГОРИИ ==========
  Future<void> addCategory(Category category) async {
    final db = await _databaseHelper.database;
    await db.insert('categories', category.toMap());
  }

  Future<void> updateCategory(Category category) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [categoryId],
    );
  }

  Future<List<Category>> getCategories() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  Future<List<Category>> getActiveCategories() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'isActive = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  Future<Category?> getCategoryById(String categoryId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [categoryId],
    );
    if (maps.isEmpty) return null;
    return Category.fromMap(maps.first);
  }

  // ========== ТОВАРЫ ==========
  Future<void> addProduct(Product product) async {
    final db = await _databaseHelper.database;
    await db.insert('products', product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    final db = await _databaseHelper.database;
    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String productId) async {
    final db = await _databaseHelper.database;
    await db.update(
      'products',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<List<Product>> getProducts() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getActiveProducts() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'isActive = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getProductsByCategory(String categoryId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'categoryId = ? AND isActive = ?',
      whereArgs: [categoryId, 1],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<Product?> getProductById(String productId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
    );
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  Future<List<Product>> searchProducts(String query) async {
    if (query.isEmpty) return getActiveProducts();

    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'isActive = ? AND (name LIKE ? OR description LIKE ?)',
      whereArgs: [1, '%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // ========== НАКЛАДНЫЕ ==========
  Future<void> addInvoice(Invoice invoice) async {
    final db = await _databaseHelper.database;
    
    final batch = db.batch();
    
    // Добавляем накладную
    batch.insert('invoices', {
      ...invoice.toMap(),
      'toCompany': invoice.to,    // Переименовываем для избежания конфликта с SQL ключевым словом
      'fromCompany': invoice.from,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    
    // Добавляем позиции накладной
    for (final item in invoice.items) {
      if (!item.isEmpty) {
        batch.insert('invoice_items', {
          ...item.toMap(),
          'invoiceId': invoice.id,
          'isEmpty': item.isEmpty ? 1 : 0,
        });
      }
    }
    
    await batch.commit();
  }

  Future<void> updateInvoice(Invoice invoice) async {
    final db = await _databaseHelper.database;
    
    await db.transaction((txn) async {
      // Обновляем накладную
      await txn.update(
        'invoices',
        {
          ...invoice.toMap(),
          'toCompany': invoice.to,
          'fromCompany': invoice.from,
        },
        where: 'id = ?',
        whereArgs: [invoice.id],
      );
      
      // Удаляем старые позиции
      await txn.delete(
        'invoice_items',
        where: 'invoiceId = ?',
        whereArgs: [invoice.id],
      );
      
      // Добавляем новые позиции
      for (final item in invoice.items) {
        if (!item.isEmpty) {
          await txn.insert('invoice_items', {
            ...item.toMap(),
            'invoiceId': invoice.id,
            'isEmpty': item.isEmpty ? 1 : 0,
          });
        }
      }
    });
  }

  Future<void> deleteInvoice(String invoiceId) async {
    final db = await _databaseHelper.database;
    
    await db.transaction((txn) async {
      // Удаляем позиции накладной
      await txn.delete(
        'invoice_items',
        where: 'invoiceId = ?',
        whereArgs: [invoiceId],
      );
      
      // Удаляем накладную
      await txn.delete(
        'invoices',
        where: 'id = ?',
        whereArgs: [invoiceId],
      );
    });
  }

  Future<List<Invoice>> getInvoices() async {
    final db = await _databaseHelper.database;
    
    final List<Map<String, dynamic>> invoiceMaps = await db.query(
      'invoices',
      orderBy: 'date DESC',
    );

    List<Invoice> invoices = [];
    for (final invoiceMap in invoiceMaps) {
      final items = await _getInvoiceItems(invoiceMap['id']);
      invoices.add(Invoice.fromMap({
        ...invoiceMap,
        'to': invoiceMap['toCompany'],
        'from': invoiceMap['fromCompany'],
        'items': items,
      }));
    }

    return invoices;
  }

  Future<List<Invoice>> getInvoicesByDate(DateTime date) async {
    final db = await _databaseHelper.database;
    
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final List<Map<String, dynamic>> invoiceMaps = await db.query(
      'invoices',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch],
      orderBy: 'date DESC',
    );

    List<Invoice> invoices = [];
    for (final invoiceMap in invoiceMaps) {
      final items = await _getInvoiceItems(invoiceMap['id']);
      invoices.add(Invoice.fromMap({
        ...invoiceMap,
        'to': invoiceMap['toCompany'],
        'from': invoiceMap['fromCompany'],
        'items': items,
      }));
    }

    return invoices;
  }

  Future<List<InvoiceItem>> _getInvoiceItems(String invoiceId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> itemMaps = await db.query(
      'invoice_items',
      where: 'invoiceId = ?',
      whereArgs: [invoiceId],
    );

    return itemMaps.map((map) => InvoiceItem.fromMap({
      ...map,
      'isEmpty': map['isEmpty'] == 1,
    })).toList();
  }

  Future<Invoice?> getInvoiceById(String invoiceId) async {
    final db = await _databaseHelper.database;
    
    final List<Map<String, dynamic>> invoiceMaps = await db.query(
      'invoices',
      where: 'id = ?',
      whereArgs: [invoiceId],
    );

    if (invoiceMaps.isEmpty) return null;

    final items = await _getInvoiceItems(invoiceId);
    return Invoice.fromMap({
      ...invoiceMaps.first,
      'to': invoiceMaps.first['toCompany'],
      'from': invoiceMaps.first['fromCompany'],
      'items': items,
    });
  }

  // Закрытие соединения с БД
  Future<void> close() async {
    await _databaseHelper.close();
  }
}