import 'package:flutter/cupertino.dart';

import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/favorite_button.dart';
import '../../../core/utils/formatters.dart';
import '../../favorites/favorites_controller.dart';
import '../newbuild_model.dart';

/// Yangi bino (loyiha) kartasi: rasm, nom, manzil va saqlash tugmasi.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.width = 220,
  });
  final B2CProject project;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        width: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 104,
                  width: double.infinity,
                  child: project.cover.isEmpty
                      ? ColoredBox(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          child: const Icon(
                            CupertinoIcons.building_2_fill,
                            color: AppColors.primary,
                            size: 36,
                          ),
                        )
                      : AppNetworkImage(raw: project.cover),
                ),
                Positioned(
                  right: 2,
                  top: 2,
                  child: FavoriteButton(kind: FavKind.project, id: project.id),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Text(
                project.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
              child: Text(
                formatPlace(project.address),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.muted,
                  fontSize: AppFontSize.caption,
                ),
              ),
            ),
            // Gorizontal ro'yxatda balandlik qat'iy, keng kartada — matn bo'yicha.
            if (width.isInfinite) const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
