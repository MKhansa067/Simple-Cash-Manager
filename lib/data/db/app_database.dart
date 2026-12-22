import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';
import 'transaction_with_category.dart';

part 'app_database.g.dart';

@DriftDatabase(
    tables: [Books, Wallets, Categories, Transactions, DraftTransactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedDefaultData();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(wallets, wallets.providerName);
          }
        },
      );

  Future<void> _seedDefaultData() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final bookId = await into(books).insert(
      BooksCompanion.insert(
        name: 'Keuangan Pribadi',
        colorArgb: 0xFF00796B,
        iconKey: 'wallet',
        template: 'PERSONAL',
        cycleStartDay: const Value(1),
        createdAt: now,
      ),
    );

    await into(wallets).insert(
      WalletsCompanion.insert(
        bookId: bookId,
        name: 'Tunai',
        kind: 'CASH',
        initialBalance: const Value(0),
      ),
    );

    // Seed default categories
    final defaultCategories = [
      ('Gaji', 'INCOME', 0xFF1B6E47, 'work'),
      ('Bonus', 'INCOME', 0xFF4CAF50, 'card'),
      ('Makanan', 'EXPENSE', 0xFFFF9800, 'restaurant'), // Orange / Kuning
      ('Transportasi', 'EXPENSE', 0xFF2196F3, 'directions_car'), // Biru
      ('Belanja', 'EXPENSE', 0xFF9C27B0, 'shopping_cart'), // Ungu
      ('Tagihan', 'EXPENSE', 0xFFE91E63, 'receipt'), // Pink / Merah
    ];

    for (var cat in defaultCategories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          bookId: bookId,
          name: cat.$1,
          type: cat.$2,
          colorArgb: cat.$3,
          iconKey: cat.$4,
        ),
      );
    }
  }

  Future<int> getActiveBookCount() async {
    final query = select(books)..where((t) => t.isArchived.equals(false));
    final result = await query.get();
    return result.length;
  }

  Future<int> getActiveWalletCount(int bookId) async {
    final query = select(wallets)
      ..where((t) => t.bookId.equals(bookId) & t.isArchived.equals(false));
    final result = await query.get();
    return result.length;
  }

  Stream<List<Book>> watchActiveBooks() {
    return (select(books)..where((t) => t.isArchived.equals(false))).watch();
  }

  Stream<Book?> watchBook(int bookId) {
    return (select(books)..where((t) => t.id.equals(bookId)))
        .watchSingleOrNull();
  }

  Stream<List<Wallet>> watchWallets(int bookId) {
    return (select(wallets)
          ..where((t) => t.bookId.equals(bookId) & t.isArchived.equals(false)))
        .watch();
  }

  Stream<List<Category>> watchCategories(int bookId, {String? type}) {
    final query = select(categories)
      ..where((t) => t.bookId.equals(bookId) & t.isArchived.equals(false));
    if (type != null) {
      query.where((t) => t.type.equals(type));
    }
    return query.watch();
  }

  Stream<List<TransactionWithCategory>> watchTransactionsWithCategory(
      int bookId,
      {int? startTime,
      int? endTime,
      String? search,
      String? typeFilter,
      int? walletId}) {
    final query = select(transactions).join([
      leftOuterJoin(
          categories, categories.id.equalsExp(transactions.categoryId)),
    ])
      ..where(transactions.bookId.equals(bookId));

    if (startTime != null) {
      query.where(transactions.occurredAt.isBiggerOrEqualValue(startTime));
    }
    if (endTime != null) {
      query.where(transactions.occurredAt.isSmallerOrEqualValue(endTime));
    }
    if (search != null && search.isNotEmpty) {
      query.where(transactions.note.like('%$search%'));
    }
    if (typeFilter != null && typeFilter != 'ALL') {
      query.where(transactions.type.equals(typeFilter));
    }
    if (walletId != null) {
      query.where(transactions.walletId.equals(walletId) |
          transactions.toWalletId.equals(walletId));
    }

    query.orderBy([
      OrderingTerm(expression: transactions.occurredAt, mode: OrderingMode.desc)
    ]);

    return query.watch().asyncMap((rows) async {
      return rows.map((row) {
        return TransactionWithCategory(
          transaction: row.readTable(transactions),
          category: row.readTableOrNull(categories),
        );
      }).toList();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'CashManager.db'));
    return NativeDatabase(file);
  });
}
