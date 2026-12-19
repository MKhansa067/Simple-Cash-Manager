# Cashflow Pro Design

## Intent

Menyelesaikan fitur Fase 2 yang bisa dikerjakan sekarang tanpa mengubah transaksi berulang:

1. Backup dan restore database SQLite biasa.
2. Laporan periode bebas.
3. Ekspor CSV berdasarkan periode.
4. Google Play Billing CashManager Pro.
5. Buku Kas dan dompet tanpa batas untuk Pro.
6. Widget Android native.
7. Akses notifikasi Android dan draf transaksi otomatis.
8. Anggaran kategori.

Transaksi berulang ditunda.

## Goals

- Data user dapat dicadangkan dan dipulihkan dengan aman secara operasional.
- User dapat memilih tanggal laporan dan ekspor.
- Status Pro berasal dari Google Play Billing, bukan hanya `pro_cached`.
- User Pro tidak dibatasi Buku Kas/dompet.
- Widget Android dapat menampilkan ringkasan dan membuka form transaksi.
- Notifikasi bank/e-wallet dapat diproses lokal menjadi draf yang perlu dikonfirmasi user.
- User dapat membuat anggaran kategori per bulan.

## Non-goals

- Tidak membuat transaksi berulang.
- Tidak membuat sinkronisasi cloud.
- Tidak mengenkripsi file backup pada tahap ini.
- Tidak mencatat transaksi otomatis tanpa konfirmasi user.
- Tidak mengirim isi notifikasi atau data keuangan ke server.
- Tidak membuat sistem billing custom.

## Constraints

- Flutter + Riverpod + Drift + SQLite tetap dipakai.
- Android native integration memakai Kotlin dan MethodChannel/service seperlunya.
- Backup berupa file `CashManager.db` biasa.
- Restore membuat backup salinan database aktif sebelum mengganti file.
- Restore hanya menerima file database yang lolos validasi dasar.
- Fitur transaksi berulang tidak disentuh.
- Setiap subsistem harus punya test logic atau widget test yang relevan.
- User menguji setiap tahap sebelum tahap berikutnya.

## Approaches

### 1. Bertahap per subsistem

Mengerjakan backup/restore, laporan/CSV, billing/gate, widget, notification listener, lalu anggaran. Setiap tahap dapat dites dan error Android native terisolasi. Dipilih.

### 2. Semua fitur sekaligus

Lebih cepat terlihat lengkap, tetapi migrasi Drift, billing, widget, dan notification listener bercampur sehingga sulit menemukan sumber masalah. Ditolak.

### 3. Flutter-only

Cocok untuk laporan, CSV, backup, dan anggaran, tetapi tidak dapat membuat Home Screen Widget atau membaca notifikasi Android dengan benar. Ditolak.

## Architecture

### Shared domain/data

- Tambah service untuk backup/restore file DB.
- Tambah state laporan periode di `ReportsScreen` atau provider khusus.
- Tambah provider entitlement Pro dan gate dompet.
- Tambah tabel `Budgets` melalui Drift migration.

### Android integration

- Billing memakai plugin Flutter yang cocok dengan project dan product ID Play Console yang dikonfigurasi.
- Widget memakai Android native `AppWidgetProvider` atau Glance, dengan deep link ke Flutter.
- Notification listener memakai Android `NotificationListenerService`.
- Data notifikasi diproses lokal, dideduplicate berdasarkan fingerprint, lalu dimasukkan ke `DraftTransactions` melalui bridge yang aman.

## Phases

### Phase 2.1 — Data safety

- Backup DB ke file pilihan user.
- Restore file DB biasa.
- Backup otomatis sebelum restore.
- Validasi file dan pesan kegagalan.
- Test service dengan temporary files.

### Phase 2.2 — Reports and CSV

- Date range picker.
- Query memakai `startTime` dan `endTime`.
- Laporan menampilkan periode aktif.
- CSV memakai periode yang sama.

### Phase 2.3 — Pro entitlement

- Integrasi Google Play Billing.
- Product ID configurable.
- Purchase, acknowledge, restore purchase.
- Update entitlement lokal.
- Gate Buku Kas dan dompet.
- Fallback offline memakai entitlement terakhir yang telah diverifikasi.

### Phase 2.4 — Android widget

- Widget ringkasan cashflow.
- Tombol deep link ke tambah pemasukan/pengeluaran.
- Receiver update.
- Empty/error state.

### Phase 2.5 — Notification drafts

- Permission/access explanation UI.
- Intent ke Notification Access Settings.
- Listener service.
- Filter package dan parser nominal dasar.
- Fingerprint deduplication.
- Draft tetap membutuhkan konfirmasi user.

### Phase 2.6 — Budgets

- Drift table dan migration.
- CRUD anggaran kategori/bulan.
- Progress actual vs limit.
- Gate Pro bila ditetapkan sebagai fitur Pro.

## Open implementation calls

- Product ID billing harus diberikan dari Play Console sebelum transaksi nyata diuji. Placeholder hanya boleh dipakai untuk compile.
- Widget Android tahap pertama hanya ringkasan dan deep link; input langsung dari widget ditunda bila membutuhkan form native.
- Parser notifikasi dimulai dari format yang diberikan saat testing device, bukan asumsi universal.
- Restore database meminta aplikasi restart setelah penggantian file jika koneksi database aktif tidak dapat direopen dengan aman.

## Acceptance

Fase 2 dianggap selesai hanya jika setiap phase memiliki test, command verifikasi lulus, dan checklist manual untuk perangkat Android pada fitur native.
