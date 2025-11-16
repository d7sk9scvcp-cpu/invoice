// lib/screens/invoice/invoice_screen.dart
import 'package:flutter/material.dart';
import '../../models/invoice.dart';
import '../../services/data_service.dart';
import 'widgets/invoice_header.dart';
import 'widgets/items_table.dart';
import 'widgets/signatures.dart';

class InvoiceScreen extends StatefulWidget {
  @override
  _InvoiceScreenState createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _deliveredByController = TextEditingController();
  final TextEditingController _receivedByController = TextEditingController();

  List<InvoiceItem> _items = [];

  @override
  void initState() {
    super.initState();
    _items = List.generate(15, (index) => InvoiceItem.empty());
  }

  void _removeItem(int index) {
    if (index >= _items.length) return;
    setState(() {
      _items[index] = InvoiceItem.empty();
    });
  }

  void _updateItem(
    int index, {
    String? productName,
    int? quantity,
    double? price,
  }) {
    if (index >= _items.length) return;

    setState(() {
      final oldItem = _items[index];
      final newItem = oldItem.copyWith(
        productName: productName ?? oldItem.productName,
        quantity: quantity ?? oldItem.quantity,
        price: price ?? oldItem.price,
        isEmpty: false,
      );
      newItem.calculateTotal();

      // ✅ ВАЖНО: Создаем новый список
      final newItems = List<InvoiceItem>.from(_items);
      newItems[index] = newItem;
      _items = newItems;
    });
  }

  // ✅ ДОБАВЛЯЕМ ПЕРЕМЕННЫЕ ДЛЯ ВАЛИДАЦИИ
  bool _isFormValid = true;
  String _validationError = '';

  // ✅ МЕТОД ВАЛИДАЦИИ
  bool _validateForm() {
    final filledItems = _items
        .where((item) => item.productName.isNotEmpty)
        .toList();

    // Проверяем обязательные поля
    if (_toController.text.trim().isEmpty) {
      _validationError = 'Заполните поле "Кому" (Получатель)';
      return false;
    }

    if (_fromController.text.trim().isEmpty) {
      _validationError = 'Заполните поле "От кого" (Поставщик)';
      return false;
    }

    if (filledItems.isEmpty) {
      _validationError = 'Добавьте хотя бы один товар в накладную';
      return false;
    }

    // Проверяем что у всех товаров есть количество и цена
    for (final item in filledItems) {
      if (item.quantity <= 0) {
        _validationError =
            'У товара "${item.productName}" должно быть количество больше 0';
        return false;
      }
      if (item.price <= 0) {
        _validationError =
            'У товара "${item.productName}" должна быть цена больше 0';
        return false;
      }
    }

    _validationError = '';
    return true;
  }

  // ✅ УЛУЧШАЕМ МЕТОД СОХРАНЕНИЯ
  void _saveInvoice() {
    if (!_validateForm()) {
      setState(() {
        _isFormValid = false;
      });

      // Показываем ошибку
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_validationError),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _isFormValid = true;
    });

    final filledItems = _items
        .where((item) => item.productName.isNotEmpty)
        .toList();

    final invoice = Invoice(
      id: _dataService.generateId(),
      number: _numberController.text.isEmpty ? '001' : _numberController.text,
      to: _toController.text,
      from: _fromController.text,
      date: DateTime.now(),
      items: filledItems,
      deliveredBy: _deliveredByController.text,
      receivedBy: _receivedByController.text,
    );

    _dataService.addInvoice(invoice);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Накладная ${invoice.number} сохранена'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final bool isTabletMode = screenWidth > 600;
    final bool isCompactMode = screenHeight < 700;

    return Scaffold(
      appBar: AppBar(
        title: Text('Товарная накладная'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveInvoice,
            tooltip: 'Сохранить накладную',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isCompactMode ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ ПЕРЕДАЕМ ФЛАГ ОШИБОК
            InvoiceHeader(
              toController: _toController,
              fromController: _fromController,
              numberController: _numberController,
              isCompactMode: isCompactMode,
              showErrors:
                  !_isFormValid, // ✅ ПОКАЗЫВАТЬ ОШИБКИ ЕСЛИ ФОРМА НЕВАЛИДНА
            ),

            SizedBox(height: isCompactMode ? 16 : 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ТОВАРНАЯ ЧАСТЬ',
                  style: TextStyle(
                    fontSize: isCompactMode ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompactMode ? 12 : 16,
                    vertical: isCompactMode ? 4 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_items.where((item) => item.productName.isNotEmpty).length}/15 позиций',
                    style: TextStyle(
                      fontSize: isCompactMode ? 12 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: isCompactMode ? 8 : 12),

            // ✅ ОБНОВЛЯЕМ: Передаем dataService в ItemsTable
            ItemsTable(
              items: _items,
              onRemoveItem: _removeItem,
              onUpdateItem: _updateItem,
              dataService: _dataService, // ✅ ВАЖНО: передаем dataService
              isCompactMode: isCompactMode,
            ),

            SizedBox(height: isCompactMode ? 12 : 16),

            Signatures(
              deliveredByController: _deliveredByController,
              receivedByController: _receivedByController,
              isCompactMode: isCompactMode,
            ),
          ],
        ),
      ),
    );
  }
}

// Добавляем этот класс в конец файла invoice_screen.dart:

class InvoiceScreenContent extends StatelessWidget {
  final TextEditingController toController;
  final TextEditingController fromController;
  final TextEditingController numberController;
  final TextEditingController deliveredByController;
  final TextEditingController receivedByController;
  final List<InvoiceItem> items;
  final Function(int index, {String? productName, int? quantity, double? price}) onUpdateItem;
  final Function(int index) onRemoveItem;
  final bool isEditMode;

  const InvoiceScreenContent({
    Key? key,
    required this.toController,
    required this.fromController,
    required this.numberController,
    required this.deliveredByController,
    required this.receivedByController,
    required this.items,
    required this.onUpdateItem,
    required this.onRemoveItem,
    this.isEditMode = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    final bool isTabletMode = screenWidth > 600;
    final bool isCompactMode = screenHeight < 700;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isCompactMode ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InvoiceHeader(
            toController: toController,
            fromController: fromController,
            numberController: numberController,
            isCompactMode: isCompactMode,
          ),
          
          SizedBox(height: isCompactMode ? 16 : 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ТОВАРНАЯ ЧАСТЬ',
                style: TextStyle(
                  fontSize: isCompactMode ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompactMode ? 12 : 16,
                  vertical: isCompactMode ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${items.where((item) => item.productName.isNotEmpty).length}/15 позиций',
                  style: TextStyle(
                    fontSize: isCompactMode ? 12 : 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: isCompactMode ? 8 : 12),
          
          ItemsTable(
            items: items,
            onRemoveItem: onRemoveItem,
            onUpdateItem: onUpdateItem,
            dataService: DataService(),
            isCompactMode: isCompactMode,
          ),
          
          SizedBox(height: isCompactMode ? 12 : 16),
          
          Signatures(
            deliveredByController: deliveredByController,
            receivedByController: receivedByController,
            isCompactMode: isCompactMode,
          ),
        ],
      ),
    );
  }
}