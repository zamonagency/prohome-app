import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../data/locations_repository.dart';
import '../models/location.dart';
import 'app_pressable.dart';

/// Hududlar ro'yxati tekis (30+ ta) dropdown'da hammasi bir xil ko'rinib,
/// kerakligini topish qiyin bo'lgani uchun — qidiruvli, kattaroq, bosish
/// oson bo'lgan pastdan chiqadigan varaq bilan almashtirildi.
Future<AppLocation?> showLocationPicker(
  BuildContext context, {
  int? currentId,
}) {
  return showModalBottomSheet<AppLocation>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _LocationPickerSheet(currentId: currentId),
  );
}

class _LocationPickerSheet extends ConsumerStatefulWidget {
  const _LocationPickerSheet({this.currentId});
  final int? currentId;

  @override
  ConsumerState<_LocationPickerSheet> createState() =>
      _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<_LocationPickerSheet> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final locations = ref.watch(allLocationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s('filter.region'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(32, 32),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Tooltip(
                      message: s('common.close'),
                      child: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: isDark ? Colors.white38 : Colors.black26,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _search,
                  autofocus: false,
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: s('common.search'),
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(CupertinoIcons.search, size: 18),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: locations.when(
                loading: () =>
                    const Center(child: CupertinoActivityIndicator(radius: 13)),
                error: (_, _) => Center(child: Text(s('common.error'))),
                data: (list) {
                  final filtered = _query.isEmpty
                      ? list
                      : list
                            .where((l) => l.name.toLowerCase().contains(_query))
                            .toList();
                  if (filtered.isEmpty) {
                    return Center(child: Text(s('common.empty')));
                  }
                  return ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: context.border),
                    itemBuilder: (_, i) {
                      final l = filtered[i];
                      final selected = l.id == widget.currentId;
                      return AppPressable(
                        onTap: () => Navigator.of(context).pop(l),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.name,
                                  style: TextStyle(
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (selected)
                                const Icon(
                                  CupertinoIcons.checkmark_circle_fill,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// EditProfilePage/AddListingPage kabi joylarda ishlatiladigan, tanlangan
/// hududni ko'rsatuvchi va bosilganda pikerni ochadigan tayyor maydon.
class LocationField extends ConsumerWidget {
  const LocationField({
    super.key,
    required this.locationId,
    required this.onChanged,
    this.required = false,
  });
  final int? locationId;
  final ValueChanged<AppLocation> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final locations = ref.watch(allLocationsProvider);
    final name = locations.maybeWhen(
      data: (list) {
        for (final l in list) {
          if (l.id == locationId) return l.name;
        }
        return null;
      },
      orElse: () => null,
    );
    return AppPressable(
      onTap: () async {
        final picked = await showLocationPicker(context, currentId: locationId);
        if (picked != null) onChanged(picked);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            required ? '${s('filter.region')} *' : s('filter.region'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.muted,
            ),
          ),
          const SizedBox(height: 6),
          InputDecorator(
            decoration: const InputDecoration(
              suffixIcon: Icon(CupertinoIcons.chevron_down, size: 16),
            ),
            child: Text(
              name ?? s('map.pick_region'),
              style: TextStyle(color: name == null ? context.muted : null),
            ),
          ),
        ],
      ),
    );
  }
}
