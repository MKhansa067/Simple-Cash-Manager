# 1
the flow and the UI should be as same as the example from D:\Development\Flutter\simple_cash_manager\uiux_references

use the needed skill for the crucial decision and for further development, make it simple and don't waste my token and time. Use D:\Development\Flutter\simple_cash_manager\.agents\skills and see the root, there you can find needed skills and example.

# 2
This is mobile application for cash management, the flow is:
Here is the complete CashManager app flow and interactive breakdown, structured as a numbered screen-by-screen guide tailored for a Flutter / Dart architecture (using go_router for navigation, Drift or sqflite with int Rupiah amounts, and Material 3 widgets):

Onboarding Page (@Onboarding — Mulai Tanpa Akun)

Flow: Shown only on first launch (SharedPreferences / flutter_secure_storage flag). No login or account creation—automatically seeds a default "Keuangan Pribadi" book and "Tunai" wallet in SQLite.
Clickable & Functional Elements:
Lewati (Skip) button: Skips cycle setup and navigates straight to Home (context.go('/home')).
Cycle Start Day Chips (Tgl 1, Tgl 5, Tgl 25, Pilih tanggal lain): ChoiceChip row that sets cycleStartDay (1–31) on the default book.
Mulai mencatat (FilledButton): Saves the chosen cycle day and routes to Home.
Home Page (Beranda) (@Beranda — Kas Jualan PO & Dark Mode @Beranda — Mode Gelap)

Flow: Root destination inside a Scaffold with a 4-tab NavigationBar (Beranda, Transaksi, Laporan, Dompet). Always opens directly to the last active cashbook.
Clickable & Functional Elements:
Book Title Trigger (▾ Kas Jualan PO): Opens the Book Shelf modal bottom sheet (showModalBottomSheet).
Settings Icon (⚙): Pushes the Settings route (context.push('/settings')).
Cycle Period Chip (25 Nov – 24 Des): Opens a period picker to inspect previous or next payday cycles.
Period Summary Card (Selisih periode ini): Displays net balance, total income, and total expense; tapping navigates to the Reports tab.
Admin Fee Card (Biaya admin periode ini): Tapping opens a filtered transaction list showing transactions with feeAmount > 0.
Wallets Horizontal Strip (ListView.builder horizontal): Tapping any wallet card (Tunai, BCA, Dana) opens its wallet detail/filtered transactions; Lihat semua switches to the Wallets tab.
Recent Transactions List (Terbaru): Tapping an item opens edit mode in Add Transaction; Semua switches to the Transactions tab.
Floating Action Button (+): Pushes Add Transaction (context.push('/add-tx')), returning a SnackBar with "Tersimpan · Urungkan" (Undo) on save.
Book Shelf (Rak Buku Kas — Bottom Sheet) (@Rak Buku Kas — Pemilih Buku)

Flow: Modal bottom sheet (showModalBottomSheet with RoundedRectangleBorder 28dp top radius) triggered from the Home header.
Clickable & Functional Elements:
Book Cards (GridView.builder 2-column): Tapping a book animates its cover (AnimationController / Tween respecting MediaQuery.disableAnimations), updates activeBookId, closes the sheet, and refreshes Home. Long-pressing opens edit/reorder/archive options.
Add Book / Pro Lock Card (Buku baru / Buka dengan Pro): If active books < 2 (or user is Pro), opens Add New Book; otherwise opens CashManager Pro.
Lihat semua buku: Opens a combined summary across all active books.
Add New Book (Bottom Sheet) (@Tambah Buku Baru — Bottom Sheet)

Flow: Single-screen showModalBottomSheet for creating or editing a cashbook.
Clickable & Functional Elements:
Nama buku (TextField): Book title input.
Template Chips (Pribadi, Usaha, Tabungan, Kosong): Pre-populates default income/expense categories and a "Tunai" wallet inside a database transaction.
Warna sampul (Color swatches) & Ikon (Icon grid): Sets colorArgb and iconKey.
Tanggal mulai siklus (25 ▾): Opens a 1–31 day picker (short months clamp to the last day of the month).
Buat buku (FilledButton): Inserts the book + seed categories/wallet, sets it active, and closes the sheet.
Add Transaction (Numpad Cepat) (@Tambah Transaksi — Numpad Cepat)

