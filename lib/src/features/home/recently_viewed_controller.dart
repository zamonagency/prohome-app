import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings_controller.dart';
import '../../common/models/paginated.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../masters/master_model.dart';
import '../newbuilds/newbuild_model.dart';
import '../newbuilds/newbuild_repository.dart';
import '../realestate/real_estate_model.dart';
import '../realestate/real_estate_repository.dart';

enum RecentKind { estate, master, project, room }

class RecentEntry {
  factory RecentEntry.fromJson(Map<String, dynamic> j) => RecentEntry(
    kind: RecentKind.values.asNameMap()[j['kind']] ?? RecentKind.estate,
    id: (j['id'] as num?)?.toInt() ?? 0,
    title: (j['title'] ?? '').toString(),
    subtitle: (j['subtitle'] ?? '').toString(),
    image: (j['image'] ?? '').toString(),
    viewedAt: (j['viewedAt'] as num?)?.toInt() ?? 0,
  );

  factory RecentEntry.estate(RealEstate item, {int viewedAt = 0}) =>
      RecentEntry(
        kind: RecentKind.estate,
        id: item.id,
        title: item.title,
        subtitle: item.locationName,
        image: item.cover,
        viewedAt: viewedAt,
      );

  factory RecentEntry.project(B2CProject item, {int viewedAt = 0}) =>
      RecentEntry(
        kind: RecentKind.project,
        id: item.id,
        title: item.name,
        subtitle: formatPlace(item.address),
        image: item.cover,
        viewedAt: viewedAt,
      );

  factory RecentEntry.room(B2CRoom item, {int viewedAt = 0}) => RecentEntry(
    kind: RecentKind.room,
    id: item.id,
    title: [
      item.projectName,
      if (item.roomNumber > 0) '№ ${item.roomNumber}',
    ].where((e) => e.isNotEmpty).join(' · '),
    subtitle: formatPlace(item.projectAddress),
    image: item.cover,
    viewedAt: viewedAt,
  );

  const RecentEntry({
    required this.kind,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    this.viewedAt = 0,
  });

  final RecentKind kind;
  final int id;
  final String title;
  final String subtitle;
  final String image;

  /// Ko'rilgan vaqt (epoch ms); eski versiya yozuvlarida 0.
  final int viewedAt;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'image': image,
    'viewedAt': viewedAt,
  };

  String get key => '${kind.name}:$id';
}

/// Serverdagi ko'rish tarixi yozuvi — faqat tur, id va vaqt.
typedef RecentRef = ({RecentKind kind, int id, int viewedAt});

/// `GET /real-estates/view-history` va `GET /b2b/me/view-history` javoblari.
List<RecentRef> parseViewHistory(dynamic res) {
  final list = res is Map ? res['data'] : null;
  if (list is! List) return const [];
  final out = <RecentRef>[];
  for (final e in list.whereType<Map>()) {
    final estateId = asInt(e['propertyId']);
    final kind = estateId != null
        ? RecentKind.estate
        : switch (e['entity']) {
            'PROJECT' => RecentKind.project,
            'ROOM' => RecentKind.room,
            _ => null,
          };
    final id = estateId ?? asInt(e['entityId']) ?? 0;
    if (kind == null || id <= 0) continue;
    final at = DateTime.tryParse('${e['viewedAt'] ?? e['updatedAt']}');
    out.add((kind: kind, id: id, viewedAt: at?.millisecondsSinceEpoch ?? 0));
  }
  return out;
}

class RecentlyViewedController extends StateNotifier<List<RecentEntry>> {
  RecentlyViewedController(this._ref) : super(const []) {
    _load();
    Future.microtask(pullFromServer);
  }

  final Ref _ref;
  static const storageKey = 'ph_recently_viewed';
  static const _max = 20;

  SharedPreferences get _prefs => _ref.read(sharedPrefsProvider);

