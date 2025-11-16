import 'package:invoice/services/data_service.dart';
import 'package:invoice/services/sqlite_data_service.dart';

class DataMigrationService {
  final DataService _oldService = DataService();
  final SqliteDataService _newService = SqliteDataService();

  Future<void> migrateAllData() async {
    print('Начинаем миграцию данных...');

    try {
      // Миграция категорий
      final categories = _oldService.getActiveCategories();
      print('Миграция ${categories.length} категорий...');
      for (final category in categories) {
        await _newService.addCategory(category);
      }

      // Миграция товаров
      final products = _oldService.getActiveProducts();
      print('Миграция ${products.length} товаров...');
      for (final product in products) {
        await _newService.addProduct(product);
      }

      // Миграция накладных
      final invoices = _oldService.getInvoices();
      print('Миграция ${invoices.length} накладных...');
      for (final invoice in invoices) {
        await _newService.addInvoice(invoice);
      }

      print('Миграция данных завершена успешно!');
    } catch (e) {
      print('Ошибка при миграции данных: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMigrationStats() async {
    final oldCategories = _oldService.getActiveCategories();
    final oldProducts = _oldService.getActiveProducts();
    final oldInvoices = _oldService.getInvoices();

    final newCategories = await _newService.getActiveCategories();
    final newProducts = await _newService.getActiveProducts();
    final newInvoices = await _newService.getInvoices();

    return {
      'old': {
        'categories': oldCategories.length,
        'products': oldProducts.length,
        'invoices': oldInvoices.length,
      },
      'new': {
        'categories': newCategories.length,
        'products': newProducts.length,
        'invoices': newInvoices.length,
      },
    };
  }
}