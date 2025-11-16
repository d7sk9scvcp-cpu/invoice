import 'package:flutter/material.dart';
import '../../models/invoice.dart';
import '../../services/data_service.dart';
import 'invoice_screen.dart';

class InvoiceEditScreen extends StatefulWidget {
  final Invoice invoice;
  final DataService dataService = DataService();

  InvoiceEditScreen({
    Key? key,
    required this.invoice,
  }) : super(key: key);

  @override
  _InvoiceEditScreenState createState() => _InvoiceEditScreenState();
}

class _InvoiceEditScreenState extends State<InvoiceEditScreen> {
  late TextEditingController _toController;
  late TextEditingController _fromController;
  late TextEditingController _numberController;
  late TextEditingController _deliveredByController;
  late TextEditingController _receivedByController;
  late List<InvoiceItem> _items;

  @override
  void initState() {
    super.initState();
    _toController = TextEditingController(text: widget.invoice.to);
    _fromController = TextEditingController(text: widget.invoice.from);
    _numberController = TextEditingController(text: widget.invoice.number);
    _deliveredByController = TextEditingController(text: widget.invoice.deliveredBy);
    _receivedByController = TextEditingController(text: widget.invoice.receivedBy);
    _items = List.from(widget.invoice.items);
  }

  void _updateItem(int index, {String? productName, int? quantity, double? price}) {
    if (index >= _items.length) return;
    
    setState(() {
      final oldItem = _items[index];
      final newItem = oldItem.copyWith(
        productName: productName,
        quantity: quantity,
        price: price,
        isEmpty: false,
      );
      newItem.calculateTotal();
      _items[index] = newItem;
    });
  }

  void _removeItem(int index) {
    if (index >= _items.length) return;
    setState(() {
      _items[index] = InvoiceItem.empty();
    });
  }

  void _saveChanges() {
    final filledItems = _items.where((item) => item.productName.isNotEmpty).toList();
    
    final updatedInvoice = widget.invoice.copyWith(
      number: _numberController.text,
      to: _toController.text,
      from: _fromController.text,
      items: filledItems,
      deliveredBy: _deliveredByController.text,
      receivedBy: _receivedByController.text,
    );
    
    widget.dataService.updateInvoice(updatedInvoice);
    
    Navigator.pop(context); // Возвращаемся к экрану деталей
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Накладная №${updatedInvoice.number} обновлена'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Редактирование накладной'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveChanges,
            tooltip: 'Сохранить изменения',
          ),
        ],
      ),
      body: InvoiceScreenContent(
        toController: _toController,
        fromController: _fromController,
        numberController: _numberController,
        deliveredByController: _deliveredByController,
        receivedByController: _receivedByController,
        items: _items,
        onUpdateItem: _updateItem,
        onRemoveItem: _removeItem,
        isEditMode: true,
      ),
    );
  }
}