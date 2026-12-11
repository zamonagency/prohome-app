import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import 'tab_reselect.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.state, required this.child});

  final GoRouterState state;
  final Widget child;

  static const _tabs = [
    Routes.home,
    Routes.catalog,
    Routes.map,
    Routes.favorites,
    Routes.profile,
  ];

  int get _index {
    final loc = state.uri.path;
    final i = _tabs.indexWhere((t) => t == loc);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;
    final currentIndex = _index;

    final items = [
      (CupertinoIcons.house, CupertinoIcons.house_fill, s('nav.home')),
      (
        CupertinoIcons.square_grid_2x2,
        CupertinoIcons.square_grid_2x2_fill,
        s('nav.catalog'),
      ),
      (CupertinoIcons.map, CupertinoIcons.map_fill, s('map.title')),
      (CupertinoIcons.heart, CupertinoIcons.heart_fill, s('nav.favorites')),
      (CupertinoIcons.person, CupertinoIcons.person_fill, s('nav.profile')),
    ];

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || currentIndex == 0) return;
        context.go(_tabs[0]);
      },
      child: Scaffold(
        extendBody: true,
        body: child,
        bottomNavigationBar: BottomBarScrim(
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E22) : Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFEBEBF0),
                  ),
                ),
                child: Row(
                  children: List.generate(items.length, (i) {
                    final isSelected = i == currentIndex;
                    final it = items[i];
                    return Expanded(
                      child: _AppleTabBarItem(
                        icon: isSelected ? it.$2 : it.$1,
                        label: it.$3,
                        isSelected: isSelected,
                        onTap: () {
                          if (i == currentIndex) {
                            HapticFeedback.selectionClick();
                            ref.read(tabReselectProvider.notifier).reselect(i);
                            return;
                          }
                          HapticFeedback.selectionClick();
                          context.go(_tabs[i]);
                        },
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppleTabBarItem extends StatelessWidget {
  const _AppleTabBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final activeColor = isDark ? Colors.white : const Color(0xFF111111);
    final inactiveColor = isDark
        ? AppColors.lightMuted
        : const Color(0xFFA1A1AA);
    final color = isSelected ? activeColor : inactiveColor;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSize.caption2,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: -0.2,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Suzuvchi menyu ostidagi kontent asta-sekin fonga singib ketadi — matn
/// kapsula chetidan va pastidan ko'rinib turmaydi. Bosishlarni to'smaydi.
class BottomBarScrim extends StatelessWidget {
  const BottomBarScrim({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bg.withValues(alpha: 0), bg, bg],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
