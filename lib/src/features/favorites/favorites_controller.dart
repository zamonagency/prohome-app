import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings_controller.dart';
import '../../core/providers.dart';

enum FavKind { estate, master, job }

extension FavKindX on FavKind {
  String get key => name;
  String get likePath => switch (this) {
    FavKind.estate => '/real-estates',
    FavKind.master => '/masters',
    FavKind.job => '/jobs',
  };
}

/// Saqlanganlar lokal (offlayn ham ishlaydi). Login bo'lsa server "like" ham yuboriladi.
class FavoritesController extends StateNotifier<Set<String>> {
  FavoritesController(this._ref) : super({}) {
    _load();
  }

  final Ref _ref;
  static const _kKey = 'ph_favorites';

  SharedPreferences get _prefs => _ref.read(sharedPrefsProvider);

  void _load() {
    state = (_prefs.getStringList(_kKey) ?? const []).toSet();
  }

  String _id(FavKind kind, int id) => '${kind.key}:$id';

  bool contains(FavKind kind, int id) => state.contains(_id(kind, id));

  Future<bool> toggle(FavKind kind, int id) async {
    final k = _id(kind, id);
    final previous = state;
    final next = {...state};
    final added = !next.contains(k);
    if (added) {
      next.add(k);
    } else {
      next.remove(k);
    }
    await _setLocal(next);

    // Serverga faqat login qilingan bo'lsa yuboramiz (mehmon uchun so'rov
    // 401 bo'lib, lokal sevimlini noto'g'ri qaytarardi).
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access == null || access.isEmpty) return added;

    try {
      final api = _ref.read(apiClientProvider);
      if (kind == FavKind.estate) {
        if (added) {
          await api.post('/real-estates/$id/favorite');
        } else {
          await api.delete('/real-estates/$id/favorite');
        }
        return added;
      }
      // Usta/ish `/like` — serverda faqat TOGGLE (spec: "bosish/olib tashlash",
      // alohida unlike yo'q). Javobda holat bo'lsa, lokalni serverga moslaymiz.
      final res = await api.post('${kind.likePath}/$id/like');
      final serverLiked = _likedFlag(res);
      if (serverLiked != null && serverLiked != added) {
        final corrected = {...state};
        if (serverLiked) {
          corrected.add(k);
        } else {
          corrected.remove(k);
        }
        await _setLocal(corrected);
        return serverLiked;
      }
      return added;
    } catch (_) {
      // Server o'zgarmadi — lokal o'zgarishni qaytaramiz, shunda ikkisi mos qoladi.
      await _setLocal(previous);
      return !added;
    }
  }

  /// `/like` javobidagi serverning holati (agar u qaytarilsa). Bo'lmasa `null`.
  bool? _likedFlag(dynamic res) {
    if (res is! Map) return null;
    for (final key in const ['liked', 'isLiked', 'favorited', 'isFavorite']) {
      final v = res[key];
      if (v is bool) return v;
    }
    return null;
  }

  /// Login qilmasdan oldin lokal saqlangan e'lonlarni serverga yuboradi.
  /// `POST /real-estates/{id}/favorite` idempotent (spec), shuning uchun
  /// takror yuborish xavfsiz. Usta/ish uchun toggle bo'lgani sababli bu yerda
  /// yuborilmaydi (server holatini bilmasdan qayta bosish teskari natija beradi).
  Future<void> syncLocalEstatesToServer() async {
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access == null || access.isEmpty) return;
    final api = _ref.read(apiClientProvider);
    final prefix = '${FavKind.estate.key}:';
    for (final entry in state.where((e) => e.startsWith(prefix))) {
      final id = int.tryParse(entry.substring(prefix.length));
      if (id == null) continue;
      try {
        await api.post('/real-estates/$id/favorite');
      } catch (_) {}
    }
  }

  Future<void> _setLocal(Set<String> value) async {
    state = value;
    await _prefs.setStringList(_kKey, value.toList());
  }

  List<int> idsOf(FavKind kind) => state
      .where((e) => e.startsWith('${kind.key}:'))
      .map((e) => int.tryParse(e.split(':').last) ?? 0)
      .where((e) => e != 0)
      .toList();
}

final favoritesProvider =
    StateNotifierProvider<FavoritesController, Set<String>>(
      (ref) => FavoritesController(ref),
    );
