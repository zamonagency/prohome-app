import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/card_grid.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../common/widgets/state_views.dart';
import '../newbuild_repository.dart';
import '../widgets/room_card.dart';

class NewBuildsPage extends ConsumerStatefulWidget {
  const NewBuildsPage({super.key});

  @override
  ConsumerState<NewBuildsPage> createState() => _NewBuildsPageState();
}

class _NewBuildsPageState extends ConsumerState<NewBuildsPage> {
  int? _projectId;
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final projects = ref.watch(b2cProjectsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(s('cat.newbuilds'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightBorder.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  HapticFeedback.lightImpact();
                  setState(() => _query = v.trim());
                },
                style: const TextStyle(fontSize: AppFontSize.subhead),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: s('common.search'),
                  hintStyle: const TextStyle(
                    color: CupertinoColors.systemGrey,
                    fontSize: AppFontSize.subhead,
                  ),
                  prefixIcon: const Icon(
                    CupertinoIcons.search,
                    size: 18,
                    color: CupertinoColors.systemGrey,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : CupertinoButton(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(36, 36),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            _search.clear();
                            setState(() => _query = '');
                          },
                          child: Tooltip(
                            message: s('common.clear_search'),
                            child: const Icon(
                              CupertinoIcons.xmark_circle_fill,
                              size: 16,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                        ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),
          projects.maybeWhen(
            data: (list) => list.isEmpty
                ? const SizedBox.shrink()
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
                              selected: _projectId == null,
                              onTap: () => setState(() => _projectId = null),
                            ),
                          ),
                          ...list.map(
                            (p) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: AppleFilterChip(
                                dense: true,
                                label: p.name,
                                selected: _projectId == p.id,
                                onTap: () => setState(
                                  () => _projectId = _projectId == p.id
                                      ? null
                                      : p.id,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: AppPagedList(
              key: ValueKey('$_projectId$_query'),
              gridDelegate: CardGridDelegate.of(
                context,
                mediaAspect: 16 / 10,
                contentHeight: 114,
                spacing: 12,
              ),
              fetch: (page) => ref
                  .read(newBuildRepositoryProvider)
                  .rooms(
                    page: page,
                    projectId: _projectId,
                    status: 'EMPTY',
                    search: _query.isEmpty ? null : _query,
                  ),
              itemBuilder: (_, room, _) => RoomCard(room: room, s: s),
              emptyImage: AppIllustrations.newbuild,
            ),
          ),
        ],
      ),
    );
  }
}
