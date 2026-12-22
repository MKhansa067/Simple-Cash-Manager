import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import '../../providers.dart';
import '../../domain/currency_formatter.dart';
import '../../domain/wallet_balance.dart';
import '../../data/db/app_database.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeBookAsync = ref.watch(activeBookProvider);
    final walletsAsync = ref.watch(walletsProvider);
    final transactionsAsync = ref.watch(transactionsProvider);

    final bookName = activeBookAsync.when(
      data: (b) => b?.name ?? 'Kas Utama',
      loading: () => 'Memuat...',
      error: (_, __) => 'Kas',
    );

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => _showBookShelf(context, ref),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(bookName),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              ActionChip(
                label: const Text('Periode Ini'),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          transactionsAsync.when(
            data: (txs) {
              int income = 0;
              int expense = 0;
              for (var item in txs) {
                final tx = item.transaction;
                if (tx.type == 'INCOME') {
                  income += tx.amount;
                } else if (tx.type == 'EXPENSE') {
                  expense += tx.amount + tx.feeAmount;
                } else if (tx.type == 'TRANSFER') {
                  expense += tx.feeAmount;
                }
              }
              final net = income - expense;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Selisih periode ini',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text(CurrencyFormatter.format(net),
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Pemasukan',
                                  style: TextStyle(color: Colors.green)),
                              Text(CurrencyFormatter.format(income),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Pengeluaran',
                                  style: TextStyle(color: Colors.red)),
                              Text(CurrencyFormatter.format(expense),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Gagal memuat ringkasan'),
          ),
          const SizedBox(height: 16),
          walletsAsync.when(
            data: (wallets) {
              if (wallets.isEmpty) {
                return const Text('Belum ada dompet');
              }
              return transactionsAsync.when(
                data: (txs) {
                  final balances = calculateWalletBalances(
                    initialBalances: {
                      for (final wallet in wallets)
                        wallet.id: wallet.initialBalance,
                    },
                    transactions: txs.map((item) {
                      final tx = item.transaction;
                      return WalletBalanceEntry(
                        type: tx.type,
                        walletId: tx.walletId,
                        toWalletId: tx.toWalletId,
                        amount: tx.amount,
                        feeAmount: tx.feeAmount,
                      );
                    }),
                  );
                  return SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: wallets.length,
                      itemBuilder: (context, index) {
                        final wallet = wallets[index];
                        return _buildWalletCard(
                          context,
                          wallet.name,
                          balances[wallet.id] ?? wallet.initialBalance,
                        );
                      },
                    ),
                  );
                },
                loading: () => const SizedBox(
                    height: 90,
                    child: Center(child: CircularProgressIndicator())),
                error: (_, __) => const SizedBox(),
              );
            },
            loading: () => const SizedBox(
                height: 90, child: Center(child: CircularProgressIndicator())),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Terbaru',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                child: const Text('Semua'),
              ),
            ],
          ),
          transactionsAsync.when(
            data: (txs) {
              if (txs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                      child: Text('Belum ada transaksi',
                          style: TextStyle(color: Colors.grey))),
                );
              }
              final recent = txs.take(5).toList();
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recent.length,
                itemBuilder: (context, index) {
                  final item = recent[index];
                  final tx = item.transaction;
                  final cat = item.category;
                  final isIncome = tx.type == 'INCOME';
                  final sign = isIncome ? '+' : '-';
                  final color = isIncome ? Colors.green : Colors.red;
                  return ListTile(
                    leading: CircleAvatar(
                        child: Icon(isIncome
                            ? Icons.arrow_downward
                            : Icons.arrow_upward)),
                    title: Text(tx.note.isEmpty ? tx.type : tx.note),
                    subtitle:
                        Text('${tx.type} • ${cat?.name ?? 'Tanpa Kategori'}'),
                    trailing: Text(
                        '$sign ${CurrencyFormatter.format(tx.amount)}',
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.bold)),
                    onTap: () {},
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Gagal memuat transaksi'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-tx'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context, String name, int balance) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foregroundColor = isDark ? Colors.white : null;
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B3331) : Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF506662) : Colors.teal.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: foregroundColor),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(CurrencyFormatter.format(balance),
                style: TextStyle(fontSize: 12, color: foregroundColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _archiveBook(
      BuildContext context, WidgetRef ref, Book book) async {
    final activeBookId = ref.read(activeBookIdProvider);
    if (book.id == activeBookId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pindah ke buku lain sebelum menghapus buku ini.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Buku Kas'),
        content:
            Text('Apakah kamu yakin ingin menghapus buku kas ${book.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await (ref.read(databaseProvider).update(ref.read(databaseProvider).books)
          ..where((row) => row.id.equals(book.id)))
        .write(const BooksCompanion(isArchived: drift.Value(true)));
  }

  Future<void> _showBookActions(
      BuildContext context, WidgetRef ref, Book book) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Buku'),
              onTap: () => Navigator.pop(sheetContext, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus Buku'),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'delete') {
      await _archiveBook(context, ref, book);
      return;
    }
    if (action == 'edit' && context.mounted) {
      _showEditBookDialog(context, ref, book);
    }
  }

  void _showEditBookDialog(BuildContext context, WidgetRef ref, Book book) {
    final controller = TextEditingController(text: book.name);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Buku Kas'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama Buku'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              await (ref
                      .read(databaseProvider)
                      .update(ref.read(databaseProvider).books)
                    ..where((row) => row.id.equals(book.id)))
                  .write(BooksCompanion(name: drift.Value(name)));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showBookShelf(BuildContext context, WidgetRef ref) {
    final hostContext = context;
    final hostRef = ref;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final booksAsync = ref.watch(booksProvider);
            final activeBookId = ref.watch(activeBookIdProvider);

            return Container(
              padding: const EdgeInsets.all(24),
              height: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rak Buku Kas',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: booksAsync.when(
                      data: (books) {
                        return GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2.2,
                          ),
                          itemCount: books.length + 1,
                          itemBuilder: (context, index) {
                            if (index == books.length) {
                              return InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                  _showAddBookDialog(hostContext, hostRef);
                                },
                                child: const Card(
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add),
                                        SizedBox(width: 4),
                                        Text('Buku Baru'),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }
                            final book = books[index];
                            final isActive = book.id == activeBookId;
                            return InkWell(
                              onTap: () {
                                hostRef
                                    .read(activeBookIdProvider.notifier)
                                    .setActiveBook(book.id);
                                Navigator.pop(context);
                              },
                              onLongPress: () {
                                Navigator.pop(context);
                                _showBookActions(hostContext, hostRef, book);
                              },
                              child: Card(
                                color: isActive ? Colors.teal : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Center(
                                    child: Text(
                                      book.name,
                                      style: TextStyle(
                                        color: isActive ? Colors.white : null,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Text('Gagal memuat buku'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddBookDialog(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseProvider);
    final notifier = ref.read(activeBookIdProvider.notifier);
    final nameController = TextEditingController();
    String selectedTemplate = 'PERSONAL';
    int selectedCycleDay = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tambah Buku Baru',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                          labelText: 'Nama Buku (cth. Kas Usaha, Pribadi)',
                          border: OutlineInputBorder()),
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    const Text('Template Buku',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Pribadi'),
                          selected: selectedTemplate == 'PERSONAL',
                          onSelected: (val) =>
                              setState(() => selectedTemplate = 'PERSONAL'),
                        ),
                        ChoiceChip(
                          label: const Text('Usaha'),
                          selected: selectedTemplate == 'BUSINESS',
                          onSelected: (val) =>
                              setState(() => selectedTemplate = 'BUSINESS'),
                        ),
                        ChoiceChip(
                          label: const Text('Tabungan'),
                          selected: selectedTemplate == 'SAVINGS',
                          onSelected: (val) =>
                              setState(() => selectedTemplate = 'SAVINGS'),
                        ),
                        ChoiceChip(
                          label: const Text('Kosong / Custom'),
                          selected: selectedTemplate == 'CUSTOM',
                          onSelected: (val) =>
                              setState(() => selectedTemplate = 'CUSTOM'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tanggal Mulai Siklus (1 - 31)',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButton<int>(
                          value: selectedCycleDay,
                          items: List.generate(31, (i) => i + 1).map((day) {
                            return DropdownMenuItem(
                                value: day, child: Text('Tgl $day'));
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => selectedCycleDay = val ?? 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final name = nameController.text.trim();
                          if (name.isNotEmpty) {
                            final now = DateTime.now().millisecondsSinceEpoch;
                            final bookId = await db.into(db.books).insert(
                                  BooksCompanion.insert(
                                    name: name,
                                    colorArgb: selectedTemplate == 'BUSINESS'
                                        ? 0xFF3F51B5
                                        : 0xFF00796B,
                                    iconKey: selectedTemplate == 'BUSINESS'
                                        ? 'store'
                                        : 'wallet',
                                    template: selectedTemplate,
                                    cycleStartDay:
                                        drift.Value(selectedCycleDay),
                                    createdAt: now,
                                  ),
                                );

                            if (selectedTemplate == 'BUSINESS') {
                              await db.into(db.wallets).insert(
                                  WalletsCompanion.insert(
                                      bookId: bookId,
                                      name: 'Kas Toko',
                                      kind: 'CASH',
                                      initialBalance: const drift.Value(0)));
                              await db.into(db.wallets).insert(
                                  WalletsCompanion.insert(
                                      bookId: bookId,
                                      name: 'BCA Usaha',
                                      kind: 'BANK',
                                      initialBalance: const drift.Value(0)));
                            } else {
                              await db.into(db.wallets).insert(
                                  WalletsCompanion.insert(
                                      bookId: bookId,
                                      name: 'Tunai',
                                      kind: 'CASH',
                                      initialBalance: const drift.Value(0)));
                            }

                            final categoriesList =
                                selectedTemplate == 'BUSINESS'
                                    ? [
                                        (
                                          'Penjualan',
                                          'INCOME',
                                          0xFF1B6E47,
                                          'store'
                                        ),
                                        ('Modal', 'INCOME', 0xFF4CAF50, 'card'),
                                        (
                                          'Bahan Baku',
                                          'EXPENSE',
                                          0xFFFF9800,
                                          'inventory'
                                        ),
                                        (
                                          'Gaji Karyawan',
                                          'EXPENSE',
                                          0xFF2196F3,
                                          'people'
                                        ),
                                        (
                                          'Operasional',
                                          'EXPENSE',
                                          0xFF9C27B0,
                                          'receipt'
                                        ),
                                      ]
                                    : [
                                        ('Gaji', 'INCOME', 0xFF1B6E47, 'work'),
                                        ('Bonus', 'INCOME', 0xFF4CAF50, 'card'),
                                        (
                                          'Makanan',
                                          'EXPENSE',
                                          0xFFFF9800,
                                          'restaurant'
                                        ),
                                        (
                                          'Transportasi',
                                          'EXPENSE',
                                          0xFF2196F3,
                                          'directions_car'
                                        ),
                                        (
                                          'Belanja',
                                          'EXPENSE',
                                          0xFF9C27B0,
                                          'shopping_cart'
                                        ),
                                        (
                                          'Tagihan',
                                          'EXPENSE',
                                          0xFFE91E63,
                                          'receipt'
                                        ),
                                      ];

                            for (var cat in categoriesList) {
                              await db.into(db.categories).insert(
                                    CategoriesCompanion.insert(
                                      bookId: bookId,
                                      name: cat.$1,
                                      type: cat.$2,
                                      colorArgb: cat.$3,
                                      iconKey: cat.$4,
                                    ),
                                  );
                            }

                            await notifier.setActiveBook(bookId);
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          }
                        },
                        child: const Text('Buat Buku & Dompet Baru'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
