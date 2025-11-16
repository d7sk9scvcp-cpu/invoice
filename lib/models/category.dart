// lib/models/category.dart
class Category {
  final String id;
  final String name;
  final String? description;
  final String color; // Цвет для визуального выделения
  final DateTime createdAt;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.color = '#4285F4', // Синий по умолчанию
    required this.createdAt,
    this.isActive = true,
  });

  // Конвертация в Map для сохранения
  Map<String, dynamic> toMap() {
  return {
    'id': id,
    'name': name,
    'description': description,
    'color': color,
    'createdAt': createdAt.millisecondsSinceEpoch, // int
    'isActive': isActive, // bool
  };
}

// Создание из Map
factory Category.fromMap(Map<String, dynamic> map) {
  return Category(
    id: map['id']?.toString() ?? '', // ✅ гарантируем String
    name: map['name']?.toString() ?? '',
    description: map['description']?.toString(),
    color: map['color']?.toString() ?? '#4285F4',
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      map['createdAt'] is int ? map['createdAt'] : 0, // ✅ гарантируем int
    ),
    isActive: map['isActive'] ?? true, // ✅ гарантируем bool
  );
}

  // Копирование с изменениями
  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? color,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}