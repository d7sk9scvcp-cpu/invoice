import 'package:flutter/material.dart';

class InvoiceHeader extends StatefulWidget {
  final TextEditingController toController;
  final TextEditingController fromController;
  final TextEditingController numberController;
  final bool isCompactMode;
  final bool showErrors; // ✅ ДОБАВЛЯЕМ ФЛАГ ОШИБОК

  const InvoiceHeader({
    Key? key,
    required this.toController,
    required this.fromController,
    required this.numberController,
    this.isCompactMode = false,
    this.showErrors = false, // ✅ ПО УМОЛЧАНИЮ БЕЗ ОШИБОК
  }) : super(key: key);

  @override
  _InvoiceHeaderState createState() => _InvoiceHeaderState();
}

class _InvoiceHeaderState extends State<InvoiceHeader> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(widget.isCompactMode ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.showErrors ? Colors.red : Colors.grey[300]!, // ✅ ПОДСВЕТКА ОШИБОК
          width: widget.showErrors ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'ТОВАРНАЯ НАКЛАДНАЯ',
            style: TextStyle(
              fontSize: widget.isCompactMode ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: widget.showErrors ? Colors.red : Colors.blue[800], // ✅ ЦВЕТ ТЕКСТА ПРИ ОШИБКЕ
            ),
          ),
          SizedBox(height: widget.isCompactMode ? 8 : 12),
          
          if (widget.isCompactMode) ...[
            TextField(
              controller: widget.toController,
              decoration: InputDecoration(
                labelText: 'Кому (Получатель) *',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                errorText: widget.showErrors && widget.toController.text.isEmpty 
                    ? 'Обязательное поле' 
                    : null, // ✅ ТЕКСТ ОШИБКИ
              ),
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            TextField(
              controller: widget.fromController,
              decoration: InputDecoration(
                labelText: 'От кого (Поставщик) *',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                errorText: widget.showErrors && widget.fromController.text.isEmpty 
                    ? 'Обязательное поле' 
                    : null,
              ),
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            TextField(
              controller: widget.numberController,
              decoration: InputDecoration(
                labelText: 'Номер накладной',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              style: TextStyle(fontSize: 14),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.toController,
                    decoration: InputDecoration(
                      labelText: 'Кому *',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      errorText: widget.showErrors && widget.toController.text.isEmpty 
                          ? 'Обязательное поле' 
                          : null,
                    ),
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: widget.fromController,
                    decoration: InputDecoration(
                      labelText: 'От кого *',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      errorText: widget.showErrors && widget.fromController.text.isEmpty 
                          ? 'Обязательное поле' 
                          : null,
                    ),
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            TextField(
              controller: widget.numberController,
              decoration: InputDecoration(
                labelText: 'Номер накладной',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              style: TextStyle(fontSize: 14),
            ),
          ],
          
          // ✅ СООБЩЕНИЕ ОБ ОШИБКАХ
          if (widget.showErrors && (widget.toController.text.isEmpty || widget.fromController.text.isEmpty))
            Container(
              margin: EdgeInsets.only(top: 8),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Заполните обязательные поля (отмечены *)',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}