import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';
import '../data/locations_repository.dart';
import '../models/location.dart';
import 'app_pressable.dart';

/// Server joylashuv daraxtidagi O'zbekiston (COUNTRY) ID'si.
const _uzbekistanId = 1;

/// Eski "Toshkent" (CITY, Toshkent viloyati ichida) — endi ishlatilmaydi.
const _legacyTashkentCityId = 3;

Future<AppLocation?> showLocationPicker(
  BuildContext context, {
  int? currentId,
}) {
  // Oyna yopilgach fokus oxirgi matn maydoniga qaytib, klaviatura o'zi
  // ochilmasin (keyingi bosish tasodifan matn yozib yubormasin).
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<AppLocation>(
    useRootNavigator: true,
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
                        fontSize: AppFontSize.title3,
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
                  textInputAction: TextInputAction.search,
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                  style: const TextStyle(fontSize: AppFontSize.body),
                  decoration: InputDecoration(
                    hintText: s('common.search'),
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: AppFontSize.body,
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
                data: (raw) {
                  // Ota-hududlar zanjiri: "Toshkent shahri" yoki
                  // "Aktobe viloyati · Qozog‘iston". O'zbekiston birinchi.
                  final byId = {for (final l in raw) l.id: l};
                  AppLocation root(AppLocation l) {
                    var cur = l;
                    for (var i = 0; i < 6; i++) {
                      final p = byId[cur.parentId];
                      if (p == null) break;
                      cur = p;
                    }
                    return cur;
                  }

                  String path(AppLocation l) {
                    final names = <String>[];
                    var p = byId[l.parentId];
                    for (var i = 0; i < 6 && p != null; i++) {
                      if (p.type != 'COUNTRY' || p.id != _uzbekistanId) {
                        names.add(p.name);
                      }
                      p = byId[p.parentId];
                    }
                    return names.join(' · ');
                  }

                  final list =
                      [
                        // 26.11 dan backend `id 3` (eski "Toshkent", CITY)
                        // ni yangi e'lonlarda rad etadi — 324 va tumanlari
                        // ishlatiladi.
                        ...raw.where((l) => l.id != _legacyTashkentCityId),
                      ]..sort((a, b) {
                        final ua = root(a).id == _uzbekistanId ? 0 : 1;
                        final ub = root(b).id == _uzbekistanId ? 0 : 1;
                        if (ua != ub) return ua - ub;
                        return a.name.compareTo(b.name);
                      });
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
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.name,
                                      style: TextStyle(
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    if (path(l).isNotEmpty)
                                      Text(
                                        path(l),
                                        style: TextStyle(
                                          color: context.muted,
                                          fontSize: AppFontSize.caption,
                                        ),
                                      ),
                                  ],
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

class LocationField extends ConsumerWidget {
  const LocationField({
    super.key,
    required this.locationId,
    required this.onChanged,
    this.required = false,
    this.showLabel = true,
    this.hasError = false,
  });
  final bool showLabel;

  /// Validatsiya xatosi — boshqa maydonlar kabi qizil ramka.
  final bool hasError;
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
          if (showLabel) ...[
            Text(
              required ? '${s('filter.region')} *' : s('filter.region'),
              style: TextStyle(
                fontSize: AppFontSize.footnote,
                fontWeight: FontWeight.w600,
                color: context.muted,
              ),
            ),
            const SizedBox(height: 6),
          ],
          InputDecorator(
            decoration: InputDecoration(
              suffixIcon: const Icon(CupertinoIcons.chevron_down, size: 16),
              // Matn FieldErrorText'da — bu yerda faqat qizil ramka.
              errorText: hasError ? '' : null,
              errorStyle: const TextStyle(height: 0, fontSize: 0),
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