Flow: Full-screen Task Flow (context.push('/add-tx')) designed for ≤ 5-second entry, also reachable via Android App Shortcut (quick_actions package).
Clickable & Functional Elements:
Close (✕): Discards unsaved input and pops back.
Type Switcher (SegmentedButton for Keluar | Masuk | Transfer): Switches between expense, income, and Transfer Between Wallets mode.
Category Chips: Horizontal scrollable FilterChip list filtered by INCOME or EXPENSE.
Wallet & Date Pills: Opens bottom sheets for wallet selection and showDatePicker.
Catatan (TextField with autocomplete): Queries past notes by frequency; picking a suggestion auto-fills the last used category and wallet.
Biaya admin Chips (0, +1.000, +2.500, Lain): One-tap admin fee presets (Lain opens a custom fee dialog).
Calculator Numpad (7–9, 4–6, 1–3, 000, 0, ⌫, ÷ × − +): Pure Dart expression parser (supports order of operations and integer rounding, no eval).
Simpan (FilledButton): Enabled only when amount > 0; saves to SQLite and pops with an Undo SnackBar.
Transactions Page (Transaksi) (@Transaksi — Kas Jualan PO)

Flow: 2nd NavigationBar tab showing all transactions in the active book grouped by day with daily net totals.
Clickable & Functional Elements:
Search Bar (Cari catatan…): Filters transactions live via SQL LIKE query.
Filter Button (Filter): Opens a bottom sheet to filter by wallet, category, or date range.
Quick Type Chips (Semua, Keluar, Masuk, Transfer): Filters the list by TxType.
Transaction Rows: Tapping opens edit mode; swiping or deleting triggers an Undo SnackBar.
Reports Page (Laporan) (@Laporan — Kas Jualan PO)

Flow: 3rd NavigationBar tab summarizing cashflow for the selected cycle period.
Clickable & Functional Elements:
Period Stepper (◂ 25 Nov – 24 Des ▸): Steps backward/forward through cycle periods.
Expense Donut & Category Bars (CustomPainter or fl_chart): Shows percentage and Rupiah totals per category; tapping a category filters its transactions.
Weekly Trend Chart: Bar comparison of Masuk vs Keluar across weeks M1–M4.
Biaya admin periode ini: Opens the list of transactions with admin fees.
Wallets Page (Dompet) (@Dompet — Kas Jualan PO)

Flow: 4th NavigationBar tab managing wallets within the active book (Free limit: 8 wallets per book).
Clickable & Functional Elements:
Transfer antar dompet (FilledButton.tonal): Opens Transfer Between Wallets.
Wallet List Rows (Tunai, BCA, Dana): Tapping shows wallet transactions; ⋮ menu allows editing name/initial balance or archiving (warns if balance ≠ 0).
FAB (+): Opens add-wallet sheet (or CashManager Pro if 8-wallet Free limit is reached).
Transfer Between Wallets (@Transfer Antar Dompet)

Flow: Transfer mode of the Add Transaction screen. Moves balance between two wallets in the same book without counting the principal as an expense.
Clickable & Functional Elements:
Dari / Ke Wallet Cards: Pick source and destination wallets (same-wallet transfer is blocked).
Swap Button (→): Swaps source and destination wallets in one tap.
Biaya admin Chips: Admin fee is deducted from the source wallet and counted as an expense.
Simpan transfer: Inserts a single TRANSFER row with walletId, toWalletId, and feeAmount.
Settings Page (Pengaturan) (@Pengaturan — CashManager)

Flow: Pushed from the Home gear icon.
Clickable & Functional Elements:
Lihat Pro / Pulihkan pembelian: Opens CashManager Pro or triggers InAppPurchase.instance.restorePurchases().
Tanggal mulai siklus & Kategori buku: Edits the active book's cycle day or manages its categories.
Tema aplikasi: Switches ThemeMode.system, light, or dark.
Kunci aplikasi (Switch): Enables local_auth biometric/PIN lock on app resume.
Ekspor CSV: Exports the active book's transactions with UTF-8 BOM via file_picker / SAF.
Simpan cadangan / Pulihkan cadangan: Exports/imports the raw SQLite .db file (validating SQLite header & PRAGMA user_version before overwriting).
CashManager Pro (@CashManager Pro)

