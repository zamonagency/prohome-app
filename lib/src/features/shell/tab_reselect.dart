import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TabReselectNotifier extends Notifier<(int, int)> {
  @override
  (int, int) build() => (-1, 0);

  void reselect(int tab) => state = (tab, state.$2 + 1);
}

final tabReselectProvider = NotifierProvider<TabReselectNotifier, (int, int)>(
  TabReselectNotifier.new,
);

class ScrollToTopOnReselect extends ConsumerWidget {
  const ScrollToTopOnReselect({
    super.key,
    required this.tab,
    required this.child,
  });

  final int tab;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(tabReselectProvider, (_, next) {
      if (next.$1 != tab) return;
      final controller = PrimaryScrollController.maybeOf(context);
      if (controller == null || !controller.hasClients) return;
      for (final position in controller.positions) {
        if (position.pixels <= 0) continue;
        position.animateTo(
          0,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    });
    return child;
  }
}
