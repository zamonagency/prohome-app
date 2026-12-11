import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../core/security/play_integrity_service.dart';
import '../auth/auth_controller.dart';
import 'wallet_model.dart';

class WalletRepository {
  WalletRepository(this._api, this._integrity);
  final ApiClient _api;
  final PlayIntegrityService _integrity;

  Future<Wallet> me() async =>
      Wallet.fromJson(unwrap(await _api.get('/wallet/me')));

  Future<Paginated<WalletTx>> transactions({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _api.get(
      '/wallet/transactions',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, WalletTx.fromJson);
  }

  Future<Paginated<Referral>> referrals({int page = 1, int limit = 20}) async {
    final res = await _api.get(
      '/wallet/referrals',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, Referral.fromJson);
  }

  Future<void> requestTopUp(int amount, {String? note}) async {
    await _api.post(
      '/wallet/topup-request',
      body: {
        'amount': amount,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
  }

  Future<int> boostCost(int days) async {
    final res = await _api.get('/wallet/boost/cost', query: {'days': days});
    return asInt(unwrap(res)['cost']) ?? 0;
  }

  Future<String?> boost(BoostTarget target, int entityId, int days) async {
    final body = {'entityType': target.api, 'entityId': entityId, 'days': days};
    final integrityToken = await _integrity.requestToken(body);
    final res = await _api.post(
      '/wallet/boost',
      body: body,
      headers: integrityToken == null
          ? null
          : {'X-Play-Integrity-Token': integrityToken},
    );
    return unwrap(res)['boostedUntil']?.toString();
  }
}

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(
    ref.watch(apiClientProvider),
    ref.watch(playIntegrityServiceProvider),
  ),
);

final walletProvider = FutureProvider<Wallet?>((ref) async {
  if (!ref.watch(isAuthenticatedProvider)) return null;
  return ref.watch(walletRepositoryProvider).me();
});
