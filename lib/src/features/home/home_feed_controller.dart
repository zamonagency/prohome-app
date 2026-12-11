import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realestate/real_estate_model.dart';
import '../realestate/real_estate_repository.dart';

class HomeFeedState {
  const HomeFeedState({
    this.items = const [],
    this.nextCursor,
    this.loading = false,
    this.done = false,
    this.failed = false,
  });
  final List<RealEstate> items;
  final String? nextCursor;
  final bool loading;

  final bool done;
  final bool failed;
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
        failed: true,
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> retry() {
    state = HomeFeedState(items: state.items, nextCursor: state.nextCursor);
    return loadMore();
  }

  void reset() => ref.invalidateSelf();
}

final homeFeedProvider = NotifierProvider<HomeFeedController, HomeFeedState>(
  HomeFeedController.new,
);
