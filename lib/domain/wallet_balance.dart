class WalletBalanceEntry {
  final String type;
  final int walletId;
  final int? toWalletId;
  final int amount;
  final int feeAmount;

  const WalletBalanceEntry({
    required this.type,
    required this.walletId,
    this.toWalletId,
    required this.amount,
    required this.feeAmount,
  });
}

Map<int, int> calculateWalletBalances({
  required Map<int, int> initialBalances,
  required Iterable<WalletBalanceEntry> transactions,
}) {
  final balances = Map<int, int>.from(initialBalances);

  for (final transaction in transactions) {
    switch (transaction.type) {
      case 'INCOME':
        balances[transaction.walletId] =
            (balances[transaction.walletId] ?? 0) + transaction.amount;
      case 'EXPENSE':
        balances[transaction.walletId] = (balances[transaction.walletId] ?? 0) -
            transaction.amount -
            transaction.feeAmount;
      case 'TRANSFER':
        balances[transaction.walletId] = (balances[transaction.walletId] ?? 0) -
            transaction.amount -
            transaction.feeAmount;
        final destinationId = transaction.toWalletId;
        if (destinationId != null) {
          balances[destinationId] =
              (balances[destinationId] ?? 0) + transaction.amount;
        }
    }
  }

  return balances;
}