Flow: Calm, non-intrusive paywall for the one-time pro_lifetime non-consumable purchase (in_app_purchase package).
Clickable & Functional Elements:
Close (✕): Dismisses without blocking core usage.
Pulihkan pembelian: Queries Google Play / App Store for existing pro_lifetime entitlement.
Buka Pro · Rp 25.000: Launches the Play Billing purchase sheet.
Receipt Scanner (Scan Struk — v1.1) (@Scan Struk — Konfirmasi OCR)

Flow: Offline OCR flow using google_mlkit_text_recognition (image_picker / camera). Never auto-saves without user confirmation.
Clickable & Functional Elements:
Editable Nominal, Catatan, Tanggal Fields: Pre-filled from OCR regex parsing; always user-editable.
Kategori & Dompet Chips: Adjusts suggested category/wallet.
Ulang: Retakes the receipt photo.
Simpan transaksi: Confirms and saves the transaction.
Quick Input Home Widget (v1.1) (@Widget Input Cepat (Glance))

Flow: Android home-screen widget built with home_widget (bridging to Jetpack Glance / RemoteViews), displaying the default book's net period balance.
Clickable & Functional Elements:
Scan Icon: Deep-links directly into Scan Struk.
Catat keluar / Masuk: Deep-links directly into Add Transaction pre-set to EXPENSE or INCOME.
Payment Notification Drafts (Draf Notifikasi Pembayaran — v1.2) (@Draf Notifikasi Pembayaran)

Flow: Opt-in queue fed by an Android NotificationListenerService (bridged to Flutter via MethodChannel / EventChannel). Only listens to whitelisted e-wallet/bank packages locally; raw notification text is deleted once confirmed or dismissed.
Clickable & Functional Elements:
Filter/Whitelist Icon (tune): Opens Android Notification Access settings and manages whitelisted payment apps.
Wallet & Category Pills on each draft card: Lets the user adjust the auto-matched wallet/category before saving.
Abaikan: Marks the draft DISMISSED and purges rawText.
Catat: Confirms the draft, inserts it into transactions with source = NOTIFICATION, and removes it from the pending queue.

# 3
Build **CashManager**, an offline-first personal and micro-business cashbook Android app in **Flutter (Dart)** using **Material 3** (`useMaterial3: true`), **Indonesian UI copy**, and **local SQLite storage**.

## 1. Final Goal
Deliver a complete, runnable, offline-first Flutter Android app (`minSdk 26`) where a user can:
1. Launch directly into the app without creating an account (optional 1-screen Onboarding that seeds a default `"Keuangan Pribadi"` book and `"Tunai"` wallet).
2. Switch between multiple cashbooks via a **Book Shelf (Rak Buku Kas)** modal bottom sheet, and create new books with category templates (`PERSONAL`, `BUSINESS`, `SAVINGS`, `CUSTOM`), cover color, icon, and custom payday cycle start day (`1–31`).
3. Record **Income**, **Expense**, and **Internal Wallet Transfer** transactions in under 5 seconds using a built-in **calculator numpad** (`+`, `−`, `×`, `÷`, `000`, `⌫`), one-tap **admin fee chips** (`0`, `+1.000`, `+2.500`, custom), and note autocomplete.
4. View cycle-accurate **Home (Beranda)** summaries, **Daily Grouped Transactions** with search & filters, **Reports (Laporan)** with category donut chart + weekly trend + total admin fees, and **Wallets (Dompet)** with live computed balances.
5. Export CSV (with UTF-8 BOM), manually backup/restore the `.db` SQLite file (validating SQLite header + schema version before overwriting), lock the app with biometric/device PIN, and switch Light/Dark/System themes.

