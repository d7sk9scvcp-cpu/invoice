import 'package:flutter/material.dart';
import 'package:invoice/models/invoice.dart';
import 'package:invoice/models/product.dart';
import 'package:invoice/services/data_service.dart';
import 'product_autocomplete.dart';

class InvoiceTableRow extends StatefulWidget {
  final int index;
  final InvoiceItem item;
  final bool isCompactMode;
  final DataService dataService;
  final Function(int index) onRemoveItem;
  final Function(int index, {String? productName, int? quantity, double? price}) onUpdateItem;

  const InvoiceTableRow({
    Key? key,
    required this.index,
    required this.item,
    required this.isCompactMode,
    required this.dataService,
    required this.onRemoveItem,
    required this.onUpdateItem,
  }) : super(key: key);

  @override
  _InvoiceTableRowState createState() => _InvoiceTableRowState();
}

class _InvoiceTableRowState extends State<InvoiceTableRow> {
  late TextEditingController _nameController;
  late TextEditingController _quantityController;
  late TextEditingController _priceController;
  late FocusNode _nameFocusNode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.productName);
    _quantityController = TextEditingController(
        text: widget.item.quantity == 0 ? '' : widget.item.quantity.toString());
    _priceController = TextEditingController(
        text: widget.item.price == 0.0 ? '' : widget.item.price.toStringAsFixed(2));
    _nameFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(InvoiceTableRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // ✅ СИНХРОНИЗИРУЕМ КОНТРОЛЛЕРЫ С НОВЫМИ ДАННЫМИ
    if (oldWidget.item.productName != widget.item.productName) {
      _nameController.text = widget.item.productName;
    }
    if (oldWidget.item.quantity != widget.item.quantity) {
      _quantityController.text = widget.item.quantity == 0 ? '' : widget.item.quantity.toString();
    }
    if (oldWidget.item.price != widget.item.price) {
      _priceController.text = widget.item.price == 0.0 ? '' : widget.item.price.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onProductSelected(Product product) {
    widget.onUpdateItem(
      widget.index,
      productName: product.name,
      price: product.price,
      quantity: widget.item.quantity == 0 ? 1 : widget.item.quantity,
    );
  }

  Widget _buildReadOnlyTableCell(String text, int flex, TextAlign align) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.isCompactMode ? 2 : 4,
          vertical: widget.isCompactMode ? 8 : 12,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: widget.isCompactMode ? 10 : 12,
            color: Colors.grey[700],
          ),
          textAlign: align,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rowHeight = widget.isCompactMode ? 36.0 : 44.0;
    
    return Container(
      height: rowHeight,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey)),
        color: widget.index % 2 == 0 ? Colors.white : Colors.grey[50],
      ),
      child: Row(
        children: [
          // № п/п
          _buildReadOnlyTableCell((widget.index + 1).toString(), 1, TextAlign.center),
          
          // Наименование с автодополнением
          Expanded(
            flex: 4,
            child: ProductAutocompleteField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              isCompactMode: widget.isCompactMode,
              dataService: widget.dataService,
              onProductSelected: _onProductSelected,
              onTextChanged: (value) {
                widget.onUpdateItem(widget.index, productName: value);
              },
            ),
          ),
          
          // Количество
          Expanded(
            flex: 2,
            child: TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: widget.isCompactMode ? 2 : 4,
                  vertical: widget.isCompactMode ? 4 : 8,
                ),
                hintText: '0',
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontSize: widget.isCompactMode ? 10 : 12,
                ),
              ),
              style: TextStyle(fontSize: widget.isCompactMode ? 10 : 12),
              textAlign: TextAlign.center,
              onChanged: (value) {
                final quantity = int.tryParse(value) ?? 0;
                widget.onUpdateItem(widget.index, quantity: quantity);
              },
            ),
          ),
          
          // Цена
          Expanded(
            flex: 2,
            child: TextField(
              controller: _priceController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: widget.isCompactMode ? 2 : 4,
                  vertical: widget.isCompactMode ? 4 : 8,
                ),
                hintText: '0.00',
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontSize: widget.isCompactMode ? 10 : 12,
                ),
              ),
              style: TextStyle(fontSize: widget.isCompactMode ? 10 : 12),
              textAlign: TextAlign.center,
              onChanged: (value) {
                final price = double.tryParse(value) ?? 0.0;
                widget.onUpdateItem(widget.index, price: price);
              },
            ),
          ),
          
          // Сумма
          _buildReadOnlyTableCell(
            widget.item.total == 0.0 ? '' : widget.item.total.toStringAsFixed(2), 
            2, 
            TextAlign.center
          ),
          
          // Кнопка очистки
          Expanded(
            flex: 1,
            child: widget.item.productName.isNotEmpty || widget.item.quantity > 0 || widget.item.price > 0
                ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: Colors.red,
                      size: widget.isCompactMode ? 14 : 18,
                    ),
                    onPressed: () => _showClearRowConfirmation(),
                    padding: EdgeInsets.zero,
                    tooltip: 'Очистить строку',
                  )
                : Container(),
          ),
        ],
      ),
    );
  }

  void _showClearRowConfirmation() {
    if (widget.item.productName.isEmpty && widget.item.quantity == 0 && widget.item.price == 0) {
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Очистить строку?'),
        content: Text('Вы уверены, что хотите очистить строку с товаром "${widget.item.productName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              _nameController.clear();
              _quantityController.clear();
              _priceController.clear();
              widget.onRemoveItem(widget.index);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Очистить'),
          ),
        ],
      ),
    );
  }
}