  void _load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => RecentEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      state = list;
    } catch (_) {}
  }

  Future<void> _persist() async {
    await _prefs.setString(
      storageKey,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _track(RecentEntry entry) async {
    state = [
      entry,
      ...state.where((e) => e.key != entry.key),
    ].take(_max).toList();
    await _persist();
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Future<void> trackEstate(RealEstate item) =>
      _track(RecentEntry.estate(item, viewedAt: _now));

  Future<void> trackProject(B2CProject item) =>
      _track(RecentEntry.project(item, viewedAt: _now));

  Future<void> trackRoom(B2CRoom item) =>
      _track(RecentEntry.room(item, viewedAt: _now));

  Future<void> trackMaster(Master item) => _track(
    RecentEntry(
      kind: RecentKind.master,
      id: item.id,
      title: item.name,
      subtitle: item.primarySkill,
      image: item.hasAvatar ? item.avatar : item.defaultAvatarAsset,
      viewedAt: _now,
    ),
  );

  /// Hisobdagi ko'rish tarixini lokal ro'yxatga qo'shadi — qayta o'rnatilgan
  /// yoki boshqa telefondagi ilovada ham "Oxirgi ko'rilganlar" chiqadi.
  /// Server faqat id beradi, shuning uchun lokalda yo'qlari yuklab olinadi.
  Future<void> pullFromServer() async {
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access == null || access.isEmpty || !mounted) return;
    final pages = await Future.wait([
      _history('/real-estates/view-history'),
      _history('/b2b/me/view-history'),
    ]);
    final refs = pages.expand((e) => e).toList()
      ..sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
    if (!mounted) return;
    final known = {for (final e in state) e.key};
    final missing = refs
        .take(_max)
        .where((r) => !known.contains('${r.kind.name}:${r.id}'))
        .toList();
    if (missing.isEmpty) return;
    final loaded = (await Future.wait(
      missing.map(_resolve),
    )).whereType<RecentEntry>().toList();
    // Yuklanayotganda hisobdan chiqilgan bo'lsa, eski tarix qaytmasin.
    if (!mounted || loaded.isEmpty) return;
    final have = {for (final e in state) e.key};
    final merged = [...state, ...loaded.where((e) => !have.contains(e.key))];
    final order = {for (final (i, e) in merged.indexed) e: i};
    // Eski versiyadan qolgan (vaqtsiz) yozuvlar o'z tartibida oxirida qoladi.
    merged.sort((a, b) {
      final byTime = b.viewedAt.compareTo(a.viewedAt);
      return byTime != 0 ? byTime : order[a]!.compareTo(order[b]!);
    });
    state = merged.take(_max).toList();
    await _persist();
  }

  Future<List<RecentRef>> _history(String path) async {
    try {
      return parseViewHistory(
        await _ref
            .read(apiClientProvider)
            .get(path, query: {'page': 1, 'limit': _max}),
      );
    } catch (_) {
      return const [];
    }
  }

  /// O'chirilgan yoki yashirilgan e'lon — `null`, ro'yxatga qo'shilmaydi.
  Future<RecentEntry?> _resolve(RecentRef r) async {
    try {
      switch (r.kind) {
        case RecentKind.estate:
          final item = await _ref.read(realEstateRepositoryProvider).byId(r.id);
          return RecentEntry.estate(item, viewedAt: r.viewedAt);
        case RecentKind.room:
          final item = await _ref
              .read(newBuildRepositoryProvider)
              .roomDetail(id: r.id);
          return RecentEntry.room(item, viewedAt: r.viewedAt);
        case RecentKind.project:
          final list = await _ref.read(b2cProjectsProvider.future);
          final item = list.where((p) => p.id == r.id).firstOrNull;
          return item == null
              ? null
              : RecentEntry.project(item, viewedAt: r.viewedAt);
        case RecentKind.master:
          return null;
      }
    } catch (_) {
      return null;
    }
  }
}

final recentlyViewedProvider =
    StateNotifierProvider<RecentlyViewedController, List<RecentEntry>>(
      RecentlyViewedController.new,
    );
