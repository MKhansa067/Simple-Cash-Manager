class WalletKind {
  static const values = ['CASH', 'BANK', 'EWALLET', 'CREDIT', 'OTHER'];

  static String label(String kind) {
    switch (kind) {
      case 'CASH':
        return 'Tunai';
      case 'BANK':
        return 'Bank';
      case 'EWALLET':
        return 'E-Wallet';
      case 'CREDIT':
        return 'Kartu Kredit';
      default:
        return 'Lainnya';
    }
  }

  static String icon(String kind) {
    switch (kind) {
      case 'CASH':
        return 'payments';
      case 'BANK':
        return 'account_balance';
      case 'EWALLET':
        return 'account_balance_wallet';
      case 'CREDIT':
        return 'credit_card';
      default:
        return 'wallet';
    }
  }

  static int? parseOpeningBalance(String value) {
    final parsed = int.tryParse(value.trim());
    return parsed != null && parsed >= 0 ? parsed : null;
  }
}
