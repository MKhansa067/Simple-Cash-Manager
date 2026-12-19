import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers.dart';
import '../../data/db/app_database.dart';

class QuickWidgetHomeScreen extends ConsumerWidget {
  const QuickWidgetHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Widget Input Cepat (Glance Preview)')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Android Home Screen Widget Preview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 16),
            Card(
              color: Colors.teal.shade700,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CashManager Widget', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    const Text('Kas Aktif: Bersih Periode Ini', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.push('/add-tx'),
                          icon: const Icon(Icons.remove, color: Colors.red),
                          label: const Text('Keluar'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => context.push('/add-tx'),
                          icon: const Icon(Icons.add, color: Colors.green),
                          label: const Text('Masuk'),
                        ),
                        IconButton(
                          onPressed: () => context.push('/notifications-drafts'),
                          icon: const Icon(Icons.document_scanner, color: Colors.white),
                          tooltip: 'Draf & Scan',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/notifications-drafts'),
              icon: const Icon(Icons.notifications_active),
              label: const Text('Buka Draf Notifikasi Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}
