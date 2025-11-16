import 'package:flutter/material.dart';
import 'package:invoice/models/invoice.dart';

class TotalSum extends StatelessWidget {
  final List<InvoiceItem> items;

  const TotalSum({Key? key, required this.items}) : super(key: key);

  double get _totalSum {
    // Суммируем только строки с названием товара (заполненные)
    return items.where((item) => item.productName.isNotEmpty)
        .fold(0.0, (sum, item) => sum + item.total);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4),
        color: Colors.grey[50],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'ВСЕГО К ОПЛАТЕ:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            '${_totalSum.toStringAsFixed(2)} руб.',
            style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}