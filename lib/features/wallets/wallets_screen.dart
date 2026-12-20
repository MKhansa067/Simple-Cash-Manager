import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;
import '../../providers.dart';
import '../../domain/currency_formatter.dart';
import '../../domain/wallet_kind.dart';
import '../../data/db/app_database.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsAsync = ref.watch(walletsProvider);
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dompet')),
      body: walletsAsync.when(
        data: (wallets) {
          return transactionsAsync.when(
            data: (txs) {
              final Map<int, int> balances = {};
              for (var w in wallets) {
                balances[w.id] = w.initialBalance;
              }

              for (var item in txs) {
                final tx = item.transaction;
                if (tx.type == 'INCOME') {
                  balances[tx.walletId] =
                      (balances[tx.walletId] ?? 0) + tx.amount;
                } else if (tx.type == 'EXPENSE') {
                  balances[tx.walletId] =
                      (balances[tx.walletId] ?? 0) - (tx.amount + tx.feeAmount);
                } else if (tx.type == 'TRANSFER') {
                  balances[tx.walletId] =
                      (balances[tx.walletId] ?? 0) - (tx.amount + tx.feeAmount);
                  if (tx.toWalletId != null) {
                    balances[tx.toWalletId!] =
                        (balances[tx.toWalletId!] ?? 0) + tx.amount;
                  }
                }
              }

              final totalBalance = balances.values.fold(0, (a, b) => a + b);

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: Colors.teal.shade700,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Saldo Dompet',
                              style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 8),
                          Text(CurrencyFormatter.format(totalBalance),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...wallets.map((w) {
                    final balance = balances[w.id] ?? 0;
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final walletTextColor = isDark ? Colors.white : null;
                    return Card(
                      color: isDark ? const Color(0xFF2B3331) : null,
                      child: ListTile(
                        leading:
                            Icon(_walletIcon(w.kind), color: walletTextColor),
                        title: Text(w.name,
                            style: TextStyle(color: walletTextColor)),
                        subtitle: Text(_walletSubtitle(w),
                            style: TextStyle(
                                color: isDark ? Colors.white70 : null)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(CurrencyFormatter.format(balance),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: balance < 0
                                      ? Colors.red.shade300
                                      : walletTextColor,
                                )),
                            IconButton(
                              icon: Icon(Icons.edit,
                                  size: 20, color: walletTextColor),
                              onPressed: () =>
                                  _showEditWalletDialog(context, ref, w),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  size: 20, color: Colors.red),
                              onPressed: () async {
                                final db = ref.read(databaseProvider);
                                await (db.update(db.wallets)
                                      ..where((t) => t.id.equals(w.id)))
                                    .write(const WalletsCompanion(
                                        isArchived: drift.Value(true)));
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Gagal hitung saldo'),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Gagal memuat dompet')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddWalletDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddWalletDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final providerController = TextEditingController();
    final balanceController = TextEditingController(text: '0');
    var selectedKind = 'CASH';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tambah Dompet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Dompet'),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedKind,
                decoration: const InputDecoration(labelText: 'Jenis Dompet'),
                items: WalletKind.values
                    .map((kind) => DropdownMenuItem(
                        value: kind, child: Text(WalletKind.label(kind))))
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedKind = value ?? 'CASH'),
              ),
              if (selectedKind != 'CASH') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: providerController,
                  decoration: InputDecoration(
                    labelText:
                        selectedKind == 'BANK' ? 'Nama Bank' : 'Nama Provider',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: balanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Saldo Awal', prefixText: 'Rp '),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final balance =
                        WalletKind.parseOpeningBalance(balanceController.text);
                    if (name.isEmpty || balance == null) return;

                    final db = ref.read(databaseProvider);
                    final bookId = ref.read(activeBookIdProvider);
                    await db.into(db.wallets).insert(
                          WalletsCompanion.insert(
                            bookId: bookId,
                            name: name,
                            kind: selectedKind,
                            providerName:
                                drift.Value(providerController.text.trim()),
                            initialBalance: drift.Value(balance),
                          ),
                        );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditWalletDialog(
      BuildContext context, WidgetRef ref, Wallet wallet) {
    final nameController = TextEditingController(text: wallet.name);
    final providerController = TextEditingController(text: wallet.providerName);
    var selectedKind = wallet.kind;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Edit Dompet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Dompet'),
                  autofocus: true),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: WalletKind.values.contains(selectedKind)
                    ? selectedKind
                    : 'OTHER',
                decoration: const InputDecoration(labelText: 'Jenis Dompet'),
                items: WalletKind.values
                    .map((kind) => DropdownMenuItem(
                        value: kind, child: Text(WalletKind.label(kind))))
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedKind = value ?? 'OTHER'),
              ),
              if (selectedKind != 'CASH') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: providerController,
                  decoration: InputDecoration(
                    labelText:
                        selectedKind == 'BANK' ? 'Nama Bank' : 'Nama Provider',
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    final db = ref.read(databaseProvider);
                    await (db.update(db.wallets)
                          ..where((t) => t.id.equals(wallet.id)))
                        .write(WalletsCompanion(
                      name: drift.Value(name),
                      kind: drift.Value(selectedKind),
                      providerName: drift.Value(providerController.text.trim()),
                    ));
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Simpan Perubahan'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  IconData _walletIcon(String kind) {
    switch (WalletKind.icon(kind)) {
      case 'payments':
        return Icons.payments;
      case 'account_balance':
        return Icons.account_balance;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'credit_card':
        return Icons.credit_card;
      default:
        return Icons.wallet;
    }
  }

  String _walletSubtitle(Wallet wallet) {
    final provider = wallet.providerName.trim();
    return provider.isEmpty
        ? WalletKind.label(wallet.kind)
        : '${WalletKind.label(wallet.kind)} · $provider';
  }
}
