import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/features/wallet/wallet_model.dart';

void main() {
  group('Wallet and WalletTx tests', () {
    test('Wallet.fromJson parses correctly', () {
      final json = {
        'balance': 500,
        'currencyName': 'Coin',
        'currentStreak': 5,
        'longestStreak': 12,
        'referralCode': 'REF123',
        'recentTransactions': [
          {
            'id': 1,
            'type': 'DAILY_CHECKIN',
            'amount': 10,
            'balanceAfter': 500,
            'description': 'Daily bonus',
          },
          {
            'id': 2,
            'type': 'BOOST_PURCHASE',
            'amount': -50,
            'balanceAfter': 450,
            'description': 'Boost listing',
          },
        ],
      };

      final wallet = Wallet.fromJson(json);

      expect(wallet.balance, 500);
      expect(wallet.currencyName, 'Coin');
      expect(wallet.currentStreak, 5);
      expect(wallet.longestStreak, 12);
      expect(wallet.referralCode, 'REF123');
      expect(wallet.recent.length, 2);

      final creditTx = wallet.recent[0];
      expect(creditTx.isCredit, isTrue);
      expect(creditTx.type, WalletTxType.daily);

      final debitTx = wallet.recent[1];
      expect(debitTx.isCredit, isFalse);
      expect(debitTx.type, WalletTxType.boost);
    });
  });
}
