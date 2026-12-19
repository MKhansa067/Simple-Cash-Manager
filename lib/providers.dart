import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/db/app_database.dart';
import 'data/db/transaction_with_category.dart';
import 'domain/feature_gate.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final activeBookIdProvider =
    StateNotifierProvider<ActiveBookNotifier, int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final initialId = prefs.getInt('active_book_id') ?? 1;
  return ActiveBookNotifier(prefs, initialId);
});

class ActiveBookNotifier extends StateNotifier<int> {
  final SharedPreferences _prefs;
  ActiveBookNotifier(this._prefs, int initialId) : super(initialId);

  Future<void> setActiveBook(int id) async {
    state = id;
    await _prefs.setInt('active_book_id', id);
  }
}

final activeBookProvider = StreamProvider<Book?>((ref) {
  final db = ref.watch(databaseProvider);
  final bookId = ref.watch(activeBookIdProvider);
  return db.watchBook(bookId);
});

final isProProvider = Provider<bool>((ref) {
  return ref.watch(sharedPreferencesProvider).getBool('pro_cached') ?? false;
});

final canCreateBookProvider = Provider<bool>((ref) {
  final books = ref.watch(booksProvider).valueOrNull ?? const <Book>[];
  return FeatureGate.canCreateBook(
    activeBookCount: books.length,
    isPro: ref.watch(isProProvider),
  );
});

final booksProvider = StreamProvider<List<Book>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchActiveBooks();
});

final walletsProvider = StreamProvider<List<Wallet>>((ref) {
  final db = ref.watch(databaseProvider);
  final bookId = ref.watch(activeBookIdProvider);
  return db.watchWallets(bookId);
});

final categoriesProvider =
    StreamProvider.family<List<Category>, String?>((ref, type) {
  final db = ref.watch(databaseProvider);
  final bookId = ref.watch(activeBookIdProvider);
  return db.watchCategories(bookId, type: type);
});

final transactionsProvider =
    StreamProvider<List<TransactionWithCategory>>((ref) {
  final db = ref.watch(databaseProvider);
  final bookId = ref.watch(activeBookIdProvider);
  return db.watchTransactionsWithCategory(bookId);
});

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final modeStr = prefs.getString('theme_mode') ?? 'system';
  ThemeMode mode = ThemeMode.system;
  if (modeStr == 'light') mode = ThemeMode.light;
  if (modeStr == 'dark') mode = ThemeMode.dark;
  return ThemeModeNotifier(prefs, mode);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;
  ThemeModeNotifier(this._prefs, ThemeMode mode) : super(mode);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    String str = 'system';
    if (mode == ThemeMode.light) str = 'light';
    if (mode == ThemeMode.dark) str = 'dark';
    await _prefs.setString('theme_mode', str);
  }
}
