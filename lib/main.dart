import 'package:flutter/material.dart';
import 'package:invoice/screens/home_screen.dart';
import 'package:invoice/screens/invoice/invoice_screen.dart';
import 'package:invoice/screens/login_screen.dart';
import 'package:invoice/screens/migration_test_screen.dart';
import 'package:invoice/services/data_service.dart';
import 'package:invoice/services/sqlite_data_service.dart';
import 'package:invoice/services/data_migration_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация новой SQLite базы данных
  final sqliteService = SqliteDataService();
  
  // ✅ РАСКОММЕНТИРУЙТЕ ДЛЯ МИГРАЦИИ ДАННЫХ (ОДИН РАЗ!)
  try {
    final migrationService = DataMigrationService();
    final stats = await migrationService.getMigrationStats();
    print('Статистика до миграции: $stats');
    
    if (stats['old']['invoices'] > 0 && stats['new']['invoices'] == 0) {
      print('Начинаем миграцию данных...');
      await migrationService.migrateAllData();
      
      final newStats = await migrationService.getMigrationStats();
      print('Статистика после миграции: $newStats');
    }
  } catch (e) {
    print('Ошибка миграции: $e');
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override 
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Товарные накладные',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/invoice': (context) => InvoiceScreen(),
          '/migration-test': (context) => MigrationTestScreen(), // Временный
      },
    );
  }
}