import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:invoice/models/invoice.dart';
import 'package:invoice/screens/invoice/invoice_edit_screen.dart';
import 'package:invoice/screens/invoice/widgets/password_dialog.dart';
import 'package:invoice/services/data_service.dart';
import 'package:invoice/services/pdf_service.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final String invoiceId;
  final DataService dataService;

  const InvoiceDetailScreen({
    Key? key,
    required this.invoiceId,
    required this.dataService,
  }) : super(key: key);

  @override
  _InvoiceDetailScreenState createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  Invoice? _invoice;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
  }

  void _printInvoice(Invoice invoice) async {
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Подготовка к печати...')));

      await PdfService.printInvoice(invoice);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Накладная отправлена на печать'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при печати: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareInvoice(Invoice invoice) async {
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Создание PDF...')));

      await PdfService.shareInvoice(invoice);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF создан и готов к отправке'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при создании PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _loadInvoice() {
    final invoice = widget.dataService.getInvoices().firstWhere(
      (inv) => inv.id == widget.invoiceId,
      orElse: () => Invoice(
        id: '',
        number: 'Не найдена',
        to: '',
        from: '',
        date: DateTime.now(),
        items: [],
        deliveredBy: '',
        receivedBy: '',
      ),
    );

    if (mounted) {
      setState(() {
        _invoice = invoice;
      });
    }
  }

  void _previewPdf(Invoice invoice) async {
    try {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Создание предпросмотра...')));

      await PdfService.previewPdf(invoice, context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Предпросмотр готов'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при создании предпросмотра: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_invoice == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Загрузка...')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final invoice = _invoice!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Накладная №${invoice.number}'),
        actions: [
          // Кнопка предпросмотра
          IconButton(
            icon: Icon(Icons.preview),
            onPressed: () => _previewPdf(invoice),
            tooltip: 'Предпросмотр PDF',
          ),
          // Кнопка печати
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () => _printInvoice(invoice),
            tooltip: 'Печать',
          ),
          // Кнопка экспорта
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () => _shareInvoice(invoice),
            tooltip: 'Экспорт',
          ),
          // Меню с дополнительными опциями
          PopupMenuButton<String>(
            onSelected: (value) {
              _handleAction(context, value, invoice);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Редактировать'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'copy',
                child: Row(
                  children: [
                    Icon(Icons.copy, size: 20),
                    SizedBox(width: 8),
                    Text('Создать копию'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'preview',
                child: Row(
                  children: [
                    Icon(Icons.preview, size: 20),
                    SizedBox(width: 8),
                    Text('Предпросмотр PDF'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'export_pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, size: 20),
                    SizedBox(width: 8),
                    Text('Сохранить PDF'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text('Удалить'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Шапка накладной
            _buildInvoiceHeader(invoice),
            SizedBox(height: 20),

            // Информация о накладной
            _buildInvoiceInfo(invoice),
            SizedBox(height: 20),

            // Таблица товаров
            _buildItemsTable(invoice.items),
            SizedBox(height: 20),

            // Итоговая сумма
            _buildTotalSum(invoice.totalSum),
            SizedBox(height: 20),

            // Подписи
            _buildSignatures(invoice),
          ],
        ),
      ),
    );
  }

  // ПЕРЕНОСИМ ВСЕ ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ В _InvoiceDetailScreenState:

  Widget _buildInvoiceHeader(Invoice invoice) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          'ТОВАРНАЯ НАКЛАДНАЯ №${invoice.number}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceInfo(Invoice invoice) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Информация о накладной',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          _buildInfoRow('Дата:', DateFormat('dd.MM.yyyy').format(invoice.date)),
          _buildInfoRow('Получатель:', invoice.to),
          _buildInfoRow('Поставщик:', invoice.from),
          if (invoice.deliveredBy.isNotEmpty)
            _buildInfoRow('Сдал:', invoice.deliveredBy),
          if (invoice.receivedBy.isNotEmpty)
            _buildInfoRow('Принял:', invoice.receivedBy),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildItemsTable(List<InvoiceItem> items) {
    final filledItems = items.where((item) => !item.isEmpty).toList();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Заголовок таблицы
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    '№',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'Наименование',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Кол-во',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Цена',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Сумма',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Строки товаров
          ...filledItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
                color: index % 2 == 0 ? Colors.white : Colors.grey[50],
              ),
              child: Row(
                children: [
                  Expanded(flex: 1, child: Text((index + 1).toString())),
                  Expanded(flex: 4, child: Text(item.productName)),
                  Expanded(flex: 2, child: Text(item.quantity.toString())),
                  Expanded(
                    flex: 2,
                    child: Text('${item.price.toStringAsFixed(2)} руб.'),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('${item.total.toStringAsFixed(2)} руб.'),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTotalSum(double totalSum) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'ВСЕГО К ОПЛАТЕ:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            '${totalSum.toStringAsFixed(2)} руб.',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatures(Invoice invoice) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Подписи',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Сдал: _________________________'),
                  SizedBox(height: 4),
                  Text(
                    invoice.deliveredBy.isNotEmpty
                        ? invoice.deliveredBy
                        : '_________________________',
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Принял: _________________________'),
                  SizedBox(height: 4),
                  Text(
                    invoice.receivedBy.isNotEmpty
                        ? invoice.receivedBy
                        : '_________________________',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, String action, Invoice invoice) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InvoiceEditScreen(invoice: invoice),
          ),
        );
        break;
      case 'copy':
        _copyInvoice(context, invoice);
        break;
      case 'preview':
        _previewPdf(invoice);
        break;
      case 'export_pdf':
        _shareInvoice(invoice);
        break;
      case 'delete':
        _showDeleteDialog(context, invoice);
        break;
    }
  }

  void _copyInvoice(BuildContext context, Invoice originalInvoice) {
    final newInvoice = originalInvoice.copyWith(
      id: widget.dataService.generateId(),
      number: 'Копия ${originalInvoice.number}',
      date: DateTime.now(),
    );

    widget.dataService.addInvoice(newInvoice);

    Navigator.pop(context); // Закрываем экран деталей
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InvoiceDetailScreen(
          invoiceId: newInvoice.id,
          dataService: widget.dataService,
        ),
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Копия накладной создана'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showDeleteDialog(BuildContext context, Invoice invoice) {
    showDialog(
      context: context,
      builder: (context) => PasswordDialog(
        title: 'Удаление накладной',
        message:
            'Накладная №${invoice.number} будет безвозвратно удалена. Для подтверждения введите пароль.',
        onPasswordVerify: (password) async {
          return await widget.dataService.verifyPassword(password);
        },
        onCancel: () {
          Navigator.pop(context);
        },
      ),
    ).then((isVerified) {
      if (isVerified == true && mounted) {
        // Пароль верный - удаляем накладную
        widget.dataService.deleteInvoice(invoice.id);

        // Закрываем экран деталей
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Накладная №${invoice.number} удалена'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    });
  }
}
