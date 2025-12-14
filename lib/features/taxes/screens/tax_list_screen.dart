import 'package:flutter/material.dart';
import 'package:tally/features/taxes/models/tax_model.dart';
import 'package:tally/features/taxes/repositories/tax_repository.dart';
import 'package:tally/features/taxes/screens/create_tax_dialog.dart';

class TaxListScreen extends StatefulWidget {
  const TaxListScreen({super.key});

  @override
  State<TaxListScreen> createState() => _TaxListScreenState();
}

class _TaxListScreenState extends State<TaxListScreen> {
  final TaxRepository _repository = TaxRepository();
  List<Tax> _taxes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTaxes();
  }

  Future<void> _loadTaxes() async {
    setState(() => _isLoading = true);
    final taxes = await _repository.getAllTaxes();
    setState(() {
      _taxes = taxes;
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
                'Taxes',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final result = await showDialog(
                    context: context,
                    builder: (context) => const CreateTaxDialog(),
                  );
                  if (result == true) {
                    _loadTaxes();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Create Tax'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _taxes.isEmpty
                  ? const Center(child: Text("No taxes found."))
                  : ListView.separated(
                      itemCount: _taxes.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final tax = _taxes[index];
                        return ListTile(
                          leading: const Icon(Icons.percent),
                          title: Text(
                            tax.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Text(
                            '${tax.rate}%',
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
