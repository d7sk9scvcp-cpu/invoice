import 'package:flutter/material.dart';
import 'package:invoice/services/data_migration_service.dart';

class MigrationTestScreen extends StatefulWidget {
  @override
  _MigrationTestScreenState createState() => _MigrationTestScreenState();
}

class _MigrationTestScreenState extends State<MigrationTestScreen> {
  final _migrationService = DataMigrationService();
  Map<String, dynamic>? _stats;
  bool _isMigrating = false;
  String _migrationResult = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await _migrationService.getMigrationStats();
    setState(() {
      _stats = stats;
    });
  }

  Future<void> _runMigration() async {
    setState(() {
      _isMigrating = true;
      _migrationResult = '';
    });

    try {
      await _migrationService.migrateAllData();
      await _loadStats();
      setState(() {
        _migrationResult = '✅ Миграция завершена успешно!';
      });
    } catch (e) {
      setState(() {
        _migrationResult = '❌ Ошибка миграции: $e';
      });
    } finally {
      setState(() {
        _isMigrating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Тест миграции данных')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Миграция данных из SharedPreferences в SQLite',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            
            if (_stats != null) ...[
              _buildStatCard('Категории', _stats!['old']['categories'], _stats!['new']['categories']),
              _buildStatCard('Товары', _stats!['old']['products'], _stats!['new']['products']),
              _buildStatCard('Накладные', _stats!['old']['invoices'], _stats!['new']['invoices']),
            ],
            
            SizedBox(height: 20),
            
            if (_stats != null && _stats!['old']['invoices'] > 0 && _stats!['new']['invoices'] == 0)
              ElevatedButton(
                onPressed: _isMigrating ? null : _runMigration,
                child: _isMigrating 
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(width: 10),
                          Text('Миграция...'),
                        ],
                      )
                    : Text('Запустить миграцию'),
              ),
            
            if (_migrationResult.isNotEmpty)
              Container(
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _migrationResult.contains('✅') ? Colors.green[50] : Colors.red[50],
                  border: Border.all(color: _migrationResult.contains('✅') ? Colors.green : Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_migrationResult),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int oldCount, int newCount) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Text('Старое: $oldCount'),
                SizedBox(width: 10),
                Icon(Icons.arrow_forward, size: 16),
                SizedBox(width: 10),
                Text('Новое: $newCount'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}