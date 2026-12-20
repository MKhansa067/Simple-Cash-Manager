import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import '../../domain/currency_formatter.dart';
import '../../domain/amount_calculator.dart';
import '../../providers.dart';
import '../../data/db/app_database.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  String _expression = '';
  String _note = '';
  String _type = 'EXPENSE'; // INCOME, EXPENSE, TRANSFER
  int? _selectedWalletId;
  int? _selectedToWalletId;
  int? _selectedCategoryId;
  int _feeAmount = 0;

  @override
  Widget build(BuildContext context) {
    final walletsAsync = ref.watch(walletsProvider);
    final categoriesAsync =
        ref.watch(categoriesProvider(_type == 'TRANSFER' ? null : _type));

    // Auto-select first wallet if null
    walletsAsync.whenData((wallets) {
      if (wallets.isNotEmpty) {
        _selectedWalletId ??= wallets.first.id;
        if (_type == 'TRANSFER' && wallets.length > 1) {
          _selectedToWalletId ??=
              wallets.where((w) => w.id != _selectedWalletId).first.id;
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'EXPENSE', label: Text('Keluar')),
            ButtonSegment(value: 'INCOME', label: Text('Masuk')),
            ButtonSegment(value: 'TRANSFER', label: Text('Transfer')),
          ],
          selected: {_type},
          onSelectionChanged: (val) {
            setState(() {
              _type = val.first;
              _selectedCategoryId = null;
            });
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _expression.isEmpty ? '0' : _expression,
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(
                        AmountCalculator.eval(_expression) ?? 0),
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Catatan...',
                      border: InputBorder.none,
                    ),
                    onChanged: (val) => _note = val,
                  ),
                  const SizedBox(height: 16),
                  // Wallet selectors
                  walletsAsync.when(
                    data: (wallets) {
                      if (wallets.isEmpty) return const SizedBox();
                      if (_type == 'TRANSFER') {
                        return Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                value: _selectedWalletId,
                                decoration: const InputDecoration(
                                    labelText: 'Dari Dompet'),
                                items: wallets
                                    .map((w) => DropdownMenuItem(
                                        value: w.id, child: Text(w.name)))
                                    .toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedWalletId = val;
                                    if (_selectedToWalletId == val) {
                                      _selectedToWalletId = null;
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                value: _selectedToWalletId,
                                decoration: const InputDecoration(
                                    labelText: 'Ke Dompet'),
                                items: wallets
                                    .where((w) => w.id != _selectedWalletId)
                                    .map((w) => DropdownMenuItem(
                                        value: w.id, child: Text(w.name)))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedToWalletId = val),
                              ),
                            ),
                          ],
                        );
                      }
                      return DropdownButtonFormField<int>(
                        value: _selectedWalletId,
                        decoration: const InputDecoration(labelText: 'Dompet'),
                        items: wallets
                            .map((w) => DropdownMenuItem(
                                value: w.id, child: Text(w.name)))
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedWalletId = val),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const SizedBox(),
                  ),
                  const SizedBox(height: 16),
                  // Admin fee chips for Transfer or Expense
                  if (_type == 'TRANSFER' || _type == 'EXPENSE') ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Biaya Admin',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [0, 1000, 2500, 5000].map((fee) {
                        return ChoiceChip(
                          label: Text(fee == 0
                              ? 'Rp 0'
                              : '+ ${CurrencyFormatter.format(fee)}'),
                          selected: _feeAmount == fee,
                          onSelected: (_) => setState(() => _feeAmount = fee),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  // Category chips row
                  if (_type != 'TRANSFER')
                    categoriesAsync.when(
                      data: (categories) {
                        if (categories.isEmpty) return const SizedBox();
                        return SizedBox(
                          height: 40,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final cat = categories[index];
                              final isSelected = _selectedCategoryId == cat.id;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  selected: isSelected,
                                  label: Text(cat.name),
                                  onSelected: (_) => setState(
                                      () => _selectedCategoryId = cat.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (_, __) => const SizedBox(),
                    ),
                ],
              ),
            ),
          ),
          _buildNumpad(),
        ],
      ),
    );
  }

  Widget _buildNumpad() {
    final amount = AmountCalculator.eval(_expression) ?? 0;
    final canSave = amount > 0 &&
        _selectedWalletId != null &&
        (_type != 'TRANSFER' ||
            (_selectedToWalletId != null &&
                _selectedToWalletId != _selectedWalletId));

    return SafeArea(
      top: false,
      child: Container(
        color: Theme.of(context).colorScheme.surfaceContainer,
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNumpadRow(['7', '8', '9', '÷']),
            _buildNumpadRow(['4', '5', '6', '×']),
            _buildNumpadRow(['1', '2', '3', '-']),
            _buildNumpadRow(['000', '0', '⌫', '+']),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: canSave ? _saveTransaction : null,
                child: const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveTransaction() async {
    final amount = AmountCalculator.eval(_expression) ?? 0;
    if (amount <= 0) return;

    final db = ref.read(databaseProvider);
    final bookId = ref.read(activeBookIdProvider);
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            bookId: bookId,
            type: _type,
            walletId: _selectedWalletId!,
            toWalletId: _type == 'TRANSFER'
                ? drift.Value(_selectedToWalletId)
                : const drift.Value(null),
            categoryId: _type != 'TRANSFER'
                ? drift.Value(_selectedCategoryId)
                : const drift.Value(null),
            amount: amount,
            feeAmount: drift.Value(_feeAmount),
            note: _note.trim(),
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );

    if (mounted) {
      context.pop();
    }
  }

  Widget _buildNumpadRow(List<String> keys) {
    return Row(
      children: keys
          .map((key) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      backgroundColor: Colors.white,
                    ),
                    onPressed: () => _handleKeyPress(key),
                    child: Text(key,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
              ))
          .toList(),
    );
  }

  void _handleKeyPress(String key) {
    setState(() {
      if (key == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (key == '000') {
        if (_expression.isNotEmpty &&
            !'+-×÷'.contains(_expression[_expression.length - 1])) {
          _expression += '000';
        }
      } else {
        _expression += key;
      }
    });
  }
}
