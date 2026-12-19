import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers.dart';
import '../../domain/currency_formatter.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: transactionsAsync.when(
        data: (txs) {
          int totalIncome = 0;
          int totalExpense = 0;
          final Map<int, (String, int, int)> expenseCategoryStats = {};
          final Map<int, (String, int, int)> incomeCategoryStats = {};

          for (var item in txs) {
            final tx = item.transaction;
            final cat = item.category;
            if (tx.type == 'INCOME') {
              totalIncome += tx.amount;
              if (tx.categoryId != null) {
                final current = incomeCategoryStats[tx.categoryId!] ?? (cat?.name ?? 'Kategori #${tx.categoryId}', 0, cat?.colorArgb ?? 0xFF1B6E47);
                incomeCategoryStats[tx.categoryId!] = (current.$1, current.$2 + tx.amount, current.$3);
              }
            } else if (tx.type == 'EXPENSE') {
              totalExpense += tx.amount + tx.feeAmount;
              if (tx.categoryId != null) {
                final current = expenseCategoryStats[tx.categoryId!] ?? (cat?.name ?? 'Kategori #${tx.categoryId}', 0, cat?.colorArgb ?? 0xFFBA1A1A);
                expenseCategoryStats[tx.categoryId!] = (current.$1, current.$2 + tx.amount, current.$3);
              }
            } else if (tx.type == 'TRANSFER') {
              totalExpense += tx.feeAmount;
            }
          }

          final sortedExpenses = expenseCategoryStats.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));
          final sortedIncomes = incomeCategoryStats.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(icon: const Icon(Icons.chevron_left), onPressed: () {}),
                  const Text('Periode Aktif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.chevron_right), onPressed: () {}),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Total Pemasukan', style: TextStyle(color: Colors.grey)),
                      Text(CurrencyFormatter.format(totalIncome), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                      const Divider(height: 24),
                      const Text('Total Pengeluaran', style: TextStyle(color: Colors.grey)),
                      Text(CurrencyFormatter.format(totalExpense), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (totalExpense > 0) ...[
                const Text('Grafik Pengeluaran per Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: sortedExpenses.map((e) {
                        return PieChartSectionData(
                          color: Color(e.value.$3),
                          value: e.value.$2.toDouble(),
                          title: '${(e.value.$2 / totalExpense * 100).toStringAsFixed(0)}%',
                          radius: 50,
                          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Detail Pengeluaran per Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      sortedExpenses.isEmpty
                          ? const Text('Belum ada data pengeluaran')
                          : Column(
                              children: sortedExpenses.map((e) {
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(backgroundColor: Color(e.value.$3), radius: 8),
                                  title: Text(e.value.$1),
                                  trailing: Text(CurrencyFormatter.format(e.value.$2), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Detail Pemasukan per Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      sortedIncomes.isEmpty
                          ? const Text('Belum ada data pemasukan')
                          : Column(
                              children: sortedIncomes.map((e) {
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(backgroundColor: Color(e.value.$3), radius: 8),
                                  title: Text(e.value.$1),
                                  trailing: Text(CurrencyFormatter.format(e.value.$2), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Gagal memuat laporan')),
      ),
    );
  }
}
