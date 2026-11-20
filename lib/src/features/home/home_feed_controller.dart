import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realestate/real_estate_model.dart';
import '../realestate/real_estate_repository.dart';

/// Bosh sahifa pastidagi cheksiz lenta (`GET /real-estates/home-feed`).
/// Backend tasodifiy, lekin barqaror tartib beradi: keyingi sahifa
/// `nextCursor` orqali olinadi, takrorlanishlar bo'lmaydi.
class HomeFeedState {
  const HomeFeedState({
    this.items = const [],
    this.nextCursor,
    this.loading = false,
    this.done = false,
  });
  final List<RealEstate> items;
  final String? nextCursor;
  final bool loading;

  /// Oxiriga yetildi (yoki xato) — boshqa so'ralmaydi.
  final bool done;
}

class HomeFeedController extends Notifier<HomeFeedState> {
  @override
  HomeFeedState build() {
    unawaited(Future.microtask(loadMore));
    return const HomeFeedState(loading: true);
  }

  bool _busy = false;

  Future<void> loadMore() async {
    if (_busy || state.done) return;
    // Birinchi yuklash emas va kursor yo'q — oxiri.
    if (state.items.isNotEmpty && state.nextCursor == null) return;
    _busy = true;
    state = HomeFeedState(
      items: state.items,
      nextCursor: state.nextCursor,
      loading: true,
    );
    try {
      final page = await ref
          .read(realEstateRepositoryProvider)
          .homeFeed(cursor: state.nextCursor);
      final seen = state.items.map((e) => e.id).toSet();
      final items = [
        ...state.items,
        ...page.items.where((e) => seen.add(e.id)),
      ];
      state = HomeFeedState(
        items: items,
        nextCursor: page.nextCursor,
        done: page.nextCursor == null,
      );
    } catch (_) {
      state = HomeFeedState(
        items: state.items,
        nextCursor: state.nextCursor,
        done: true,
      );
    } finally {
      _busy = false;
    }
  }

  /// Pastga tortib yangilash — yangi tasodifiy lenta.
  void reset() => ref.invalidateSelf();
}

final homeFeedProvider = NotifierProvider<HomeFeedController, HomeFeedState>(
  HomeFeedController.new,
);
