import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../common/widgets/location_picker.dart';
import '../real_estate_repository.dart';

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.initial});
  final RealEstateFilter initial;

  static Future<RealEstateFilter?> show(
    BuildContext context,
    RealEstateFilter initial,
  ) {
    return showModalBottomSheet<RealEstateFilter>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.cardColor,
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
  late int? _locationId = widget.initial.locationId;
  late String? _sort = widget.initial.sort;
  late final AppSettings _settings = ref.read(settingsProvider);
  late final bool _inUsd = _settings.currency == AppCurrency.usd;
  late final double _rate = _settings.usdRate <= 0 ? 12900 : _settings.usdRate;
  late final _minCtrl = TextEditingController(
    text: _toInput(widget.initial.minPrice),
  );
  late final _maxCtrl = TextEditingController(
    text: _toInput(widget.initial.maxPrice),
  );
  late final _minAreaCtrl = TextEditingController(
    text: widget.initial.minArea?.toStringAsFixed(0),
  );
  late final _maxAreaCtrl = TextEditingController(
    text: widget.initial.maxArea?.toStringAsFixed(0),
  );

  Widget _rangeField(
    TextEditingController c,
    String hint,
    TextInputAction action,
  ) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.groupedFill,
      borderRadius: BorderRadius.circular(12),
    ),
    child: TextField(
      controller: c,
      keyboardType: TextInputType.number,
      textInputAction: action,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(fontSize: AppFontSize.subhead),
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
        hintText: hint,
        hintStyle: const TextStyle(
          color: CupertinoColors.systemGrey,
          fontSize: AppFontSize.footnote,
        ),
      ),
    ),
  );

  String? _toInput(num? usd) =>
      usd == null ? null : (_inUsd ? usd : usd * _rate).toStringAsFixed(0);

  num? _fromInput(String text) {
    final v = num.tryParse(text);
    if (v == null) return null;
    return _inUsd ? v : (v / _rate).roundToDouble();
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _minAreaCtrl.dispose();
    _maxAreaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewInsets = MediaQuery.of(context).viewInsets;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final dividerColor = context.hairline;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: Column(
          children: [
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
                      Navigator.pop(
                        context,
                        RealEstateFilter(
                          search: widget.initial.search,
                          userId: widget.initial.userId,
                          bbox: widget.initial.bbox,
                          near: widget.initial.near,
                        ),
                      );
                    },
                    child: Text(
                      s('common.reset'),
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: AppFontSize.subhead,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 0.5, color: dividerColor),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label(s('filter.deal')),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<String>(
                        groupValue: _deal ?? 'ALL',
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceAlt
                            : AppColors.lightBorder.withValues(alpha: 0.7),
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
                                fontSize: AppFontSize.footnote,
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
                                fontSize: AppFontSize.footnote,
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
                                fontSize: AppFontSize.footnote,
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
                    _label(s('filter.posted_by')),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<String>(
                        groupValue: _postedBy ?? 'ALL',
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceAlt
                            : AppColors.lightBorder.withValues(alpha: 0.7),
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
                                  fontSize: AppFontSize.footnote,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s('filter.only_new_buildings'),
                            style: const TextStyle(
                              fontSize: AppFontSize.body,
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

                    _label(s('filter.sort')),
                    _chips(
                      ['newest', 'cheapest', 'expensive', 'popular'],
                      _sort ?? 'newest',
                      (v) => setState(() => _sort = v ?? 'newest'),
                      (v) => s('filter.sort_$v'),
                      isDark,
                    ),
                    const SizedBox(height: 18),

                    _label(s('filter.region')),
                    LocationField(
                      showLabel: false,
                      locationId: _locationId,
                      onChanged: (l) => setState(() => _locationId = l.id),
                    ),
                    if (_locationId != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CupertinoButton(
                          padding: const EdgeInsets.only(top: 4),
                          minimumSize: const Size(0, 30),
                          onPressed: () => setState(() => _locationId = null),
                          child: Text(
                            s('filter.any_region'),
                            style: const TextStyle(
                              fontSize: AppFontSize.footnote,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),

                    _label(s('filter.type')),
                    _chips(
                      [
                        'APARTMENT',
                        'HOUSE',
                        if (_type == 'NEW_BUILDING') 'NEW_BUILDING',
                        'DACHA',
                        'DAILY_RENTAL',
                        'LAND',
                        'OFFICE',
                        'RETAIL',
                        'GARAGE_WAREHOUSE',
                      ],
                      _type,
                      (v) => setState(() => _type = v),
                      (v) => switch (v) {
                        'HOUSE' => s('estate.type_house'),
                        'NEW_BUILDING' => s('estate.type_new_building'),
                        'DACHA' => s('estate.type_dacha'),
                        'OFFICE' => s('estate.type_office'),
                        'RETAIL' => s('estate.type_retail'),
                        'DAILY_RENTAL' => s('cat.daily'),
                        'LAND' => s('cat.land'),
                        'GARAGE_WAREHOUSE' => s('cat.garage'),
                        _ => s('estate.type_apartment'),
                      },
                      isDark,
                    ),
                    const SizedBox(height: 18),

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

                    _label(
                      '${s('filter.price')} (${_inUsd ? r'$' : s('common.sum')})',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.groupedFill,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _minCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(
                                fontSize: AppFontSize.subhead,
                              ),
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
                                  fontSize: AppFontSize.footnote,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.groupedFill,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _maxCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(
                                fontSize: AppFontSize.subhead,
                              ),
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
                                  fontSize: AppFontSize.footnote,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _label(s('filter.area_range')),
                    Row(
                      children: [
                        Expanded(
                          child: _rangeField(
                            _minAreaCtrl,
                            s('filter.price_min'),
                            TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _rangeField(
                            _maxAreaCtrl,
                            s('filter.price_max'),
                            TextInputAction.done,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                12 + (viewInsets.bottom > 0 ? 6 : bottomPadding),
              ),
              decoration: BoxDecoration(
                color: context.cardColor,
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
                    final min = _fromInput(_minCtrl.text);
                    final max = _fromInput(_maxCtrl.text);
                    final minA = num.tryParse(_minAreaCtrl.text);
                    final maxA = num.tryParse(_maxAreaCtrl.text);
                    if ((min != null && max != null && min > max) ||
                        (minA != null && maxA != null && minA > maxA)) {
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
                        minArea: minA,
                        maxArea: maxA,
                        buildingCondition: _onlyNew ? 'NEW' : null,
                        postedBy: _postedBy,
                        locationId: _locationId,
                        sort: _sort == 'newest' ? null : _sort,
                      ),
                    );
                  },
                  child: Text(
                    s('common.apply'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFontSize.callout,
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
        fontSize: AppFontSize.caption,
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
        return AppPressable(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(active ? null : v);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : (context.groupedFill),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? AppColors.primary : (context.hairline),
                width: 0.8,
              ),
            ),
            child: Text(
              label(v),
              style: TextStyle(
                color: active ? Colors.white : (context.inverseCard),
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                fontSize: AppFontSize.footnote,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
