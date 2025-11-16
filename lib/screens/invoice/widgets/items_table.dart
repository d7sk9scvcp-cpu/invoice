import 'package:flutter/material.dart';
import 'package:invoice/models/invoice.dart';
import 'package:invoice/models/product.dart';
import 'package:invoice/screens/select_products_screen.dart';
import 'package:invoice/services/data_service.dart';
import 'base_table.dart';

class ItemsTable extends StatefulWidget {
  final List<InvoiceItem> items;
  final Function(int index) onRemoveItem;
  final Function(int index, {String? productName, int? quantity, double? price}) onUpdateItem;
  final bool isCompactMode;
  final DataService dataService;

  const ItemsTable({
    Key? key,
    required this.items,
    required this.onRemoveItem,
    required this.onUpdateItem,
    required this.dataService,
    this.isCompactMode = false,
  }) : super(key: key);

  @override
  _ItemsTableState createState() => _ItemsTableState();
}

class _ItemsTableState extends State<ItemsTable> {
  void _openProductSelectionDialog() async {
    final selectedProducts = widget.items
        .where((item) => item.productName.isNotEmpty && item.productId.isNotEmpty)
        .map((item) => widget.dataService.getProductById(item.productId))
        .where((product) => product != null)
        .cast<Product>()
        .toList();

    final List<Product>? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelectProductsScreen(
          dataService: widget.dataService,
          initiallySelectedProducts: selectedProducts,
        ),
      ),
    );

    if (result != null && result.isNotEmpty) {
      _addProductsToTable(result);
    }
  }

  void _addProductsToTable(List<Product> products) {
    int currentIndex = 0;
    
    for (final product in products) {
      // Ищем первую пустую строку
      while (currentIndex < widget.items.length && 
             widget.items[currentIndex].productName.isNotEmpty) {
        currentIndex++;
      }
      
      if (currentIndex >= widget.items.length) {
        break; // Нет свободных строк
      }
      
      // Добавляем товар
      widget.onUpdateItem(
        currentIndex,
        productName: product.name,
        price: product.price,
        quantity: 1,
      );
      
      currentIndex++;
    }
    
    // Показываем сообщение если не все товары поместились
    if (currentIndex >= widget.items.length && products.length > currentIndex) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Добавлено ${currentIndex} товаров. Не все товары поместились в таблицу.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Кнопка выбора товаров из списка
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: ElevatedButton.icon(
            onPressed: _openProductSelectionDialog,
            icon: Icon(Icons.add_shopping_cart),
            label: Text('ВЫБРАТЬ ТОВАРЫ ИЗ СПИСКА'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 48),
              backgroundColor: Colors.green[700],
            ),
          ),
        ),
        
        // Основная таблица
        BaseInvoiceTable(
          items: widget.items,
          onRemoveItem: widget.onRemoveItem,
          onUpdateItem: widget.onUpdateItem,
          dataService: widget.dataService,
          isCompactMode: widget.isCompactMode,
        ),
      ],
    );
  }
}