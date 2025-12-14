import 'package:sqflite/sqflite.dart';
import 'package:tally/core/database/database_helper.dart';
import 'package:tally/features/ledgers/models/ledger_model.dart';
import 'package:uuid/uuid.dart';

class LedgerRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<Ledger> createLedger(
    String name,
    String type,
    double openingBalance,
  ) async {
    final db = await _dbHelper.database;
    final ledger = Ledger(
      id: _uuid.v4(),
      name: name,
      type: type,
      openingBalance: openingBalance,
    );

    await db.insert(
      'ledgers',
      ledger.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return ledger;
  }

  Future<List<Ledger>> getAllLedgers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('ledgers');
    return List.generate(maps.length, (i) => Ledger.fromMap(maps[i]));
  }

  Future<void> deleteLedger(String id) async {
    final db = await _dbHelper.database;
    await db.delete('ledgers', where: 'id = ?', whereArgs: [id]);
  }

  // Basic search
  Future<List<Ledger>> searchLedgers(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ledgers',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
    );
    return List.generate(maps.length, (i) => Ledger.fromMap(maps[i]));
  }
}
