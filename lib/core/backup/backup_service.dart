import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';

class BackupService {
  BackupService._privateConstructor();

  static final BackupService instance = BackupService._privateConstructor();

  static const int currentBackupVersion = 1;

  static const List<String> exportTables = [
    'categories',
    'app_transactions',
    'saving_goals',
    'debts',
    'debt_payments',
  ];

  Future<File> exportBackup() async {
    final db = await AppDatabase.instance.database;
    final backupData = <String, dynamic>{
      'backup_version': currentBackupVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'app_name': 'Money Manager Mobile',
      'tables': <String, dynamic>{},
    };

    final tablesData = backupData['tables'] as Map<String, dynamic>;

    for (final tableName in exportTables) {
      final rows = await db.query(tableName);
      tablesData[tableName] = rows;
    }

    final directory = await getApplicationDocumentsDirectory();
    final fileName = buildBackupFileName();
    final filePath = path.join(directory.path, fileName);

    final file = File(filePath);

    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(backupData), flush: true);

    return file;
  }

  Future<String?> pickBackupFilePath() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) {
      return null;
    }

    return result.files.single.path;
  }

  Future<void> importBackupFromFile(String filePath) async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw ArgumentError('Backup file does not exist');
    }

    final content = await file.readAsString();
    final decoded = jsonDecode(content);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup format');
    }

    final tables = decoded['tables'];

    if (tables is! Map<String, dynamic>) {
      throw const FormatException('Missing tables in backup');
    }

    validateBackupTables(tables);

    final db = await AppDatabase.instance.database;

    await db.transaction((transaction) async {
      await clearExistingData(transaction);
      await importTable(
        transaction: transaction,
        tableName: 'categories',
        rows: tables['categories'],
      );
      await importTable(
        transaction: transaction,
        tableName: 'app_transactions',
        rows: tables['app_transactions'],
      );
      await importTable(
        transaction: transaction,
        tableName: 'saving_goals',
        rows: tables['saving_goals'],
      );
      await importTable(
        transaction: transaction,
        tableName: 'debts',
        rows: tables['debts'],
      );
      await importTable(
        transaction: transaction,
        tableName: 'debt_payments',
        rows: tables['debt_payments'],
      );
    });
  }

  void validateBackupTables(Map<String, dynamic> tables) {
    for (final tableName in exportTables) {
      if (!tables.containsKey(tableName)) {
        throw FormatException('Missing table: $tableName');
      }

      if (tables[tableName] is! List) {
        throw FormatException('Invalid table data: $tableName');
      }
    }
  }

  Future<void> clearExistingData(Transaction transaction) async {
    await transaction.delete('debt_payments');
    await transaction.delete('debts');
    await transaction.delete('app_transactions');
    await transaction.delete('saving_goals');
    await transaction.delete('categories');

    await transaction.rawDelete('''
      DELETE FROM sqlite_sequence
      WHERE name IN (
        'debt_payments',
        'debts',
        'app_transactions',
        'saving_goals',
        'categories'
      )
    ''');
  }

  Future<void> importTable({
    required Transaction transaction,
    required String tableName,
    required dynamic rows,
  }) async {
    if (rows is! List) {
      throw FormatException('Invalid rows for table: $tableName');
    }

    for (final row in rows) {
      if (row is! Map) {
        throw FormatException('Invalid row in table: $tableName');
      }

      await transaction.insert(
        tableName,
        Map<String, dynamic>.from(row),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  String buildBackupFileName() {
    final now = DateTime.now();

    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');

    return 'money_manager_backup_$year$month${day}_$hour$minute$second.json';
  }
}
