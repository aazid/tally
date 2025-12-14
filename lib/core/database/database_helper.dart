import 'package:flutter/foundation.dart';
import 'package:path/path.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tally_core.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize FFI for desktop and Web
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // For web, path_provider might return an empty string or something different,
    // but sqflite_common_ffi_web often ignores the directory part and uses local storage key.
    String path;
    if (kIsWeb) {
      path = filePath;
    } else {
      final dbPath = await getApplicationDocumentsDirectory();
      path = join(dbPath.path, filePath);
    }

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Ledgers Table
    await db.execute('''
CREATE TABLE ledgers ( 
  id $idType, 
  name $textType,
  type $textType,
  opening_balance $realType
  )
''');

    // Taxes Table
    await db.execute('''
CREATE TABLE taxes ( 
  id $idType, 
  name $textType,
  rate $realType
  )
''');

    // Vouchers Table
    await db.execute('''
CREATE TABLE vouchers ( 
  id $idType, 
  date $integerType,
  type $textType,
  party_ledger_id $textType,
  total_amount $realType,
  tax_amount $realType,
  grand_total $realType,
  narration TEXT
  )
''');

    // Voucher Entries (Line Items)
    await db.execute('''
CREATE TABLE voucher_entries ( 
  id $idType, 
  voucher_id $textType,
  ledger_id $textType,
  amount $realType,
  tax_id TEXT,
  FOREIGN KEY (voucher_id) REFERENCES vouchers (id) ON DELETE CASCADE
  )
''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
