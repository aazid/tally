import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tally/features/ledgers/models/ledger_model.dart';
import 'package:tally/features/ledgers/repositories/ledger_repository.dart';
import 'package:tally/features/taxes/models/tax_model.dart';
import 'package:tally/features/taxes/repositories/tax_repository.dart';
import 'package:tally/features/vouchers/models/voucher_entry_model.dart';
import 'package:tally/features/vouchers/repositories/voucher_repository.dart';

class CreateVoucherScreen extends StatefulWidget {
  const CreateVoucherScreen({super.key});

  @override
  State<CreateVoucherScreen> createState() => _CreateVoucherScreenState();
}

class _CreateVoucherScreenState extends State<CreateVoucherScreen> {
  final _formKey = GlobalKey<FormState>();

  // Repositories
  final LedgerRepository _ledgerRepo = LedgerRepository();
  final TaxRepository _taxRepo = TaxRepository();
  final VoucherRepository _voucherRepo = VoucherRepository();

  // Data
  List<Ledger> _ledgers = [];
  List<Tax> _taxes = [];
  bool _isLoading = true;

  // Form State
  String _voucherType = 'Sales';
  String? _partyLedgerId;
  DateTime _date = DateTime.now();
  final TextEditingController _narrationController = TextEditingController();

  // Entries
  // Using a local model for the UI that holds controllers
  List<EntryItem> _uiEntries = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    // Add one empty row by default
    _addEntryRow();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final ledgers = await _ledgerRepo.getAllLedgers();
    final taxes = await _taxRepo.getAllTaxes();
    setState(() {
      _ledgers = ledgers;
      _taxes = taxes;
      _isLoading = false;
    });
  }

  void _addEntryRow() {
    setState(() {
      _uiEntries.add(EntryItem());
    });
  }

  void _removeEntryRow(int index) {
    if (_uiEntries.length > 1) {
      setState(() {
        _uiEntries.removeAt(index);
      });
    }
  }

  double get _calculateTotalAmount {
    double total = 0;
    for (var entry in _uiEntries) {
      final amount = double.tryParse(entry.amountController.text) ?? 0;
      total += amount;
    }
    return total;
  }

  double get _calculateTaxAmount {
    double totalTax = 0;
    for (var entry in _uiEntries) {
      final amount = double.tryParse(entry.amountController.text) ?? 0;
      if (entry.taxId != null) {
        final tax = _taxes.firstWhere(
          (t) => t.id == entry.taxId,
          orElse: () => Tax(id: '', name: '', rate: 0),
        );
        totalTax += (amount * tax.rate / 100);
      }
    }
    return totalTax;
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      if (_partyLedgerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a party ledger")),
        );
        return;
      }

      final entries = _uiEntries
          .map(
            (e) => VoucherEntry(
              ledgerId: e.ledgerId!,
              amount: double.parse(e.amountController.text),
              taxId: e.taxId,
            ),
          )
          .toList();

      final total = _calculateTotalAmount;
      final tax = _calculateTaxAmount;
      final grandTotal = total + tax;

      await _voucherRepo.createVoucher(
        type: _voucherType,
        partyLedgerId: _partyLedgerId!,
        date: _date,
        entries: entries,
        totalAmount: total,
        taxAmount: tax,
        grandTotal: grandTotal,
        narration: _narrationController.text,
      );

      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('Create Voucher')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              _buildHeaderSection(),
              const SizedBox(height: 32),

              // Entries Section
              Text(
                'Particulars',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ..._uiEntries
                  .asMap()
                  .entries
                  .map((entry) => _buildEntryRow(entry.key, entry.value))
                  .toList(),

              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _addEntryRow,
                icon: const Icon(Icons.add),
                label: const Text('Add Line Item'),
              ),

              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),

              // Totals Section
              _buildTotalsSection(),

              const SizedBox(height: 32),
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('SAVE VOUCHER'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          childAspectRatio: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            DropdownButtonFormField<String>(
              value: _voucherType,
              decoration: const InputDecoration(labelText: 'Voucher Type'),
              items: [
                'Sales',
                'Purchase',
                'Receipt',
                'Payment',
              ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (val) => setState(() => _voucherType = val!),
            ),
            DropdownButtonFormField<String>(
              value: _partyLedgerId,
              decoration: const InputDecoration(labelText: 'Party A/c Name'),
              items: _ledgers
                  .map(
                    (l) => DropdownMenuItem(value: l.id, child: Text(l.name)),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _partyLedgerId = val),
              validator: (val) => val == null ? 'Required' : null,
            ),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) setState(() => _date = date);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Date'),
                child: Text(DateFormat('yyyy-MM-dd').format(_date)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryRow(int index, EntryItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: item.ledgerId,
                decoration: const InputDecoration(
                  labelText: 'Particulars (Ledger)',
                ),
                items: _ledgers
                    .map(
                      (l) => DropdownMenuItem(value: l.id, child: Text(l.name)),
                    )
                    .toList(),
                onChanged: (val) => setState(() => item.ledgerId = val),
                validator: (val) => val == null ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: item.amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}), // Rebuild for totals
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                value: item.taxId,
                decoration: const InputDecoration(labelText: 'Tax'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._taxes
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text('${t.name} (${t.rate}%)'),
                        ),
                      )
                      .toList(),
                ],
                onChanged: (val) => setState(() => item.taxId = val),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () => _removeEntryRow(index),
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsSection() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            _buildTotalRow(
              'Subtotal',
              _calculateTotalAmount.toStringAsFixed(2),
            ),
            const SizedBox(height: 8),
            _buildTotalRow('Tax', _calculateTaxAmount.toStringAsFixed(2)),
            const Divider(),
            _buildTotalRow(
              'Grand Total',
              (_calculateTotalAmount + _calculateTaxAmount).toStringAsFixed(2),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 18 : 14,
          ),
        ),
      ],
    );
  }
}

class EntryItem {
  String? ledgerId;
  TextEditingController amountController = TextEditingController();
  String? taxId;
}
