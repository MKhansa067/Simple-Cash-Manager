import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import '../../data/db/app_database.dart';
import '../../domain/currency_formatter.dart';
import 'package:drift/drift.dart' as drift;

class NotificationDraftsScreen extends ConsumerWidget {
  const NotificationDraftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final activeBookId = ref.watch(activeBookIdProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Draf Notifikasi Pembayaran')),
      body: StreamBuilder<List<DraftTransaction>>(
        stream: (db.select(db.draftTransactions)..where((t) => t.status.equals('PENDING'))).watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final drafts = snapshot.data!;
          if (drafts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.notifications_active_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('Tidak ada draf pembayaran baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('Notifikasi transaksi dari BCA, Dana, GoPay, OVO, dll. akan muncul di sini secara otomatis.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: drafts.length,
            itemBuilder: (context, index) {
              final draft = drafts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(label: Text(draft.packageName)),
                          Text(CurrencyFormatter.format(draft.parsedAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(draft.rawTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(draft.rawText, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () async {
                              await (db.update(db.draftTransactions)..where((t) => t.id.equals(draft.id))).write(
                                const DraftTransactionsCompanion(status: drift.Value('DISMISSED')),
                              );
                            },
                            child: const Text('Abaikan', style: TextStyle(color: Colors.grey)),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () async {
                              final wallets = await (db.select(db.wallets)..where((w) => w.bookId.equals(activeBookId))).get();
                              if (wallets.isEmpty) return;
                              final walletId = wallets.first.id;

                              await db.into(db.transactions).insert(
                                TransactionsCompanion.insert(
                                  bookId: activeBookId,
                                  type: draft.parsedType,
                                  walletId: walletId,
                                  amount: draft.parsedAmount,
                                  note: draft.rawTitle.isNotEmpty ? draft.rawTitle : 'Notifikasi Pembayaran',
                                  occurredAt: DateTime.now().millisecondsSinceEpoch,
                                  source: const drift.Value('NOTIFICATION'),
                                  createdAt: DateTime.now().millisecondsSinceEpoch,
                                  updatedAt: DateTime.now().millisecondsSinceEpoch,
                                ),
                              );

                              await (db.update(db.draftTransactions)..where((t) => t.id.equals(draft.id))).write(
                                const DraftTransactionsCompanion(status: drift.Value('CONFIRMED')),
                              );

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi berhasil dicatat dari notifikasi!')));
                              }
                            },
                            child: const Text('Catat'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
