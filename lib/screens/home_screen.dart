// lib/screens/home_screen.dart - ДОБАВИМ ОТОБРАЖЕНИЕ ИСТОРИИ
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:invoice/models/invoice.dart';
import 'package:invoice/screens/invoice/invoice_detail_screen.dart';
import 'package:invoice/services/pdf_service.dart';
import '../services/data_service.dart';
import 'categories_screen.dart';
import 'products_screen.dart';
import 'invoice/invoice_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DataService _dataService = DataService();
  DateTime _selectedDate = DateTime.now();
  List<Invoice> _invoices = [];

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  void _loadInvoices() {
    setState(() {
      _invoices = _dataService.getInvoicesByDate(_selectedDate);
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _loadInvoices();
      });
    }
  }

  Widget _buildInvoiceCard(Invoice invoice, int index) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.receipt, color: Colors.blue[700]),
        ),
        title: Text(
          'Накладная №${invoice.number}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${invoice.to} ← ${invoice.from}'),
            Text(
              '${invoice.items.length} позиций • ${invoice.totalSum.toStringAsFixed(2)} руб.',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            Text(
              DateFormat('HH:mm').format(invoice.date),
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'view') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InvoiceDetailScreen(
                    invoiceId: invoice.id,
                    dataService: _dataService,
                  ),
                ),
              ).then((_) => _loadInvoices());
            } else if (value == 'print') {
              await PdfService.printInvoice(invoice);
            } else if (value == 'export') {
              await PdfService.shareInvoice(invoice);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 18),
                  SizedBox(width: 8),
                  Text('Просмотр'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'print',
              child: Row(
                children: [
                  Icon(Icons.print, size: 18),
                  SizedBox(width: 8),
                  Text('Печать'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.share, size: 18),
                  SizedBox(width: 8),
                  Text('Экспорт PDF'),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InvoiceDetailScreen(
                invoiceId: invoice.id,
                dataService: _dataService,
              ),
            ),
          ).then((_) => _loadInvoices());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Товарные накладные'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: _selectDate,
            tooltip: 'Выбрать дату',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'categories') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CategoriesScreen()),
                );
              } else if (value == 'products') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductsScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'categories',
                child: Row(
                  children: [
                    Icon(Icons.category, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Управление категориями'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'products',
                child: Row(
                  children: [
                    Icon(Icons.shopping_basket, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Управление товарами'),
                  ],
                ),
              ),
            ],
            icon: Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          // Кнопка новая накладная
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => InvoiceScreen()),
                  ).then(
                    (_) => _loadInvoices(),
                  ); // Обновляем список после возврата
                },
                icon: Icon(Icons.add),
                label: Text('НОВАЯ НАКЛАДНАЯ', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),

          // Дата фильтр
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Накладные за:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  DateFormat('dd.MM.yyyy').format(_selectedDate),
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),

          SizedBox(height: 8),

          // Статистика
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Найдено: ${_invoices.length}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Text(
                  'Сумма: ${_invoices.fold(0.0, (sum, invoice) => sum + invoice.totalSum).toStringAsFixed(2)} руб.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Список накладных
          Expanded(
            child: _invoices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Нет накладных за выбранную дату',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Создайте первую накладную',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _invoices.length,
                    itemBuilder: (context, index) {
                      return _buildInvoiceCard(_invoices[index], index);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
