import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/card_grid.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../newbuild_model.dart';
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
          // Avval loyihalar (binolar) — kartani bosish shu loyiha
          // xonadonlarini ko'rsatadi; tanlanganda ixcham sarlavha.
          projects.maybeWhen(
            data: (list) {
              if (list.isEmpty) return const SizedBox.shrink();
              final selected = list
                  .where((p) => p.id == _projectId)
                  .firstOrNull;
              if (selected != null) {
                return _SelectedProject(
                  project: selected,
                  s: s,
                  onClear: () => setState(() => _projectId = null),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                    child: Text(
                      s('newbuilds.projects'),
                      style: context.texts.titleMedium,
                    ),
                  ),
                  SizedBox(
                    height: 168,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _ProjectCard(
                        project: list[i],
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _projectId = list[i].id);
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Text(
                      s('newbuilds.units_for_sale'),
                      style: context.texts.titleMedium,
                    ),
                  ),
                ],
              );
            },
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

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.onTap});
  final B2CProject project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      child: Container(
        width: 220,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                capitalizeWords(project.address),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.muted,
                  fontSize: AppFontSize.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedProject extends StatelessWidget {
  const _SelectedProject({
    required this.project,
    required this.s,
    required this.onClear,
  });
  final B2CProject project;
  final AppStrings s;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 52,
                height: 52,
                child: project.cover.isEmpty
                    ? const Icon(
                        CupertinoIcons.building_2_fill,
                        color: AppColors.primary,
                      )
                    : AppNetworkImage(raw: project.cover),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    capitalizeWords(project.address),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                onClear();
              },
              child: Text(s('newbuilds.all_projects')),
            ),
          ],
        ),
      ),
    );
  }
}
