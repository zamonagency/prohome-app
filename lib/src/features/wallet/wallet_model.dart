import '../../common/models/paginated.dart';

/// `GET /wallet/me` — balans, ketma-ket kirish (streak) va taklif kodi.
class Wallet {
  const Wallet({
    this.balance = 0,
    this.currencyName = 'Coin',
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.referralCode = '',
    this.recent = const [],
  });

  final int balance;

  /// Valyuta nomini admin o'zgartirishi mumkin — hech qayerda hardcode qilinmaydi.
  final String currencyName;
  final int currentStreak;
  final int longestStreak;
  final String referralCode;
  final List<WalletTx> recent;

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
    balance: asInt(j['balance']) ?? 0,
    currencyName: asString(j['currencyName'], 'Coin'),
    currentStreak: asInt(j['currentStreak']) ?? 0,
    longestStreak: asInt(j['longestStreak']) ?? 0,
    referralCode: asString(j['referralCode']),
    recent:
        (j['recentTransactions'] is List
                ? j['recentTransactions'] as List
                : const [])
            .whereType<Map>()
            .map((e) => WalletTx.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
  );
}

/// Tranzaksiya turi — `amount` musbat bo'lsa kirim, manfiy bo'lsa chiqim.
enum WalletTxType { signup, referral, daily, topup, boost, admin, other }

class WalletTx {
  const WalletTx({
    required this.id,
    required this.type,
    required this.amount,
    this.balanceAfter = 0,
    this.description,
    this.createdAt,
  });

  final int id;
  final WalletTxType type;
  final int amount;
  final int balanceAfter;
  final String? description;
  final String? createdAt;

  bool get isCredit => amount >= 0;

  static WalletTxType _type(String? v) => switch (v) {
    'SIGNUP_BONUS' => WalletTxType.signup,
    'REFERRAL_BONUS' => WalletTxType.referral,
    'DAILY_CHECKIN' => WalletTxType.daily,
    'TOPUP' => WalletTxType.topup,
    'BOOST_PURCHASE' => WalletTxType.boost,
    'ADMIN_ADJUSTMENT' => WalletTxType.admin,
    _ => WalletTxType.other,
  };

  factory WalletTx.fromJson(Map<String, dynamic> j) => WalletTx(
    id: asInt(j['id']) ?? 0,
    type: _type(j['type']?.toString()),
    amount: asInt(j['amount']) ?? 0,
    balanceAfter: asInt(j['balanceAfter']) ?? 0,
    description: j['description']?.toString(),
    createdAt: j['createdAt']?.toString(),
  );
}

/// Coin bilan tepaga chiqarish mumkin bo'lgan kontent turlari (backend enum).
enum BoostTarget { realEstate, job, master }

extension BoostTargetX on BoostTarget {
  String get api => switch (this) {
    BoostTarget.realEstate => 'REAL_ESTATE',
    BoostTarget.job => 'JOB',
    BoostTarget.master => 'MASTER',
  };
}
