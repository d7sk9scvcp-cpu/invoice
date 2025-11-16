// lib/services/data_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/invoice.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  List<Category> _categories = [];
  List<Product> _products = [];
  List<Invoice> _invoices = [];

  // Инициализация
  Future<void> initialize() async {
    await _loadFromStorage();

    if (_categories.isEmpty) {
      await _createDefaultCategories();
    }
  }

  // Метод проверки пароля
  Future<bool> verifyPassword(String inputPassword) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString('app_password') ?? '1234';
    
    // ✅ ДОБАВИМ ОТЛАДОЧНЫЙ ВЫВОД
    print('Password verification:');
    print('  input: $inputPassword');
    print('  saved: $savedPassword');
    print('  match: ${inputPassword == savedPassword}');
    
    return inputPassword == savedPassword;
  } catch (e) {
    print('Error verifying password: $e');
    return false;
  }
}

  // ========== КАТЕГОРИИ ==========
  List<Category> getCategories() => List.from(_categories);

  List<Category> getActiveCategories() =>
      _categories.where((c) => c.isActive).toList();

  Future<void> addCategory(Category category) async {
    _categories.add(category);
    await _saveToStorage();
  }

  Future<void> updateCategory(Category updatedCategory) async {
    final index = _categories.indexWhere((c) => c.id == updatedCategory.id);
    if (index != -1) {
      _categories[index] = updatedCategory;
      await _saveToStorage();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index] = _categories[index].copyWith(isActive: false);
      await _saveToStorage();
    }
  }

  Category? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((c) => c.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  // ========== ТОВАРЫ ==========
  List<Product> getProducts() => List.from(_products);

  List<Product> getActiveProducts() =>
      _products.where((p) => p.isActive).toList();

  List<Product> getProductsByCategory(String categoryId) =>
      _products.where((p) => p.categoryId == categoryId && p.isActive).toList();

  Future<void> addProduct(Product product) async {
    _products.add(product);
    await _saveToStorage();
  }

  Future<void> updateProduct(Product updatedProduct) async {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      await _saveToStorage();
    }
  }

  Future<void> deleteProduct(String productId) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] = _products[index].copyWith(isActive: false);
      await _saveToStorage();
    }
  }

  Product? getProductById(String productId) {
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (e) {
      return null;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return getActiveProducts();

    final lowercaseQuery = query.toLowerCase();
    return _products
        .where(
          (product) =>
              product.isActive &&
              product.name.toLowerCase().contains(lowercaseQuery),
        )
        .toList();
  }

  // ========== НАКЛАДНЫЕ ==========
  List<Invoice> getInvoices() => List.from(_invoices);

  List<Invoice> getInvoicesByDate(DateTime date) {
    return _invoices
        .where(
          (invoice) =>
              invoice.date.year == date.year &&
              invoice.date.month == date.month &&
              invoice.date.day == date.day,
        )
        .toList();
  }

  Future<void> addInvoice(Invoice invoice) async {
    _invoices.add(invoice);
    await _saveToStorage();
  }

  Future<void> updateInvoice(Invoice updatedInvoice) async {
    final index = _invoices.indexWhere((i) => i.id == updatedInvoice.id);
    if (index != -1) {
      _invoices[index] = updatedInvoice;
      await _saveToStorage();
    }
  }

  Future<void> deleteInvoice(String invoiceId) async {
    _invoices.removeWhere((i) => i.id == invoiceId);
    await _saveToStorage();
  }

  // ========== СОХРАНЕНИЕ И ЗАГРУЗКА ==========
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();

    final categoriesJson = _categories.map((c) => c.toMap()).toList();
    await prefs.setString('categories', jsonEncode(categoriesJson));

    final productsJson = _products.map((p) => p.toMap()).toList();
    await prefs.setString('products', jsonEncode(productsJson));

    final invoicesJson = _invoices.map((i) => i.toMap()).toList();
    await prefs.setString('invoices', jsonEncode(invoicesJson));
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();

    // Категории
    final categoriesData = prefs.getString('categories');
    if (categoriesData != null && categoriesData.isNotEmpty) {
      try {
        final categoriesList = jsonDecode(categoriesData) as List;
        _categories = categoriesList
            .map((map) => Category.fromMap(Map<String, dynamic>.from(map)))
            .toList();
      } catch (e) {
        print('Ошибка загрузки категорий: $e');
      }
    }

    // Товары
    final productsData = prefs.getString('products');
    if (productsData != null && productsData.isNotEmpty) {
      try {
        final productsList = jsonDecode(productsData) as List;
        _products = productsList
            .map((map) => Product.fromMap(Map<String, dynamic>.from(map)))
            .toList();
      } catch (e) {
        print('Ошибка загрузки товаров: $e');
      }
    }

    // Накладные
    final invoicesData = prefs.getString('invoices');
    if (invoicesData != null && invoicesData.isNotEmpty) {
      try {
        final invoicesList = jsonDecode(invoicesData) as List;
        _invoices = invoicesList
            .map((map) => Invoice.fromMap(Map<String, dynamic>.from(map)))
            .toList();
      } catch (e) {
        print('Ошибка загрузки накладных: $e');
      }
    }
  }

  // ========== ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ==========
  Future<void> _createSampleProducts() async {
    if (_products.isNotEmpty) return; // Не создавать, если уже есть товары

    final sampleProducts = [
      Product(
        id: generateId(),
        name: 'Яблоки Голден',
        categoryId: '1',
        price: 150.0,
        unit: 'кг',
        description: 'Свежие яблоки сорта Голден',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Картофель молодой',
        categoryId: '2',
        price: 45.0,
        unit: 'кг',
        description: 'Молодой картофель',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Клубника',
        categoryId: '3',
        price: 300.0,
        unit: 'кг',
        description: 'Свежая клубника',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Петрушка',
        categoryId: '4',
        price: 80.0,
        unit: 'пучок',
        description: 'Свежая петрушка',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Изюм',
        categoryId: '5',
        price: 200.0,
        unit: 'кг',
        description: 'Кишмиш',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Вода минеральная',
        categoryId: '6',
        price: 50.0,
        unit: 'шт',
        description: 'Вода 1.5л',
        createdAt: DateTime.now(),
      ),
      Product(
        id: generateId(),
        name: 'Грецкие орехи',
        categoryId: '7',
        price: 500.0,
        unit: 'кг',
        description: 'Очищенные грецкие орехи',
        createdAt: DateTime.now(),
      ),
    ];

    _products.addAll(sampleProducts);
  }

  Future<void> _createDefaultCategories() async {
    final defaultCategories = [
      Category(
        id: '1',
        name: 'Фрукты',
        description: 'Свежие фрукты',
        color: '#34A853',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '2',
        name: 'Овощи',
        description: 'Свежие овощи',
        color: '#FBBC05',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '3',
        name: 'Ягоды',
        description: 'Свежие и замороженные ягоды',
        color: '#EA4335',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '4',
        name: 'Зелень',
        description: 'Свежая зелень',
        color: '#4285F4',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '5',
        name: 'Сухофрукты',
        description: 'Сушеные фрукты и орехи',
        color: '#8B4513',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '6',
        name: 'Напитки',
        description: 'Безалкогольные напитки',
        color: '#1E90FF',
        createdAt: DateTime.now(),
      ),
      Category(
        id: '7',
        name: 'Орехи',
        description: 'Различные виды орехов',
        color: '#D2691E',
        createdAt: DateTime.now(),
      ),
    ];

    _categories.addAll(defaultCategories);
    await _createSampleProducts();
    await _saveToStorage();
  }

  // Метод для очистки данных (используйте временно)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('categories');
    await prefs.remove('products');
    await prefs.remove('invoices');

    _categories.clear();
    _products.clear();
    _invoices.clear();

    await _createDefaultCategories();
  }

  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
