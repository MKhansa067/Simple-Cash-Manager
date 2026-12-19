import 'package:flutter_test/flutter_test.dart';
import 'package:simple_cash_manager/domain/cycle_period.dart';
import 'package:simple_cash_manager/domain/amount_calculator.dart';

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
}
