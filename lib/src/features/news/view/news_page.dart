import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../news_repository.dart';
import '../widgets/news_card.dart';

class NewsPage extends ConsumerStatefulWidget {
  const NewsPage({super.key});

  @override
  ConsumerState<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends ConsumerState<NewsPage> {
  int? _categoryId;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final cats = ref.watch(newsCategoriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('cat.news'))),
      body: Column(
        children: [
          cats.maybeWhen(
            data: (list) => list.isEmpty
                ? const SizedBox(height: 8)
                : SizedBox(
                    height: 38,
                    child: EdgeFade(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: AppleFilterChip(
                              dense: true,
                              label: s('common.all'),
                              selected: _categoryId == null,
                              onTap: () => setState(() => _categoryId = null),
                            ),
                          ),
                          ...list.map(
                            (c) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: AppleFilterChip(
                                dense: true,
                                label: c.name,
                                selected: _categoryId == c.id,
                                onTap: () => setState(() => _categoryId = c.id),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            orElse: () => const SizedBox(height: 8),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: AppPagedList(
              key: ValueKey(_categoryId),
              fetch: (page) => ref
                  .read(newsRepositoryProvider)
                  .list(page: page, categoryId: _categoryId),
              itemBuilder: (_, post, _) =>
                  NewsCard(post: post, hideEmptyCover: true),
              emptyImage: AppIllustrations.megaphone,
              emptyMessage: _categoryId != null
                  ? s('news.empty_category')
                  : s('news.empty'),
              emptyAction: _categoryId != null
                  ? EmptyAction(
                      label: s('common.all'),
                      onTap: () => setState(() => _categoryId = null),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
