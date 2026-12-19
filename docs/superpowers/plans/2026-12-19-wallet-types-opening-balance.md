# Wallet Types and Opening Balance Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Tambah dompet mendukung jenis tetap, provider, dan saldo awal tanpa merusak data wallet lama.

**Architecture:** Reuse existing Drift `Wallets` table and `WalletsScreen`. Add nullable `providerName`, migrate schema from 1 to 2, centralize kind labels/icons/parsing in a small domain helper, then wire add/edit forms and display metadata.

**Tech Stack:** Flutter, Dart, Riverpod, Drift, SQLite, Flutter test.

**Spec:** `docs/superpowers/specs/2026-12-19-wallet-types-opening-balance-design.md`

## Global Constraints

- Keep wallet kinds `CASH`, `BANK`, `EWALLET`, `CREDIT`, `OTHER`.
- Keep `initialBalance` as integer and reject negative form input.
- Preserve existing wallets during migration.
- Do not change transaction behavior.
- Commit every completed iteration.

## Review Focus

- Existing database migration preserves old wallet rows and defaults provider to empty.
- Invalid and negative opening balances cannot be saved.
- Provider field visibility follows wallet kind.
- Existing transaction-derived balance remains unchanged.
- Edit form does not overwrite opening balance for wallets with transactions.

---

### Task 1: Wallet domain mapping and migration

**Files:**
- Create: `lib/domain/wallet_kind.dart`
- Modify: `lib/data/db/tables.dart`
- Modify: `lib/data/db/app_database.dart`
- Test: `test/wallet_kind_test.dart`

- [ ] Write failing tests for kind labels, icon names, and opening-balance parsing.
- [ ] Run focused test and verify expected failure.
- [ ] Implement minimal `WalletKind` mapping and parser.
- [ ] Add nullable/default-empty `providerName`, schema version 2, and migration.
- [ ] Regenerate Drift code.
- [ ] Run focused test and full Flutter tests.
- [ ] Commit: `feat(wallet): add wallet type and provider data`.

### Task 2: Add wallet form

**Files:**
- Modify: `lib/features/wallets/wallets_screen.dart`

- [ ] Add state for kind, provider, and opening balance.
- [ ] Show kind selector and provider field for non-CASH kinds.
- [ ] Validate name and non-negative integer balance.
- [ ] Insert selected kind, provider, and opening balance.
- [ ] Format and run focused/full tests.
- [ ] Commit: `feat(wallet): add wallet type and opening balance form`.

### Task 3: Edit and display metadata

**Files:**
- Modify: `lib/features/wallets/wallets_screen.dart`
- Test: `test/wallet_kind_test.dart` if needed

- [ ] Show translated kind, provider, and kind icon.
- [ ] Edit name/kind/provider.
- [ ] Preserve opening balance when wallet has transactions; allow it only when none exist.
- [ ] Format, test, and scoped analyze.
- [ ] Commit: `refactor(wallet): show wallet metadata and type icons`.

### Task 4: Final verification

- [ ] Run `flutter test`.
- [ ] Run scoped `flutter analyze`.
- [ ] Run `flutter build appbundle --release`.
- [ ] Inspect Git status and commit history.
- [ ] Report remaining pre-existing diagnostics separately.
