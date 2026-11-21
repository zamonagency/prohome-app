import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../real_estate_repository.dart';

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.initial});
  final RealEstateFilter initial;

  static Future<RealEstateFilter?> show(
    BuildContext context,
    RealEstateFilter initial,
  ) {
    return showModalBottomSheet<RealEstateFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1C1C1E)
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FilterSheet(initial: initial),
    );
  }

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late String? _deal = widget.initial.dealType;
  late bool _onlyNew = widget.initial.buildingCondition == 'NEW';
  late String? _postedBy = widget.initial.postedBy;
  late String? _type = widget.initial.propertyType;
  late int? _rooms = widget.initial.rooms;
  late final _minCtrl = TextEditingController(
    text: widget.initial.minPrice?.toStringAsFixed(0),
  );
  late final _maxCtrl = TextEditingController(
    text: widget.initial.maxPrice?.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewInsets = MediaQuery.of(context).viewInsets;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final dividerColor = isDark
        ? const Color(0xFF38383A)
        : const Color(0xFFE5E5EA);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: Column(
          children: [
            // Top Header: Title + Reset
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s('common.filter'),
                    style: context.texts.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      // Faqat shu varaqdagi filtrlarni tozalaymiz — qidiruv
                      // matni, "Mening e'lonlarim" (userId), xarita
                      // bbox/near va saralashni saqlab qolamiz.
                      Navigator.pop(
                        context,
                        RealEstateFilter(
                          search: widget.initial.search,
                          sort: widget.initial.sort,
                          userId: widget.initial.userId,
                          bbox: widget.initial.bbox,
                          near: widget.initial.near,
                        ),
                      );
                    },
                    child: Text(
                      s('common.reset'),
                      style: const TextStyle(
                        color: CupertinoColors.systemGrey,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 0.5, color: dividerColor),

            // Scrollable Filter Options
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Deal type Segmented Control
                    _label(s('filter.deal')),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<String>(
                        groupValue: _deal ?? 'ALL',
                        backgroundColor: isDark
                            ? const Color(0xFF2C2C2E)
                            : const Color(0xFFE5E5EA).withValues(alpha: 0.7),
                        thumbColor: isDark
                            ? const Color(0xFF3A3A3C)
                            : Colors.white,
                        children: {
                          'ALL': Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              s('common.all'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          'SALE': Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              s('estate.deal_sale'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          'RENT': Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              s('estate.deal_rent'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        },
                        onValueChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _deal = v == 'ALL' ? null : v);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Kim joylashtirgan (`postedBy`).
                    _label(s('add_listing.posted_by')),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<String>(
                        groupValue: _postedBy ?? 'ALL',
                        backgroundColor: isDark
                            ? const Color(0xFF2C2C2E)
                            : const Color(0xFFE5E5EA).withValues(alpha: 0.7),
                        thumbColor: isDark
                            ? const Color(0xFF3A3A3C)
                            : Colors.white,
                        children: {
                          for (final e in {
                            'ALL': s('common.all'),
                            'OWNER': s('add_listing.posted_owner'),
                            'REALTOR': s('add_listing.posted_realtor'),
                          }.entries)
                            e.key: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              child: Text(
                                e.value,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        },
                        onValueChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _postedBy = v == 'ALL' ? null : v);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Faqat yangi binolar (`buildingCondition=NEW`).
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s('filter.only_new_buildings'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        CupertinoSwitch(
                          value: _onlyNew,
                          activeTrackColor: AppColors.primary,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _onlyNew = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Property type Chips
                    _label(s('filter.type')),
                    _chips(
                      [
                        'APARTMENT',
                        'HOUSE',
                        'NEW_BUILDING',
                        'DACHA',
                        'OFFICE',
                        'RETAIL',
                      ],
                      _type,
                      (v) => setState(() => _type = v),
                      (v) => switch (v) {
                        'HOUSE' => s('estate.type_house'),
                        'NEW_BUILDING' => s('estate.type_new_building'),
                        'DACHA' => s('estate.type_dacha'),
                        'OFFICE' => s('estate.type_office'),
                        'RETAIL' => s('estate.type_retail'),
                        _ => s('estate.type_apartment'),
                      },
                      isDark,
                    ),
                    const SizedBox(height: 18),

                    // Rooms Chips
                    _label(s('filter.rooms')),
                    _chips(
                      ['1', '2', '3', '4', '5'],
                      _rooms?.toString(),
                      (v) => setState(
                        () => _rooms = v == null ? null : int.tryParse(v),
                      ),
                      (v) => '$v+',
                      isDark,
                    ),
                    const SizedBox(height: 18),

                    // Price range inputs
                    _label(s('filter.price')),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2C2C2E)
                                  : const Color(0xFFF2F2F7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _minCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(fontSize: 14.5),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                hintText: s('filter.price_min'),
                                hintStyle: const TextStyle(
                                  color: CupertinoColors.systemGrey,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2C2C2E)
                                  : const Color(0xFFF2F2F7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _maxCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(fontSize: 14.5),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                hintText: s('filter.price_max'),
                                hintStyle: const TextStyle(
                                  color: CupertinoColors.systemGrey,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Pinned Sticky Bottom Footer: "Qo'llash" button
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                12 + (viewInsets.bottom > 0 ? 6 : bottomPadding),
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                border: Border(
                  top: BorderSide(color: dividerColor, width: 0.5),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: CupertinoButton(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    final min = num.tryParse(_minCtrl.text);
                    final max = num.tryParse(_maxCtrl.text);
                    if (min != null && max != null && min > max) {
                      HapticFeedback.heavyImpact();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(s('filter.invalid_price_range')),
                          ),
                        );
                      return;
                    }
                    HapticFeedback.mediumImpact();
                    Navigator.pop(
                      context,
                      widget.initial.copyWith(
                        dealType: _deal,
                        propertyType: _type,
                        rooms: _rooms,
                        minPrice: min,
                        maxPrice: max,
                        buildingCondition: _onlyNew ? 'NEW' : null,
                        postedBy: _postedBy,
                      ),
                    );
                  },
                  child: Text(
                    s('common.apply'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t.toUpperCase(),
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 11.5,
        letterSpacing: 0.6,
        color: CupertinoColors.systemGrey,
      ),
    ),
  );

  Widget _chips(
    List<String> values,
    String? selected,
    ValueChanged<String?> onTap,
    String Function(String) label,
    bool isDark,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: values.map((v) {
        final active = selected == v;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(active ? null : v);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.primary
                  : (isDark
                        ? const Color(0xFF2C2C2E)
                        : const Color(0xFFF2F2F7)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active
                    ? AppColors.primary
                    : (isDark
                          ? const Color(0xFF38383A)
                          : const Color(0xFFE5E5EA)),
                width: 0.8,
              ),
            ),
            child: Text(
              label(v),
              style: TextStyle(
                color: active
                    ? Colors.white
                    : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
