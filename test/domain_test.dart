import 'package:flutter_test/flutter_test.dart';
import 'package:simple_cash_manager/domain/cycle_period.dart';
import 'package:simple_cash_manager/domain/amount_calculator.dart';
import 'package:simple_cash_manager/domain/wallet_balance.dart';

void main() {
  group('CyclePeriod Tests', () {
    test('Cycle start day 25 regular month', () {
      final period = CyclePeriod.forDate(DateTime(2026, 12, 10), 25);
      expect(period.start.day, 25);
      expect(period.start.month, 11);
      expect(period.endExclusive.day, 25);
      expect(period.endExclusive.month, 12);
    });

    test('Cycle start day 31 short month clamping', () {
      final period = CyclePeriod.forDate(DateTime(2026, 3, 5), 31);
      expect(period.start.day, 28); // Feb 2026 has 28 days
      expect(period.start.month, 2);
    });
  });

  group('AmountCalculator Tests', () {
    test('Basic arithmetic precedence', () {
      expect(AmountCalculator.eval('15000+5000*2'), 25000);
    });

    test('Division by zero returns null', () {
      expect(AmountCalculator.eval('1000/0'), isNull);
    });

    test('Malformed expression returns null', () {
      expect(AmountCalculator.eval('1000++'), isNull);
    });
  });

  group('Wallet balance tests', () {
    test('income updates wallet balance', () {
      final balances = calculateWalletBalances(
        initialBalances: {1: 0},
        transactions: [
          const WalletBalanceEntry(
            type: 'INCOME',
            walletId: 1,
            amount: 50000,
            feeAmount: 0,
          ),
        ],
      );

      expect(balances[1], 50000);
    });

    test('expense fee reduces source wallet', () {
      final balances = calculateWalletBalances(
        initialBalances: {1: 100000},
        transactions: [
          const WalletBalanceEntry(
            type: 'EXPENSE',
            walletId: 1,
            amount: 20000,
            feeAmount: 2500,
          ),
        ],
      );

      expect(balances[1], 77500);
    });

    test('transfer moves principal and charges fee only at source', () {
      final balances = calculateWalletBalances(
        initialBalances: {1: 100000, 2: 0},
        transactions: [
          const WalletBalanceEntry(
            type: 'TRANSFER',
            walletId: 1,
            toWalletId: 2,
            amount: 30000,
            feeAmount: 2500,
          ),
        ],
      );

      expect(balances[1], 67500);
      expect(balances[2], 30000);
    });
  });
}
