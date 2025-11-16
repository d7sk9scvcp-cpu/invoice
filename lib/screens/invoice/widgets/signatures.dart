// lib/screens/invoice/widgets/signatures.dart
import 'package:flutter/material.dart';

class Signatures extends StatefulWidget {
  final TextEditingController deliveredByController;
  final TextEditingController receivedByController;
  final bool isCompactMode;

  const Signatures({
    Key? key,
    required this.deliveredByController,
    required this.receivedByController,
    this.isCompactMode = false,
  }) : super(key: key);

  @override
  _SignaturesState createState() => _SignaturesState();
}

class _SignaturesState extends State<Signatures> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(widget.isCompactMode ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Сдал: ______ Принял:',
            style: TextStyle(
              fontSize: widget.isCompactMode ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: widget.isCompactMode ? 8 : 12),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Подпись (Сдал)',
                      style: TextStyle(
                        fontSize: widget.isCompactMode ? 12 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: widget.deliveredByController,
                      decoration: InputDecoration(
                        labelText: 'ФИО и должность',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: widget.isCompactMode ? 8 : 12,
                          vertical: widget.isCompactMode ? 6 : 8,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: widget.isCompactMode ? 12 : 14,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: widget.isCompactMode ? 8 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Подпись (Принял)',
                      style: TextStyle(
                        fontSize: widget.isCompactMode ? 12 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: widget.receivedByController,
                      decoration: InputDecoration(
                        labelText: 'ФИО и должность',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: widget.isCompactMode ? 8 : 12,
                          vertical: widget.isCompactMode ? 6 : 8,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: widget.isCompactMode ? 12 : 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isCompactMode ? 8 : 12),
          Text(
            '10 листа',
            style: TextStyle(
              fontSize: widget.isCompactMode ? 12 : 14,
              fontStyle: FontStyle.italic,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}