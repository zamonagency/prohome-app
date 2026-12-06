import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings_controller.dart';
import '../../core/providers.dart';
import '../../core/utils/error_reporter.dart';

enum FavKind { estate, master, job }

extension FavKindX on FavKind {
  String get key => name;
  String get likePath => switch (this) {
    FavKind.estate => '/real-estates',
    FavKind.master => '/masters',
    FavKind.job => '/jobs',
  };
}

class FavoritesController extends StateNotifier<Set<String>> {
  FavoritesController(this._ref) : super({}) {
    _load();
  }

  final Ref _ref;
  static const _kKey = 'ph_favorites';

  SharedPreferences get _prefs => _ref.read(sharedPrefsProvider);

  void _load() {
    state = (_prefs.getStringList(_kKey) ?? const []).toSet();
    Future.microtask(pullFromServer);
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
      await _setLocal(previous);
      return !added;
    }
  }

  bool? _likedFlag(dynamic res) {
    if (res is! Map) return null;
    for (final key in const ['liked', 'isLiked', 'favorited', 'isFavorite']) {
      final v = res[key];
      if (v is bool) return v;
    }
    return null;
  }

  /// Serverdagi saqlanganlarni (`GET /favorites`) lokal ro'yxatga qo'shadi.
  /// Aks holda qayta o'rnatilgan yoki boshqa telefondagi ilovada
  /// saqlanganlar bo'sh ko'rinadi.
  Future<void> pullFromServer() async {
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access == null || access.isEmpty) return;
    try {
      final res = await _ref.read(apiClientProvider).get('/favorites');
      final remote = parseServerFavorites(res);
      if (remote.isEmpty || remote.every(state.contains)) return;
      await _setLocal({...state, ...remote});
    } catch (_) {
      // Tarmoq xatosi — lokal ro'yxat bilan davom etamiz.
    }
  }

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
      } catch (e, st) {
        reportError(e, st, 'favorites.syncGuest');
      }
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

/// `GET /favorites` javobini `estate:1`, `master:2`, `job:3` kalitlariga
/// aylantiradi.
Set<String> parseServerFavorites(dynamic res) {
  if (res is! Map) return const {};
  final data = res['data'] is Map ? res['data'] as Map : res;
  final out = <String>{};
  void add(String field, FavKind kind) {
    final list = data[field];
    if (list is! List) return;
    for (final e in list) {
      final id = e is Map ? int.tryParse('${e['id']}') : null;
      if (id != null && id > 0) out.add('${kind.key}:$id');
    }
  }

  add('realEstates', FavKind.estate);
  add('masters', FavKind.master);
  add('jobs', FavKind.job);
  return out;
}

final favoritesProvider =
    StateNotifierProvider<FavoritesController, Set<String>>(
      FavoritesController.new,
    );
