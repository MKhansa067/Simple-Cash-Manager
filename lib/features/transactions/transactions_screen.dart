import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import '../../domain/currency_formatter.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _searchQuery = '';
  String _typeFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SearchBar(
              hintText: 'Cari catatan...',
              leading: const Icon(Icons.search),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('Semua', 'ALL'),
                const SizedBox(width: 8),
                _buildFilterChip('Keluar', 'EXPENSE'),
                const SizedBox(width: 8),
                _buildFilterChip('Masuk', 'INCOME'),
                const SizedBox(width: 8),
                _buildFilterChip('Transfer', 'TRANSFER'),
              ],
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              data: (txs) {
                final filtered = txs.where((item) {
                  final tx = item.transaction;
                  final matchesSearch = _searchQuery.isEmpty || tx.note.toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesType = _typeFilter == 'ALL' || tx.type == _typeFilter;
                  return matchesSearch && matchesType;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('Tidak ada transaksi', style: TextStyle(color: Colors.grey)));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final tx = item.transaction;
                    final cat = item.category;
                    final isIncome = tx.type == 'INCOME';
                    final sign = isIncome ? '+' : '-';
                    final color = isIncome ? Colors.green : Colors.red;

                    return Dismissible(
                      key: Key(tx.id.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) async {
                        final db = ref.read(databaseProvider);
                        await (db.delete(db.transactions)..where((t) => t.id.equals(tx.id))).go();
                        return true;
                      },
                      child: ListTile(
                        leading: CircleAvatar(child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward)),
                        title: Text(tx.note.isEmpty ? tx.type : tx.note),
                        subtitle: Text('${tx.type} • ${cat?.name ?? 'Tanpa Kategori'}'),
                        trailing: Text('$sign ${CurrencyFormatter.format(tx.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Gagal memuat transaksi'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _typeFilter == value,
      onSelected: (_) => setState(() => _typeFilter = value),
    );
  }
}
