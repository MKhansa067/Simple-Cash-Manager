import 'package:drift/drift.dart';

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get colorArgb => integer()();
  TextColumn get iconKey => text()();
  TextColumn get template => text()(); // PERSONAL, BUSINESS, SAVINGS, CUSTOM
  IntColumn get cycleStartDay => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
}

class Wallets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get kind => text()(); // CASH, BANK, EWALLET, CREDIT, OTHER
  TextColumn get providerName => text().withDefault(const Constant(''))();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get type => text()(); // INCOME, EXPENSE
  TextColumn get iconKey => text()();
  IntColumn get colorArgb => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId =>
      integer().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()(); // INCOME, EXPENSE, TRANSFER
  IntColumn get walletId =>
      integer().references(Wallets, #id, onDelete: KeyAction.restrict)();
  IntColumn get toWalletId => integer()
      .nullable()
      .references(Wallets, #id, onDelete: KeyAction.restrict)();
  IntColumn get categoryId => integer()
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  IntColumn get amount => integer()(); // > 0
  IntColumn get feeAmount => integer().withDefault(const Constant(0))(); // >= 0
  TextColumn get note => text()();
  IntColumn get occurredAt => integer()(); // epoch ms
  TextColumn get source => text().withDefault(
      const Constant('MANUAL'))(); // MANUAL, OCR, NOTIFICATION, RECURRING
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

class DraftTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get packageName => text()();
  TextColumn get rawTitle => text()();
  TextColumn get rawText => text()();
  TextColumn get parsedType => text()();
  IntColumn get parsedAmount => integer()();
  TextColumn get parsedNote => text()();
  IntColumn get suggestedWalletId => integer().nullable()();
  IntColumn get postedAt => integer()();
  TextColumn get fingerprint => text().unique()();
  TextColumn get status => text().withDefault(
      const Constant('PENDING'))(); // PENDING, CONFIRMED, DISMISSED
}
