import 'package:flutter/material.dart';

class ProDialog {
  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('CashManager Pro'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nikmati kebebasan penuh tanpa batas untuk pencatatan keuangan pribadi & bisnis Anda!',
              ),
              SizedBox(height: 12),
              Text(
                '✨ Penawaran Pro yang Didapat:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                '• Buku Kas Tanpa Batas (>2 buku)\n'
                '• Dompet & Akun Tanpa Batas per Buku (>8 dompet)\n'
                '• Ekspor & Impor Cadangan Lanjutan\n'
                '• Bebas Iklan Selamanya (Ad-Free)\n'
                '• Prioritas Dukungan & Fitur Baru v1.1+',
              ),
              SizedBox(height: 16),
              Text(
                'Harga Spesial Selamanya: Rp 25.000 (sekali bayar seumur hidup)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Nanti Saja'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Menghubungkan ke Google Play Billing (Rp 25.000)...',
                  ),
                ),
              );
            },
            child: const Text('Buka Pro · Rp 25.000'),
          ),
        ],
      ),
    );
  }
}
