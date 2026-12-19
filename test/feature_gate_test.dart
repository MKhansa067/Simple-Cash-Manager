import 'package:flutter_test/flutter_test.dart';
import 'package:simple_cash_manager/domain/feature_gate.dart';

void main() {
  test('free user can create first two books only', () {
    expect(FeatureGate.canCreateBook(activeBookCount: 0, isPro: false), isTrue);
    expect(FeatureGate.canCreateBook(activeBookCount: 1, isPro: false), isTrue);
    expect(
        FeatureGate.canCreateBook(activeBookCount: 2, isPro: false), isFalse);
  });

  test('Pro user can create another book', () {
    expect(FeatureGate.canCreateBook(activeBookCount: 2, isPro: true), isTrue);
  });
}
