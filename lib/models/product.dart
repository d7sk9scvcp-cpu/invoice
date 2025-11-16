// lib/models/product.dart
class Product {
  final String id;
  final String name;
  final String categoryId;
  final double price;
  final String unit; // кг, шт, упаковка
  final String? description;
  final String? barcode;
  final DateTime createdAt;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    this.unit = 'шт',
    this.description,
    this.barcode,
    required this.createdAt,
    this.isActive = true,
  });

  // Конвертация в Map для сохранения
  Map<String, dynamic> toMap() {
  return {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'price': price, // double
    'unit': unit,
    'description': description,
    'barcode': barcode,
    'createdAt': createdAt.millisecondsSinceEpoch, // int
    'isActive': isActive, // bool
  };
}

// Создание из Map
factory Product.fromMap(Map<String, dynamic> map) {
  return Product(
    id: map['id']?.toString() ?? '', // ✅ гарантируем String
    name: map['name']?.toString() ?? '',
    categoryId: map['categoryId']?.toString() ?? '',
    price: (map['price'] is num ? map['price'].toDouble() : 0.0), // ✅ гарантируем double
    unit: map['unit']?.toString() ?? 'шт',
    description: map['description']?.toString(),
    barcode: map['barcode']?.toString(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      map['createdAt'] is int ? map['createdAt'] : 0, // ✅ гарантируем int
    ),
    isActive: map['isActive'] ?? true, // ✅ гарантируем bool
  );
}

  // Копирование с изменениями
  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    double? price,
    String? unit,
    String? description,
    String? barcode,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}