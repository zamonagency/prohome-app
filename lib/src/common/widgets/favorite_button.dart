import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../../features/favorites/favorites_controller.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.kind,
    required this.id,
    this.compact = true,
  });

  final FavKind kind;
  final int id;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemKey = '${kind.key}:$id';
    final isFav = ref.watch(
      favoritesProvider.select((favs) => favs.contains(itemKey)),
    );
    final s = ref.read(stringsProvider);

    final icon = Icon(
      isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
      color: isFav
          ? AppColors.danger
          : (compact ? Colors.white : context.muted),
      size: compact ? 17 : 22,
    );

    Future<void> toggle() async {
      unawaited(HapticFeedback.lightImpact());
      final added = await ref.read(favoritesProvider.notifier).toggle(kind, id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(added ? s('fav.added') : s('fav.removed')),
            duration: const Duration(milliseconds: 1000),
          ),
        );
    }

    final semanticLabel = isFav ? s('fav.remove_action') : s('fav.add_action');

    if (compact) {
      return Semantics(
        button: true,
        toggled: isFav,
        label: semanticLabel,
        child: // Doira 32, bosiladigan joy 44×44 (atrofi ko'rinmas hoshiya).
        CupertinoButton(
          padding: const EdgeInsets.all(6),
          minimumSize: const Size(44, 44),
          onPressed: toggle,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 0.5,
              ),
            ),
            child: ExcludeSemantics(child: icon),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      toggled: isFav,
      label: semanticLabel,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(40, 40),
        onPressed: toggle,
        child: ExcludeSemantics(child: icon),
      ),
    );
  }
}
