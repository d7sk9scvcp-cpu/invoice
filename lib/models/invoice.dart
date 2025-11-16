// lib/models/invoice.dart
import 'product.dart';

class Invoice {
  final String id;
  final String number;
  final String to;
  final String from;
  final DateTime date;
  final List<InvoiceItem> items;
  final String deliveredBy;
  final String receivedBy;
  
  Invoice({
    required this.id,
    required this.number,
    required this.to,
    required this.from,
    required this.date,
    required this.items,
    required this.deliveredBy,
    required this.receivedBy,
  });

  // Метод для вычисления общей суммы накладной
  double get totalSum {
    return items.fold(0.0, (sum, item) => sum + item.total);
  }

  // Конвертация в Map для сохранения
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'to': to,
      'from': from,
      'date': date.millisecondsSinceEpoch,
      'items': items.map((item) => item.toMap()).toList(),
      'deliveredBy': deliveredBy,
      'receivedBy': receivedBy,
    };
  }

  // Создание из Map
  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id']?.toString() ?? '',
      number: map['number']?.toString() ?? '',
      to: map['to']?.toString() ?? '',
      from: map['from']?.toString() ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(
        map['date'] is int ? map['date'] : DateTime.now().millisecondsSinceEpoch,
      ),
      items: (map['items'] as List? ?? []).map((item) => InvoiceItem.fromMap(item)).toList(),
      deliveredBy: map['deliveredBy']?.toString() ?? '',
      receivedBy: map['receivedBy']?.toString() ?? '',
    );
  }

  // Копирование с изменениями
  Invoice copyWith({
    String? id,
    String? number,
    String? to,
    String? from,
    DateTime? date,
    List<InvoiceItem>? items,
    String? deliveredBy,
    String? receivedBy,
  }) {
    return Invoice(
      id: id ?? this.id,
      number: number ?? this.number,
      to: to ?? this.to,
      from: from ?? this.from,
      date: date ?? this.date,
      items: items ?? this.items,
      deliveredBy: deliveredBy ?? this.deliveredBy,
      receivedBy: receivedBy ?? this.receivedBy,
    );
  }
}

class InvoiceItem {
  String productId;
  String productName;
  int quantity;
  double price;
  double total;
  bool isEmpty;
  String? categoryId;
  
  InvoiceItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.total,
    this.isEmpty = false,
    this.categoryId,
  });

  void calculateTotal() {
    total = quantity * price;
  }

  InvoiceItem copyWith({
    String? productId,
    String? productName,
    int? quantity,
    double? price,
    bool? isEmpty,
    String? categoryId,
  }) {
    return InvoiceItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      total: (quantity ?? this.quantity) * (price ?? this.price),
      isEmpty: isEmpty ?? this.isEmpty,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  // Метод для создания пустой строки
  static InvoiceItem empty() {
  return InvoiceItem(
    productId: '',
    productName: '',
    quantity: 0,
    price: 0.0,
    total: 0.0,
    isEmpty: true,
    categoryId: null,
  );
}
  // Конструктор для создания из Product
  factory InvoiceItem.fromProduct(Product product, {int quantity = 1}) {
    return InvoiceItem(
      productId: product.id,
      productName: product.name,
      quantity: quantity,
      price: product.price,
      total: product.price * quantity,
      categoryId: product.categoryId,
      isEmpty: false,
    );
  }

  // Конвертация в Map для сохранения
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'total': total,
      'isEmpty': isEmpty,
      'categoryId': categoryId,
    };
  }

  // Создание из Map
  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      productId: map['productId']?.toString() ?? '',
      productName: map['productName']?.toString() ?? '',
      quantity: (map['quantity'] is num ? map['quantity'].toInt() : 0),
      price: (map['price'] is num ? map['price'].toDouble() : 0.0),
      total: (map['total'] is num ? map['total'].toDouble() : 0.0),
      isEmpty: map['isEmpty'] ?? false,
      categoryId: map['categoryId']?.toString(),
    );
  }
}