import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/card_grid.dart';
import '../../../common/widgets/list_search_field.dart';
import '../../../common/widgets/paged_list.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/strings.dart';
import '../../home/recently_viewed_controller.dart';
import '../newbuild_model.dart';
import '../newbuild_repository.dart';
import '../widgets/project_card.dart';
import '../widgets/room_card.dart';

class NewBuildsPage extends ConsumerStatefulWidget {
  const NewBuildsPage({super.key, this.initialProjectId});

  /// Quruvchi sahifasidan kelganda shu loyiha oldindan tanlanadi.
  final int? initialProjectId;

  @override
  ConsumerState<NewBuildsPage> createState() => _NewBuildsPageState();
}

class _NewBuildsPageState extends ConsumerState<NewBuildsPage> {
  late int? _projectId = widget.initialProjectId;
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    final id = _projectId;
    if (id != null) unawaited(_trackInitial(id));
  }

  Future<void> _trackInitial(int id) async {
    try {
      final list = await ref.read(b2cProjectsProvider.future);
      final project = list.where((p) => p.id == id).firstOrNull;
      if (mounted && project != null) _track(project);
    } catch (_) {}
  }

  void _track(B2CProject project) {
    ref.read(recentlyViewedProvider.notifier).trackProject(project);
    ref.read(recordProjectViewProvider)(project.id);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final projects = ref.watch(b2cProjectsProvider).value ?? const [];
    // Tanlangan loyiha ixcham sarlavha bo'lib tepada qoladi; loyihalar
    // qatori esa xonadonlar bilan birga aylanib ketadi.
    final selected = projects.where((p) => p.id == _projectId).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(s('cat.newbuilds'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: ListSearchField(
              controller: _search,
              onSearch: (q) => setState(() => _query = q),
            ),
          ),
          if (selected != null)
            _SelectedProject(
              project: selected,
              s: s,
              onClear: () => setState(() => _projectId = null),
            ),
          const SizedBox(height: 2),
          Expanded(
            child: AppPagedList(
              key: ValueKey('$_projectId|$_query'),
              header: selected != null || projects.isEmpty
                  ? null
                  : _ProjectsHeader(
                      projects: projects,
                      s: s,
                      onSelect: (p) {
                        HapticFeedback.selectionClick();
                        setState(() => _projectId = p.id);
                        _track(p);
                      },
                    ),
              gridDelegate: CardGridDelegate.of(
                context,
                mediaAspect: 16 / 10,
                contentHeight: 132,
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

class _ProjectsHeader extends StatelessWidget {
  const _ProjectsHeader({
    required this.projects,
    required this.s,
    required this.onSelect,
  });
  final List<B2CProject> projects;
  final AppStrings s;
  final ValueChanged<B2CProject> onSelect;

  @override
  Widget build(BuildContext context) {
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
            key: const PageStorageKey('newbuild-projects'),
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: projects.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => ProjectCard(
              project: projects[i],
              onTap: () => onSelect(projects[i]),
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
                    formatPlace(project.address),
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
