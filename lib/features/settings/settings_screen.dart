import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<Directory?> _getDocumentsDirectory() async {
    if (Platform.isAndroid) {
      // External storage Documents folder /storage/emulated/0/Documents/CashManager
      final extDir = Directory('/storage/emulated/0/Documents/CashManager');
      if (!await extDir.exists()) {
        try {
          await extDir.create(recursive: true);
        } catch (_) {
          return await getApplicationDocumentsDirectory();
        }
      }
      return extDir;
    }
    return await getApplicationDocumentsDirectory();
  }

  Future<void> _exportCSV(BuildContext context, WidgetRef ref) async {
    final db = ref.read(databaseProvider);
    final bookId = ref.read(activeBookIdProvider);
    final txs = await db.watchTransactionsWithCategory(bookId).first;

    final StringBuffer csv = StringBuffer();
    csv.write('\uFEFF'); // UTF-8 BOM
    csv.writeln('Tanggal,Tipe,Kategori,Dompet,Catatan,Jumlah,Biaya Admin');

    for (final item in txs) {
      final tx = item.transaction;
      final cat = item.category;
      final date = DateTime.fromMillisecondsSinceEpoch(tx.occurredAt);
      final dateStr = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      final typeStr = tx.type == 'INCOME' ? 'Masuk' : tx.type == 'EXPENSE' ? 'Keluar' : 'Transfer';
      final catName = cat?.name ?? '';
      final wallet = await (db.select(db.wallets)..where((w) => w.id.equals(tx.walletId))).getSingleOrNull();
      final walletName = wallet?.name ?? '';
      final note = tx.note.replaceAll('"', '""');
      final amount = tx.amount;
      final fee = tx.feeAmount;
      csv.writeln('"$dateStr",$typeStr,"$catName","$walletName","$note",$amount,$fee');
    }

    final dir = await _getDocumentsDirectory() ?? await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/CashManager_Export_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csv.toString());

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Berhasil diekspor ke folder Documents: ${file.path}')));
    }
  }

  Future<void> _backupDatabase(BuildContext context, WidgetRef ref) async {
    final appDir = await getApplicationDocumentsDirectory();
    final sourceFile = File('${appDir.path}/CashManager.db');
    if (!await sourceFile.exists()) return;

    final docsDir = await _getDocumentsDirectory() ?? appDir;
    final backupFile = File('${docsDir.path}/CashManager_Backup_${DateTime.now().millisecondsSinceEpoch}.db');
    await sourceFile.copy(backupFile.path);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup database disimpan di folder Documents: ${backupFile.path}')));
    }
  }

  Future<void> _restoreDatabase(BuildContext context, WidgetRef ref) async {
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Pulihkan Database (.db)'),
          content: const Text(
            'Panduan Pemulihan:\n\n'
            '1. Salin file cadangan database Anda (CashManager.db) ke folder perangkat:\n'
            '   📁 /storage/emulated/0/Documents/CashManager/\n\n'
            '2. Pastikan nama file adalah CashManager.db.\n'
            '3. Restart aplikasi untuk memuat database yang dipulihkan.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Mengerti')),
          ],
        ),
      );
    }
  }

  void _showProDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CashManager Pro'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Nikmati kebebasan penuh tanpa batas untuk pencatatan keuangan pribadi & bisnis Anda!'),
              SizedBox(height: 12),
              Text('✨ Penawaran Pro yang Didapat:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('• Buku Kas Tanpa Batas (>2 buku)\n• Dompet & Akun Tanpa Batas per Buku (>8 dompet)\n• Ekspor & Impor Cadangan Lanjutan\n• Bebas Iklan Selamanya (Ad-Free)\n• Prioritas Dukungan & Fitur Baru v1.1+'),
              SizedBox(height: 16),
              Text('Harga Spesial Selamanya: Rp 25.000 (sekali bayar seumur hidup)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Nanti Saja')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Menghubungkan ke Google Play Billing (Rp 25.000)...')),
              );
            },
            child: const Text('Buka Pro · Rp 25.000'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('CashManager Pro'),
            subtitle: const Text('Buka semua fitur tanpa batas · Rp 25.000'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showProDialog(context),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Mode Gelap (Dark Mode)'),
            subtitle: const Text('Sesuaikan tampilan gelap aplikasi'),
            value: themeMode == ThemeMode.dark,
            onChanged: (val) {
              ref.read(themeModeProvider.notifier).setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Ekspor CSV'),
            subtitle: const Text('Unduh riwayat transaksi dalam format CSV (UTF-8 BOM)'),
            onTap: () => _exportCSV(context, ref),
          ),
          ListTile(
            title: const Text('Cadangkan Data (.db)'),
            subtitle: const Text('Simpan salinan database SQLite'),
            onTap: () => _backupDatabase(context, ref),
          ),
          ListTile(
            title: const Text('Pulihkan Data (.db)'),
            subtitle: const Text('Pulihkan database dari file cadangan'),
            onTap: () => _restoreDatabase(context, ref),
          ),
        ],
      ),
    );
  }
}
