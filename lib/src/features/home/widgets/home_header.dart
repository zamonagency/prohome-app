import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../common/widgets/apple_tab_app_bar.dart';
import '../../auth/auth_controller.dart';

export '../../../common/widgets/apple_tab_app_bar.dart' show RoundIconButton;

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.userName});
  final String? userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    // Sessiya hali tiklanmoqda: "Mehmon" bir lahza ko'rinib, keyin
    // "Salom, Aziz" ga sakramasin.
    final ready = ref.watch(authControllerProvider.select((a) => a.isReady));

    return AppleTabAppBar(
      title: 'ProHome',
      subtitle: userName != null
          ? 'Salom, $userName'
          // Bo'sh qator: sarlavha balandligi o'zgarib, "ProHome" sakramasin.
          : (ready ? s('auth.guest') : ' '),
      showWallet: true,
    );
  }
}
