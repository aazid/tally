import 'package:sqflite/sqflite.dart';
import 'package:tally/core/database/database_helper.dart';
import 'package:tally/features/taxes/models/tax_model.dart';
import 'package:uuid/uuid.dart';

class TaxRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<Tax> createTax(String name, double rate) async {
    final db = await _dbHelper.database;
    final tax = Tax(id: _uuid.v4(), name: name, rate: rate);

    await db.insert(
      'taxes',
      tax.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return tax;
  }

  Future<List<Tax>> getAllTaxes() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('taxes');
    return List.generate(maps.length, (i) => Tax.fromMap(maps[i]));
  }

  Future<void> deleteTax(String id) async {
    final db = await _dbHelper.database;
    await db.delete('taxes', where: 'id = ?', whereArgs: [id]);
  }
}
