# Wallet Types and Opening Balance Design

## Intent

Membuat `Tambah Dompet` mendukung jenis dompet dan saldo awal agar dompet mencerminkan sumber saldo nyata, bukan selalu `CASH` dengan saldo `0`.

## Goals

- User dapat memilih jenis: Tunai, Bank, E-Wallet, Kartu Kredit, Lainnya.
- User dapat mengisi nama provider untuk Bank/E-Wallet/Kartu Kredit/Lainnya.
- User dapat mengisi saldo awal.
- Saldo awal masuk ke perhitungan saldo dompet.
- Jenis dan provider terlihat di daftar dompet.
- Tidak menambah dependency atau asset.
- Setiap iterasi diverifikasi dan dibuat Git commit.

## Non-goals

- Tidak mengubah model transaksi.
- Tidak membuat saldo penyesuaian.
- Tidak membuat aturan hutang kartu kredit.
- Tidak mengedit saldo awal setelah dompet memiliki transaksi.
- Tidak membuat jenis dompet custom bebas pada tahap ini.

## Data model

Kolom existing `Wallets.kind` tetap dipakai dengan nilai stabil:

- `CASH`
- `BANK`
- `EWALLET`
- `CREDIT`
- `OTHER`

Tambahkan kolom `providerName` nullable/default kosong untuk nama provider. Migration Drift menaikkan schema version tanpa menghapus data.

`initialBalance` existing tetap dipakai untuk saldo awal. Nilai wajib integer non-negatif dari form.

## UI behavior

Form tambah:

- Nama Dompet, wajib.
- Jenis Dompet, default `CASH`.
- Nama Bank/Provider, tampil ketika jenis bukan `CASH`; label mengikuti jenis.
- Saldo Awal, default `0`.
- Simpan aktif hanya jika nama valid dan saldo valid.

Daftar dompet:

- Judul: nama dompet.
- Subtitle: label jenis dan provider jika ada.
- Saldo: hasil `initialBalance` + transaksi existing.
- Ikon mengikuti jenis.

Edit:

- Nama dan jenis dapat diedit.
- Provider dapat diedit.
- Saldo awal tidak diedit melalui form bila dompet sudah memiliki transaksi.
- Untuk dompet tanpa transaksi, saldo awal tetap dapat diedit.

## Validation

- Nama tidak boleh kosong setelah trim.
- Saldo hanya angka lokal yang dapat diparse menjadi integer.
- Saldo negatif ditolak.
- Provider opsional, tetapi jika jenis bukan `CASH`, provider boleh diisi dan ditampilkan jika tersedia.

## Testing

- Unit test mapping kind ke label dan ikon.
- Unit test parsing saldo awal valid, kosong, dan negatif.
- Test migration/providerName mempertahankan wallet existing.
- Flutter test regresi.
- Scoped analyze file yang berubah.
- Manual: tambah Cash, Bank+BCA, E-Wallet+DANA, Credit, Other; verifikasi saldo dan restart aplikasi.

## Iteration commits

1. `feat(wallet): add wallet type and provider data`
2. `feat(wallet): add wallet type and opening balance form`
3. `test(wallet): cover wallet type and opening balance`
4. `refactor(wallet): show wallet metadata and type icons`
