import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../profile/view/profile_page.dart';

class HomeQuickActions extends ConsumerWidget {
  const HomeQuickActions({super.key, required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMaster = ref.watch(currentUserProvider)?.isMaster ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              illustration: AppIllustrations.realEstate,
              label: s('estate.add'),
              color: context.primaryText,
              onTap: () {
                HapticFeedback.lightImpact();
                context.push(Routes.addListing);
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionCard(
              illustration: AppIllustrations.master,
              label: isMaster
                  ? s('home.my_master_profile_short')
                  : s('intent.become_master'),
              color: const Color(0xFF8E44AD),
              onTap: () {
                HapticFeedback.lightImpact();
                if (isMaster) {
                  openMyMasterProfile(context, ref);
                } else {
                  context.push(Routes.becomeMaster);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.illustration,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData illustration;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.20), width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(illustration, size: 24, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSize.footnote,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
