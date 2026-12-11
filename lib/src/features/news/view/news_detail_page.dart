import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/image_gallery.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/actions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/rich_text.dart';
import '../../auth/auth_controller.dart';
import '../news_repository.dart';

class NewsDetailPage extends ConsumerWidget {
  const NewsDetailPage({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(newsDetailProvider(id));
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(s('cat.news')),
        actions: [
          if (async.value case final p?
              when (p.masterId != null &&
                      p.masterId == ref.watch(currentUserProvider)?.masterId) ||
                  (p.ownerUserId != null &&
                      p.ownerUserId == ref.watch(currentUserProvider)?.id))
            IconButton(
              tooltip: stringsOf(context)('common.delete'),
              icon: const Icon(CupertinoIcons.trash),
              onPressed: () async {
                final ok = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (c) => CupertinoAlertDialog(
                    title: Text(s('news.delete_q')),
                    actions: [
                      CupertinoDialogAction(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(s('common.cancel')),
                      ),
                      CupertinoDialogAction(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(s('common.delete')),
                      ),
                    ],
                  ),
                );
                if (ok != true || !context.mounted) return;
                try {
                  await ref.read(newsRepositoryProvider).delete(id);
                  if (context.mounted) Navigator.of(context).maybePop();
                } on ApiException catch (e) {
                  if (context.mounted) {
                    unawaited(showAppErrorDialog(context, e.message));
                  }
                }
              },
            ),
          if (async.hasValue)
            IconButton(
              tooltip: stringsOf(context)('common.share'),
              onPressed: () => async.whenData(
                (p) => shareText('${p.title}\n${Env.webBaseUrl}/blog/$id'),
              ),
              icon: const Icon(CupertinoIcons.share),
            ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(newsDetailProvider(id)),
        ),
        data: (post) {
          // Admin panel HTML yoki Markdown yuborishi mumkin — teglar xom
          // ko'rinmasin.
          final text = richToPlain(
            (post.content?.trim().isNotEmpty ?? false)
                ? post.content!.trim()
                : (post.excerpt ?? ''),
          );
          final words = text.split(RegExp(r'\s+')).length;
          final readMinutes = (words / 150).ceil().clamp(1, 30);
          final blocks = richToBlocks(
            (post.content?.trim().isNotEmpty ?? false)
                ? post.content!.trim()
                : (post.excerpt ?? ''),
          );
          final bodyStyle = context.texts.bodyLarge?.copyWith(
            height: 1.7,
            fontSize: AppFontSize.body,
            color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF334155),
          );

          return RefreshableListView(
            onRefresh: () => ref.refresh(newsDetailProvider(id).future),
            padding: EdgeInsets.zero,
            children: [
              if (post.cover.isNotEmpty)
                ImageGallery(images: [post.cover], aspectRatio: 16 / 9),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (post.category != null) ...[
                          Pill(
                            label: post.category!,
                            color: AppColors.primary,
                            dense: true,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Icon(
                          CupertinoIcons.time,
                          size: 13,
                          color: context.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          s(
                            'news.read_minutes',
                          ).replaceAll('{minutes}', readMinutes.toString()),
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.caption,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatDate(post.publishedAt),
                          style: TextStyle(
                            color: context.muted,
                            fontSize: AppFontSize.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      post.title,
                      style: context.texts.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final b in blocks)
                      switch (b.kind) {
                        RichBlockKind.heading => Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 10),
                          child: Text(
                            b.text,
                            style: context.texts.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: AppFontSize.title3,
                              height: 1.3,
                            ),
                          ),
                        ),
                        RichBlockKind.bullet => Padding(
                          padding: const EdgeInsets.only(bottom: 8, left: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(b.text, style: bodyStyle)),
                            ],
                          ),
                        ),
                        RichBlockKind.paragraph => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(b.text, style: bodyStyle),
                        ),
                      },
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: CupertinoButton(
                        color: context.groupedFill,
                        borderRadius: BorderRadius.circular(14),
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          shareText(
                            '${post.title}\n${Env.webBaseUrl}/blog/$id',
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.share,
                              size: 18,
                              color: context.inverseCard,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s('news.share_button'),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: AppFontSize.subhead,
                                color: context.inverseCard,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
