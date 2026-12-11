import '../../common/models/paginated.dart';

class Wallet {
  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
    balance: asInt(j['balance']) ?? 0,
    voucherBalance: asInt(j['voucherBalance']) ?? 0,
    currencyName: asString(j['currencyName'], 'Coin'),
    currentStreak: asInt(j['currentStreak']) ?? 0,
    longestStreak: asInt(j['longestStreak']) ?? 0,
    referralCode: asString(j['referralCode']),
    coinPriceUzs: asDouble(j['coinPriceUzs']),
    recent:
        (j['recentTransactions'] is List
                ? j['recentTransactions'] as List
                : const [])
            .whereType<Map>()
            .map((e) => WalletTx.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
  );
  const Wallet({
    this.balance = 0,
    this.voucherBalance = 0,
    this.currencyName = 'Coin',
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.referralCode = '',
    this.coinPriceUzs,
    this.recent = const [],
  });

  final int balance;

  /// Ro'yxatdan o'tish vaucheri qoldig'i (server hali bermasa — 0).
  final int voucherBalance;

  final String currencyName;
  final int currentStreak;
  final int longestStreak;
  final String referralCode;
  final double? coinPriceUzs;
  final List<WalletTx> recent;
}

/// Mening taklif kodim bilan ro'yxatdan o'tgan foydalanuvchi.
class Referral {
  factory Referral.fromJson(Map<String, dynamic> j) => Referral(
    userId: asInt(j['userId']) ?? 0,
    firstName: asString(j['firstName']).trim(),
    joinedAt: j['joinedAt']?.toString(),
  );
  const Referral({required this.userId, this.firstName = '', this.joinedAt});

  final int userId;
  final String firstName;
  final String? joinedAt;
}

enum WalletTxType { signup, referral, daily, topup, boost, admin, other }

class WalletTx {
  factory WalletTx.fromJson(Map<String, dynamic> j) => WalletTx(
    id: asInt(j['id']) ?? 0,
    type: _type(j['type']?.toString()),
    amount: asInt(j['amount']) ?? 0,
    balanceAfter: asInt(j['balanceAfter']) ?? 0,
    description: j['description']?.toString(),
    createdAt: j['createdAt']?.toString(),
  );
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
}

enum BoostTarget { realEstate, job, master }

extension BoostTargetX on BoostTarget {
  String get api => switch (this) {
    BoostTarget.realEstate => 'REAL_ESTATE',
    BoostTarget.job => 'JOB',
    BoostTarget.master => 'MASTER',
  };
}

/// Server valyuta nomini inglizcha "Coin" deb beradi — ilova tilida
/// ko'rsatamiz (uz: "tanga").
String walletCurrencyLabel(String serverName, String Function(String) s) =>
    (serverName.trim().isEmpty || serverName.trim().toLowerCase() == 'coin')
    ? s('wallet.coin_name')
    : serverName;
