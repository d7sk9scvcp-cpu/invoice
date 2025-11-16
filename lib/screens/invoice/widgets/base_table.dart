import 'package:flutter/material.dart';
import 'package:invoice/models/invoice.dart';
import 'package:invoice/services/data_service.dart';
import 'table_row.dart';

class BaseInvoiceTable extends StatelessWidget {
  final List<InvoiceItem> items;
  final Function(int index) onRemoveItem;
  final Function(int index, {String? productName, int? quantity, double? price}) onUpdateItem;
  final bool isCompactMode;
  final DataService dataService;

  const BaseInvoiceTable({
    Key? key,
    required this.items,
    required this.onRemoveItem,
    required this.onUpdateItem,
    required this.dataService,
    this.isCompactMode = false,
  }) : super(key: key);

  Widget _buildTableHeaderCell(String text, int flex, TextAlign align) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompactMode ? 2 : 4,
          vertical: isCompactMode ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          border: Border(right: BorderSide(color: Colors.grey)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: isCompactMode ? 10 : 12,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
          textAlign: align,
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      height: isCompactMode ? 32 : 40,
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        children: [
          _buildTableHeaderCell('№', 1, TextAlign.center),
          _buildTableHeaderCell('Наименование', 4, TextAlign.center),
          _buildTableHeaderCell('Кол-во', 2, TextAlign.center),
          _buildTableHeaderCell('Цена', 2, TextAlign.center),
          _buildTableHeaderCell('Сумма', 2, TextAlign.center),
          _buildTableHeaderCell('', 1, TextAlign.center),
        ],
      ),
    );
  }

  // Вычисление общей суммы
  double get _totalSum {
    return items.where((item) => item.productName.isNotEmpty)
        .fold(0.0, (sum, item) => sum + item.total);
  }

  @override
  Widget build(BuildContext context) {
    final displayedItems = List<InvoiceItem>.from(items);
    while (displayedItems.length < 15) {
      displayedItems.add(InvoiceItem.empty());
    }

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
          child: Column(
            children: [
              _buildTableHeader(),
              ...displayedItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return InvoiceTableRow(
                  key: Key('row_$index'),
                  index: index,
                  item: item,
                  isCompactMode: isCompactMode,
                  dataService: dataService,
                  onRemoveItem: onRemoveItem,
                  onUpdateItem: onUpdateItem,
                );
              }).toList(),
            ],
          ),
        ),
        
        // Информационная панель с общей суммой
        Container(
          padding: EdgeInsets.symmetric(
            vertical: isCompactMode ? 8 : 12,
            horizontal: isCompactMode ? 12 : 16,
          ),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(4),
            ),
            border: Border.all(color: Colors.grey),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ВСЕГО К ОПЛАТЕ:',
                style: TextStyle(
                  fontSize: isCompactMode ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              Text(
                '${_totalSum.toStringAsFixed(2)} руб.',
                style: TextStyle(
                  fontSize: isCompactMode ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}