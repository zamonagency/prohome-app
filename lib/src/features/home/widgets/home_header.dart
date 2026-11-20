import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';

export '../../../common/widgets/apple_tab_app_bar.dart' show RoundIconButton;

/// Tarixiy moslik uchun HomeHeader (AppleTabAppBar tavsiya etiladi)
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.userName});
  final String? userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);

    return AppleTabAppBar(
      isHome: true,
      title: 'ProHome',
      subtitle: userName != null ? 'Salom, $userName' : s('auth.guest'),
      showWallet: true,
    );
  }
}
