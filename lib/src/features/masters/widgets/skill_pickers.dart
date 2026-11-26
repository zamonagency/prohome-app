import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../l10n/strings.dart';
import '../master_model.dart';
import '../master_repository.dart';

class SkillTypeSelector extends StatelessWidget {
  const SkillTypeSelector({
    super.key,
    required this.s,
    required this.selected,
    required this.types,
    required this.onSelected,
  });

  final AppStrings s;
  final SkillType? selected;
  final List<SkillType> types;
  final ValueChanged<SkillType> onSelected;

  void _openSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    // Oyna yopilgach fokus oxirgi matn maydoniga qaytib, klaviatura o'zi
    // ochilmasin (keyingi bosish tasodifan matn yozib yubormasin).
    FocusManager.instance.primaryFocus?.unfocus();

    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return _SkillTypeBottomSheet(
          s: s,
          types: types,
          selected: selected,
          onSelected: (t) {
            onSelected(t);
            Navigator.pop(ctx);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSelection = selected != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            s('become_master.specialization_field'),
            style: const TextStyle(
              fontSize: AppFontSize.caption,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: CupertinoColors.systemGrey,
            ),
          ),
        ),
        AppPressable(
          onTap: () => _openSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasSelection
                    ? AppColors.primary.withValues(alpha: isDark ? 0.6 : 0.4)
                    : (context.hairline),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: isDark ? 0.20 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    CupertinoIcons.briefcase_fill,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasSelection
                            ? s('become_master.selected_profession')
                            : s('become_master.select_direction'),
                        style: const TextStyle(
                          fontSize: AppFontSize.caption,
                          fontWeight: FontWeight.w500,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasSelection
                            ? selected!.name
                            : s('become_master.direction_example'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSize.subhead,
                          fontWeight: hasSelection
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: hasSelection
                              ? (context.inverseCard)
                              : CupertinoColors.systemGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  CupertinoIcons.chevron_up_chevron_down,
                  size: 16,
                  color: CupertinoColors.systemGrey,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SkillTypeBottomSheet extends StatefulWidget {
  const _SkillTypeBottomSheet({
    required this.s,
    required this.types,
    required this.selected,
    required this.onSelected,
  });

  final AppStrings s;
  final List<SkillType> types;
  final SkillType? selected;
  final ValueChanged<SkillType> onSelected;

  @override
  State<_SkillTypeBottomSheet> createState() => _SkillTypeBottomSheetState();
}

class _SkillTypeBottomSheetState extends State<_SkillTypeBottomSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = widget.types.where((t) {
      if (_search.trim().isEmpty) return true;
      return t.name.toLowerCase().contains(_search.trim().toLowerCase());
    }).toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.70,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.s('become_master.profession_direction'),
                  style: const TextStyle(
                    fontSize: AppFontSize.title3,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    widget.s('common.close'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: AppFontSize.body,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.types.length > 5)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.groupedFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(fontSize: AppFontSize.subhead),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    prefixIcon: const Icon(
                      CupertinoIcons.search,
                      size: 17,
                      color: CupertinoColors.systemGrey,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    hintText: widget.s('become_master.search_hint'),
                    hintStyle: const TextStyle(
                      color: CupertinoColors.systemGrey,
                      fontSize: AppFontSize.subhead,
                    ),
                  ),
                ),
              ),
            ),
          Divider(height: 1, thickness: 0.5, color: context.hairline),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 0.5,
                indent: 52,
                color: context.groupedFill,
              ),
              itemBuilder: (context, i) {
                final item = filtered[i];
                final isSelected = widget.selected?.id == item.id;

                return AppPressable(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onSelected(item);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : (context.groupedFill),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isSelected
                                ? CupertinoIcons.checkmark_alt
                                : CupertinoIcons.wrench,
                            size: 17,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                      ? Colors.white70
                                      : const Color(0xFF3C3C43)),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: AppFontSize.body,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primary
                                  : (context.inverseCard),
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            size: 20,
                            color: AppColors.primary,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SkillPicker extends ConsumerWidget {
  const SkillPicker({
    super.key,
    required this.typeId,
    required this.selected,
    required this.onChanged,
  });
  final int typeId;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final skills = ref.watch(skillsByTypeProvider(typeId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return skills.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.hairline, width: 0.8),
        ),
        child: const Center(child: CupertinoActivityIndicator()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();

        final allSelected = list.every((s) => selected.contains(s.id));

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.hairline, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('become_master.exact_skills_field'),
                        style: const TextStyle(
                          fontSize: AppFontSize.caption,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s('become_master.select_at_least_one'),
                        style: TextStyle(
                          fontSize: AppFontSize.caption,
                          color: context.muted,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(
                              alpha: isDark ? 0.25 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            s(
                              'become_master.selected_count',
                            ).replaceAll('{n}', '${selected.length}'),
                            style: TextStyle(
                              color: context.primaryText,
                              fontSize: AppFontSize.caption,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 24),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          if (allSelected) {
                            onChanged({});
                          } else {
                            onChanged(list.map((s) => s.id).toSet());
                          }
                        },
                        child: Text(
                          allSelected ? s('common.reset') : s('common.all'),
                          style: const TextStyle(
                            fontSize: AppFontSize.caption,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: list.map((sk) {
                  final isSelected = selected.contains(sk.id);
                  return AppPressable(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      final next = {...selected};
                      if (!isSelected) {
                        next.add(sk.id);
                      } else {
                        next.remove(sk.id);
                      }
                      onChanged(next);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : (context.groupedFill),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : (context.hairline),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected
                                ? CupertinoIcons.checkmark_alt
                                : CupertinoIcons.add,
                            size: 13,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                      ? Colors.white70
                                      : const Color(0xFF3C3C43)),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            sk.name,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (context.inverseCard),
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              fontSize: AppFontSize.footnote,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SkillPickerPlaceholder extends StatelessWidget {
  const SkillPickerPlaceholder({super.key, required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.groupedFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              CupertinoIcons.wrench,
              size: 18,
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s('become_master.exact_skills_title'),
                  style: const TextStyle(
                    fontSize: AppFontSize.footnote,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('become_master.exact_skills_hint'),
                  style: const TextStyle(
                    fontSize: AppFontSize.caption,
                    color: CupertinoColors.systemGrey2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
