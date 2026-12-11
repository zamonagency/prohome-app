import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../core/utils/formatters.dart';
import '../news_model.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.post, this.hideEmptyCover = false});
  final NewsPost post;

  /// Ro'yxatda rasmsiz maqolaning bo'sh rasm joyi ko'rsatilmaydi (bosh
  /// sahifadagi qat'iy balandlikdagi qatorda esa joy saqlanadi).
  final bool hideEmptyCover;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: () => context.push(Routes.newsItem(post.id)),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.border.withValues(
              alpha: context.isDark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rasmsiz maqolada katta kulrang "Surat yo'q" bloki joyni
            // behuda egallardi — faqat matn kartasi qoladi.
            if (!hideEmptyCover || post.cover.isNotEmpty)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AppNetworkImage(raw: post.cover),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (post.category != null)
                    Text(
                      post.category!.toUpperCase(),
                      style: TextStyle(
                        fontSize: AppFontSize.caption2,
                        fontWeight: FontWeight.w700,
                        color: context.primaryText,
                        letterSpacing: 0.5,
                      ),
                    ),
                  const SizedBox(height: 3),
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.footnote,
                    ),
                  ),
                  if ((post.excerpt ?? '').isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      post.excerpt!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        color: context.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    formatDate(post.publishedAt),
                    style: TextStyle(
                      fontSize: AppFontSize.caption2,
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
