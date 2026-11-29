import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';

/// AppBar leading for pages that can be opened straight from a web link
/// (`prohome.uz/jobs/5` …). A deep link replaces the stack, so there is
/// nothing to pop: show a back arrow anyway and send both it and the system
/// back gesture to Home instead of closing the app.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (Navigator.of(context).canPop()) return const BackButton();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        // Oddiy BackButton bilan bir xil belgi (temadagi chevron).
        icon: const BackButtonIcon(),
        onPressed: () => context.go(Routes.home),
      ),
    );
  }
}
