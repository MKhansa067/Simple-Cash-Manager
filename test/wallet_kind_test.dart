import 'package:flutter_test/flutter_test.dart';
import 'package:simple_cash_manager/domain/wallet_kind.dart';

void main() {
  test('wallet kind exposes Indonesian label and icon', () {
    expect(WalletKind.label('BANK'), 'Bank');
    expect(WalletKind.icon('EWALLET'), 'account_balance_wallet');
    expect(WalletKind.label('UNKNOWN'), 'Lainnya');
  });

  test('opening balance parser accepts zero and rejects invalid values', () {
    expect(WalletKind.parseOpeningBalance('0'), 0);
    expect(WalletKind.parseOpeningBalance('2500000'), 2500000);
    expect(WalletKind.parseOpeningBalance('-1'), isNull);
    expect(WalletKind.parseOpeningBalance('abc'), isNull);
  });
}
