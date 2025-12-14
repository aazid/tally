import 'package:flutter/material.dart';
import 'package:tally/features/ledgers/models/ledger_model.dart';
import 'package:tally/features/ledgers/repositories/ledger_repository.dart';
import 'package:tally/features/ledgers/screens/create_ledger_dialog.dart';

class LedgerListScreen extends StatefulWidget {
  const LedgerListScreen({super.key});

  @override
  State<LedgerListScreen> createState() => _LedgerListScreenState();
}

class _LedgerListScreenState extends State<LedgerListScreen> {
  final LedgerRepository _repository = LedgerRepository();
  List<Ledger> _ledgers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLedgers();
  }

  Future<void> _loadLedgers() async {
    setState(() => _isLoading = true);
    final ledgers = await _repository.getAllLedgers();
    setState(() {
      _ledgers = ledgers;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ledgers',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final result = await showDialog(
                    context: context,
                    builder: (context) => const CreateLedgerDialog(),
                  );
                  if (result == true) {
                    _loadLedgers();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Create Ledger'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _ledgers.isEmpty
                  ? const Center(child: Text("No ledgers found. Create one!"))
                  : ListView.separated(
                      itemCount: _ledgers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final ledger = _ledgers[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.2),
                            child: Text(
                              ledger.name[0].toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            ledger.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(ledger.type),
                          trailing: Text(
                            ledger.openingBalance.toStringAsFixed(2),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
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
}