## 2. Hard Restrictions (Do NOT Violate)
- **No backend, no login, no cloud sync:** 100% offline. Never add Firebase Auth, REST APIs, or analytics SDKs that read transaction amounts or notes.
- **No `double` or `num` for money:** Store and compute all currency values strictly as `int` (64-bit integer Rupiah). Format display using `intl` (`Rp 2.450.000`, dot thousand separators, `tabularFigures`).
- **Never store wallet balances:** Compute wallet balances dynamically from `initial_balance + income - (expense + fee) - (transfer_out + fee) + transfer_in`.
- **Transfers are a single row:** `type = 'TRANSFER'` with `wallet_id` (source) and `to_wallet_id` (destination, must differ). Transfer principal is **excluded** from period expenses; transfer `fee_amount` **is included** in period expenses.
- **Archive, don't hard-delete history:** Books and wallets with existing transactions can only be archived (`is_archived = 1`). Deleting a transaction must support a 5-second **Undo** `SnackBar`.
- **No `eval()` or unsafe expression parsing:** Write a pure Dart recursive-descent parser for the numpad (`+`, `-`, `*`, `/`) that rounds division to `int` and safely returns `null` on divide-by-zero or malformed input.
- **No destructive DB migrations:** Export schemas and write explicit SQLite migrations; never wipe user data on version upgrade.
- **Scope discipline (v1.0 only):** Do NOT implement cloud Drive sync, Notification Listener, or Receipt OCR unless explicitly requested in a follow-up—focus on rock-solid v1.0 core + clean stubs/limits for Free (max 2 books, max 8 wallets/book) vs Pro (`pro_lifetime` non-consumable via `in_app_purchase`).

## 3. Tech Stack & Packages
- **State Management:** `flutter_riverpod` (or `riverpod`)
- **Database:** `drift` + `sqlite3_flutter_libs` + `path_provider` (single `CashManager.db` file for easy backup/restore)
- **Preferences:** `shared_preferences` (`active_book_id`, `theme_mode`, `app_lock_enabled`, `pro_cached`)
- **Navigation:** `go_router` (4-tab `NavigationBar` shell for Beranda, Transaksi, Laporan, Dompet; full-screen Task Flow routes for Add Transaction, Transfer, Settings, Pro)
- **Charts & Utilities:** `fl_chart` (donut & weekly bar chart), `intl` (Rupiah & Indonesian dates), `file_picker` / `share_plus` (CSV & `.db` backup), `local_auth` (biometric/PIN lock), `in_app_purchase` (Pro unlock)

## 4. Visual Design Tokens (Material 3)
- **Seed Color:** `#00796B` (Deep Teal) via `ColorScheme.fromSeed` for both Light (`#F6FAF8` surface) and Dark (`#101413` surface, never pure `#000000`).
- **Semantic Colors:** Income `#1B6E47` (Light) / `#7AD7C6` (Dark) with `+` prefix and upward arrow; Expense `#BA1A1A` (Light) / `#FFB4AB` (Dark) with `−` prefix and downward arrow.
- **Typography & Shapes:** `Roboto` system font, `12dp` card radius, `16dp` summary card/FAB radius, `28dp` bottom sheet top radius, pill-shaped chips, minimum `48dp` touch targets (`56dp` for numpad keys).

## 5. Architecture & Folder Structure
Organize `lib/` cleanly by layer/feature:
- `lib/data/db/` — Drift tables (`books`, `wallets`, `categories`, `transactions`), DAOs (`observeBalances`, `observeSummary`, `observeExpenseByCategory`), bootstrap seeder.
- `lib/domain/` — `CyclePeriod` (handles 1–31 clamping on short months), `AmountCalculator` (safe expression parser), `SaveTransaction` (validates invariants), `FeatureGate` (Free/Pro limits).
- `lib/features/` — `onboarding/`, `home/`, `book_shelf/`, `add_transaction/`, `transactions/`, `reports/`, `wallets/`, `settings/`, `pro/`.

## 6. Verification Checklist (Run Before Finishing)
Write and pass unit tests in `test/` for:
1. `CyclePeriod`: payday on day `25` and day `31` clamping on February/short months, with zero gaps between consecutive periods.
2. `AmountCalculator`: operator precedence (`15000+5000*2 == 25000`), divide-by-zero returns `null`, malformed expressions return `null`.
3. `WalletBalance` & `PeriodSummary`: verify `TRANSFER` with `fee_amount` deducts `amount + fee` from source, adds `amount` to destination, and counts only `fee` (not principal) in period expenses.
4. Ensure `flutter analyze` and `flutter test` pass with zero errors.
