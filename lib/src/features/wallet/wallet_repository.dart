import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../core/security/play_integrity_service.dart';
import '../auth/auth_controller.dart';
import 'wallet_model.dart';

/// Ichki valyuta (coin) — hammasi login talab qiladi.
class WalletRepository {
  WalletRepository(this._api, this._integrity);
  final ApiClient _api;
  final PlayIntegrityService _integrity;

  /// Kunlik tashrif bonusi/streak ham shu chaqiruvda (kuniga bir marta) hisoblanadi.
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

  /// Hozircha to'lov tizimi ulanmagan — so'rov admin tasdiqlagach balansga tushadi.
  Future<void> requestTopUp(int amount, {String? note}) async {
    await _api.post(
      '/wallet/topup-request',
      body: {
        'amount': amount,
        if (note != null && note.isNotEmpty) 'note': note,
      },
    );
  }

  /// Narx admin tomonidan o'zgartiriladi — har doim serverdan so'raladi.
  Future<int> boostCost(int days) async {
    final res = await _api.get('/wallet/boost/cost', query: {'days': days});
    return asInt(unwrap(res)['cost']) ?? 0;
  }

  /// Muddat allaqachon bo'lsa, yangi kunlar unga QO'SHILADI. Qaytaradi: yangi tugash vaqti.
  Future<String?> boost(BoostTarget target, int entityId, int days) async {
    final body = {'entityType': target.api, 'entityId': entityId, 'days': days};
    // Play Integrity — backend hali tekshirmasa ham zararsiz: sozlanmagan
    // yoki tayyor bo'lmasa, sarlavha oddiygina yuborilmaydi (hech narsa
    // bloklanmaydi). AUDIT.md'da backend uchun kerakli qadamlar yozilgan.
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

/// Login bo'lmasa `null` — UI'da hamyon ko'rinmaydi. Login/logout'da o'zi yangilanadi.
final walletProvider = FutureProvider<Wallet?>((ref) async {
  if (!ref.watch(isAuthenticatedProvider)) return null;
  return ref.watch(walletRepositoryProvider).me();
});
