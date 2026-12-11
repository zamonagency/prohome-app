import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';

/// Stavka qaysi bank mahsulotidan olingani.
class RateReference {
  const RateReference({this.bank = '', this.product = '', this.checkedOn});

  static RateReference? parse(dynamic j) => j is! Map
      ? null
      : RateReference(
          bank: asString(j['bank']),
          product: asString(j['product']),
          checkedOn: j['checkedOn']?.toString(),
        );

  final String bank;
  final String product;
  final String? checkedOn;
}

class MortgageOptions {
  factory MortgageOptions.fromJson(Map<String, dynamic> j) {
    final range = j['termMonthsRange'];
    final presets = j['downPaymentPresets'];
    return MortgageOptions(
      rate: asDouble(j['annualInterestRate']),
      downPercent: asDouble(j['downPaymentPercent']) ?? 15,
      termMonths: asInt(j['termMonths']) ?? 240,
      maxTermMonths: (range is Map ? asInt(range['max']) : null) ?? 360,
      downPresets: presets is List && presets.isNotEmpty
          ? presets.map(asDouble).whereType<double>().toList()
          : const [10, 15, 20, 25, 30],
    );
  }
  const MortgageOptions({
    this.rate,
    this.downPercent = 15,
    this.termMonths = 240,
    this.maxTermMonths = 360,
    this.downPresets = const [10, 15, 20, 25, 30],
  });

  /// `null` — stavkani server o'zi tanlaydi.
  final double? rate;
  final double downPercent;
  final int termMonths;
  final int maxTermMonths;
  final List<double> downPresets;
}

class MortgagePayment {
  factory MortgagePayment.fromJson(Map<String, dynamic> j) => MortgagePayment(
    month: asInt(j['month']) ?? 0,
    principal: asDouble(j['principalPayment']) ?? 0,
    interest: asDouble(j['interestPayment']) ?? 0,
    payment: asDouble(j['payment']) ?? 0,
    remaining: asDouble(j['remainingBalance']) ?? 0,
  );
  const MortgagePayment({
    required this.month,
    required this.principal,
    required this.interest,
    required this.payment,
    required this.remaining,
  });
  final int month;
  final num principal;
  final num interest;
  final num payment;
  final num remaining;
}

/// Barcha summalar so'mda.
class MortgageResult {
  factory MortgageResult.fromJson(Map<String, dynamic> j) => MortgageResult(
    price: asDouble(j['propertyPrice']) ?? 0,
    downPayment: asDouble(j['downPayment']) ?? 0,
    principal: asDouble(j['principal']) ?? 0,
    rate: asDouble(j['annualInterestRate']) ?? 0,
    monthly: asDouble(j['monthlyPayment']) ?? 0,
    totalInterest: asDouble(j['totalInterest']) ?? 0,
    totalCost: asDouble(j['totalCost']) ?? 0,
    reference: RateReference.parse(j['rateReference']),
    schedule: (j['schedule'] is List ? j['schedule'] as List : const [])
        .whereType<Map>()
        .map((e) => MortgagePayment.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
  const MortgageResult({
    required this.price,
    required this.downPayment,
    required this.principal,
    required this.rate,
    required this.monthly,
    required this.totalInterest,
    required this.totalCost,
    this.reference,
    this.schedule = const [],
  });
  final num price;
  final num downPayment;
  final num principal;
  final double rate;
  final num monthly;
  final num totalInterest;
  final num totalCost;
  final RateReference? reference;
  final List<MortgagePayment> schedule;
}

class MortgageRepository {
  MortgageRepository(this._api);
  final ApiClient _api;

  Future<MortgageOptions> options() async => MortgageOptions.fromJson(
    unwrap(await _api.get('/mortgage/options', auth: false)),
  );

  /// [price] berilsa u e'lon narxidan ustun; [downAmount] esa foizdan ustun.
  Future<MortgageResult> calculate({
    int? listingId,
    num? price,
    num? downAmount,
    double? downPercent,
    required int termMonths,
    double? rate,
  }) async {
    final res = await _api.post(
      '/mortgage/calculate',
      auth: false,
      body: {
        if (price != null) 'propertyPrice': price else 'listingId': ?listingId,
        if (downAmount != null)
          'downPaymentAmount': downAmount
        else
          'downPaymentPercent': ?downPercent,
        'termMonths': termMonths,
        'annualInterestRate': ?rate,
      },
    );
    return MortgageResult.fromJson(unwrap(res));
  }
}

final mortgageRepositoryProvider = Provider<MortgageRepository>(
  (ref) => MortgageRepository(ref.watch(apiClientProvider)),
);

/// Standart qiymatlar yuklanmasa ham kalkulyator ishlayveradi.
final mortgageOptionsProvider = FutureProvider<MortgageOptions>((ref) async {
  try {
    return await ref.watch(mortgageRepositoryProvider).options();
  } catch (_) {
    return const MortgageOptions();
  }
});
