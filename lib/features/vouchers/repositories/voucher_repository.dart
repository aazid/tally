import 'package:tally/core/database/database_helper.dart';
import 'package:tally/features/vouchers/models/voucher_entry_model.dart';
import 'package:uuid/uuid.dart';

class VoucherRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Future<List<Map<String, dynamic>>> getAllVouchers() async {
    final db = await _dbHelper.database;
    return await db.query('vouchers', orderBy: 'date DESC');
  }

  Future<void> createVoucher({
    required String type,
    required String partyLedgerId,
    required DateTime date,
    required List<VoucherEntry> entries,
    required double totalAmount,
    required double taxAmount,
    required double grandTotal,
    String? narration,
  }) async {
    final db = await _dbHelper.database;
    final voucherId = _uuid.v4();

    await db.transaction((txn) async {
      await txn.insert('vouchers', {
        'id': voucherId,
        'date': date.millisecondsSinceEpoch,
        'type': type,
        'party_ledger_id': partyLedgerId,
        'total_amount': totalAmount,
        'tax_amount': taxAmount,
        'grand_total': grandTotal,
        'narration': narration,
      });

      for (var entry in entries) {
        await txn.insert('voucher_entries', {
          'id': _uuid.v4(),
          'voucher_id': voucherId,
          'ledger_id': entry.ledgerId,
          'amount': entry.amount,
          'tax_id': entry.taxId,
        });
      }
    });
  }
}
