import 'package:drift/drift.dart';
import 'tables.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()(); // INCOME, EXPENSE, TRANSFER
  IntColumn get walletId => integer().references(Wallets, #id, onDelete: KeyAction.restrict)();
  
  IntColumn get toWalletId => integer().nullable().references(Wallets, #id, onDelete: KeyAction.restrict)();
  
  IntColumn get categoryId => integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get amount => integer()(); // > 0
  IntColumn get feeAmount => integer().withDefault(const Constant(0))(); // >= 0
  TextColumn get note => text()();
  IntColumn get occurredAt => integer()(); // epoch ms
  TextColumn get source => text().withDefault(const Constant('MANUAL'))(); // MANUAL, OCR, NOTIFICATION, RECURRING
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
