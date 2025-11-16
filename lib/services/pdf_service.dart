import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/invoice.dart';

class PdfService {
  static Future<pw.Document> generateInvoicePdf(Invoice invoice) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return _buildInvoiceContent(invoice);
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildInvoiceContent(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Шапка документа
        _buildHeader(invoice),
        pw.SizedBox(height: 15),

        // Информация о накладной
        _buildInvoiceInfo(invoice),
        pw.SizedBox(height: 15),

        // Таблица товаров
        _buildItemsTable(invoice.items),
        pw.SizedBox(height: 10),

        // Статистика
        _buildStatistics(invoice.items, invoice.totalSum),
        pw.SizedBox(height: 15),

        // Итоговая сумма
        _buildTotalSum(invoice.totalSum),
        pw.SizedBox(height: 20),

        // Подписи
        _buildSignatures(invoice),
      ],
    );
  }

  static pw.Widget _buildStatistics(List<InvoiceItem> items, double totalSum) {
    final filledItems = items.where((item) => !item.isEmpty).toList();

    return pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey, width: 1),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Всего позиций: ${filledItems.length}',
            style: pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Общее количество: ${filledItems.fold(0, (sum, item) => sum + item.quantity)}',
            style: pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Итого: ${totalSum.toStringAsFixed(2)} руб.',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Добавляем метод предпросмотра
  static Future<void> previewPdf(Invoice invoice, BuildContext context) async {
    try {
      final pdf = await generateInvoicePdf(invoice);
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename:
            'Накладная_${invoice.number}_${_formatDate(invoice.date)}.pdf',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка при создании предпросмотра: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  static pw.Widget _buildHeader(Invoice invoice) {
    return pw.Container(
      padding: pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        border: pw.Border.all(color: PdfColors.blue, width: 2),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'ТОВАРНАЯ НАКЛАДНАЯ',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                '№ ${invoice.number}',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Дата составления:', style: pw.TextStyle(fontSize: 10)),
              pw.Text(
                _formatDate(invoice.date),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceInfo(Invoice invoice) {
    return pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey, width: 1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Поставщик: ${invoice.from}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'Получатель: ${invoice.to}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(List<InvoiceItem> items) {
    final filledItems = items.where((item) => !item.isEmpty).toList();

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey, width: 1),
      columnWidths: {
        0: pw.FlexColumnWidth(0.4), // №
        1: pw.FlexColumnWidth(2.5), // Наименование
        2: pw.FlexColumnWidth(0.6), // Кол-во
        3: pw.FlexColumnWidth(0.8), // Ед. изм.
        4: pw.FlexColumnWidth(1.0), // Цена
        5: pw.FlexColumnWidth(1.2), // Сумма
      },
      children: [
        // Заголовок таблицы
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableHeaderCell('№\nп/п'),
            _buildTableHeaderCell('Наименование товара'),
            _buildTableHeaderCell('Кол-во'),
            _buildTableHeaderCell('Ед.'),
            _buildTableHeaderCell('Цена'),
            _buildTableHeaderCell('Сумма'),
          ],
        ),
        // Данные товаров
        ...filledItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: index % 2 == 0 ? PdfColors.white : PdfColors.grey100,
            ),
            children: [
              _buildTableCell((index + 1).toString(), isCentered: true),
              _buildTableCell(item.productName),
              _buildTableCell(item.quantity.toString(), isCentered: true),
              _buildTableCell(
                'шт',
                isCentered: true,
              ), // Можно добавить единицы измерения в модель
              _buildTableCell(
                '${item.price.toStringAsFixed(2)} руб.',
                isCentered: true,
              ),
              _buildTableCell(
                '${item.total.toStringAsFixed(2)} руб.',
                isCentered: true,
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  static pw.Widget _buildTableHeaderCell(String text) {
    return pw.Container(
      padding: pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 9,
          color: PdfColors.blue800,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isCentered = false}) {
    return pw.Container(
      padding: pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8),
        textAlign: isCentered ? pw.TextAlign.center : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildTotalSum(double totalSum) {
    return pw.Container(
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey, width: 1),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'ВСЕГО К ОПЛАТЕ:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            '${totalSum.toStringAsFixed(2)} руб.',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSignatures(Invoice invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Сдал: _________________________'),
            pw.Text(
              invoice.deliveredBy.isNotEmpty
                  ? invoice.deliveredBy
                  : '_________________________',
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Принял: _________________________'),
            pw.Text(
              invoice.receivedBy.isNotEmpty
                  ? invoice.receivedBy
                  : '_________________________',
            ),
          ],
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  // Метод для печати
  static Future<void> printInvoice(Invoice invoice) async {
    final pdf = await generateInvoicePdf(invoice);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // Метод для сохранения в файл и шаринга
  static Future<void> shareInvoice(Invoice invoice) async {
    final pdf = await generateInvoicePdf(invoice);
    final bytes = await pdf.save();

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}/Накладная_${invoice.number}_${_formatDate(invoice.date)}.pdf',
    );

    await file.writeAsBytes(bytes);

    // Делимся файлом
    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Товарная накладная №${invoice.number}');
  }
}
