import 'package:flutter/material.dart';
import 'package:tally/features/ledgers/repositories/ledger_repository.dart';
import 'package:tally/features/taxes/repositories/tax_repository.dart';
import 'package:tally/features/vouchers/repositories/voucher_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LedgerRepository _ledgerRepo = LedgerRepository();
  final TaxRepository _taxRepo = TaxRepository();
  final VoucherRepository _voucherRepo = VoucherRepository();

  int _totalLedgers = 0;
  int _totalTaxes = 0;
  List<Map<String, dynamic>> _recentVouchers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final ledgers = await _ledgerRepo.getAllLedgers();
    final taxes = await _taxRepo.getAllTaxes();
    final vouchers = await _voucherRepo
        .getAllVouchers(); // This returns all, inefficient for real app but fine for MVP

    setState(() {
      _totalLedgers = ledgers.length;
      _totalTaxes = taxes.length;
      _recentVouchers = vouchers.take(5).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildStatCard(
                title: 'Total Ledgers',
                value: _totalLedgers.toString(),
                icon: Icons.account_balance_wallet,
                color: Colors.blue,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                title: 'Available Taxes',
                value: _totalTaxes.toString(),
                icon: Icons.percent,
                color: Colors.purple,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                title: 'Total Transactions',
                value: _recentVouchers.length.toString(), // Simplified
                icon: Icons.receipt_long,
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Recent Transactions',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: ListView.separated(
                itemCount: _recentVouchers.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final voucher = _recentVouchers[index];
                  return ListTile(
                    leading: const Icon(Icons.receipt),
                    title: Text(voucher['type']),
                    subtitle: Text(
                      DateTime.fromMillisecondsSinceEpoch(
                        voucher['date'],
                      ).toString(),
                    ),
                    trailing: Text(
                      voucher['grand_total'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
