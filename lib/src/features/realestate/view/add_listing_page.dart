import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/common.dart';
import '../../../l10n/strings.dart';
import '../../../common/widgets/location_picker.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/auth_controller.dart';
import '../../auth/auth_repository.dart';
import '../drafts_repository.dart';
import '../real_estate_repository.dart';
import 'add_listing_amenities.dart';
import 'location_point_picker_page.dart';

class AddListingPage extends ConsumerStatefulWidget {
  const AddListingPage({super.key});

  @override
  ConsumerState<AddListingPage> createState() => _AddListingPageState();
}

class _AddListingPageState extends ConsumerState<AddListingPage> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _area = TextEditingController();
  final _livingArea = TextEditingController();
  final _rooms = TextEditingController(text: '1');
  final _floor = TextEditingController();
  final _totalFloors = TextEditingController();
  final _plotSize = TextEditingController();
  final _phone = TextEditingController();

  String _deal = 'SALE';

  /// Kim joylashtiryapti: OWNER (egasi) | REALTOR — backend'da majburiy.
  String _postedBy = 'OWNER';

  /// Bino holati: SECONDARY (ikkilamchi) | NEW (yangi bino).
  String _buildingCondition = 'SECONDARY';
  bool get _hasBuilding => _category.propertyType != 'LAND';
  PropertyCategory _category = propertyCategories.first;
  int? _locationId;
  String? _locationName;
  LatLng? _point;

  String? _repair,
      _gas,
      _heating,
      _sewage,
      _water,
      _electricity,
      _parking,
      _buildingType;

  final List<XFile> _images = [];
  bool _busy = false;

  // Hovli/dacha — uchastka maydoni va uy turiga oid savollar ko'rsatiladi.
  bool get _isHouseLike =>
      _category.propertyType == 'HOUSE' || _category.propertyType == 'DACHA';

  static const _draftPrefix = 'add_listing_draft_';
  String? _cloudDraftId;
  // E'lon muvaffaqiyatli joylangach qoralama qayta saqlanmasligi uchun.
  bool _submitted = false;
  // Oxirgi serverga saqlash so'rovi — tozalashdan oldin tugashi kerak
  // (aks holda u tugagach yangi qoralama paydo bo'lishi mumkin).
  Future<void>? _pendingCloudSave;

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final title = prefs.getString('${_draftPrefix}title');
      if (title != null && title.isNotEmpty && _title.text.isEmpty) {
        setState(() {
          _title.text = title;
          _desc.text = prefs.getString('${_draftPrefix}desc') ?? '';
          _price.text = prefs.getString('${_draftPrefix}price') ?? '';
          _area.text = prefs.getString('${_draftPrefix}area') ?? '';
          _livingArea.text = prefs.getString('${_draftPrefix}livingArea') ?? '';
          _rooms.text = prefs.getString('${_draftPrefix}rooms') ?? '1';
          _floor.text = prefs.getString('${_draftPrefix}floor') ?? '';
          _totalFloors.text =
              prefs.getString('${_draftPrefix}totalFloors') ?? '';
          _phone.text = prefs.getString('${_draftPrefix}phone') ?? '';
          _deal = prefs.getString('${_draftPrefix}deal') ?? 'SALE';
          _postedBy = prefs.getString('${_draftPrefix}postedBy') ?? 'OWNER';
          _buildingCondition =
              prefs.getString('${_draftPrefix}buildingCondition') ??
              'SECONDARY';
        });
      } else {
        // Mahalliy qoralama bo'lmasa, serverdagi qoralamani tekshiramiz
        final drafts = await ref.read(draftsRepositoryProvider).list();
        final reDraft = drafts
            .where((d) => d.type == 'real-estate')
            .firstOrNull;
        if (reDraft != null && _title.text.isEmpty && mounted) {
          final d = reDraft.data;
          setState(() {
            _cloudDraftId = reDraft.id;
            if (d['title'] != null) {
              _title.text = d['title'].toString();
            }
            if (d['description'] != null) {
              _desc.text = d['description'].toString();
            }
            if (d['price'] != null) {
              _price.text = d['price'].toString();
            }
            if (d['areaSize'] != null) {
              _area.text = d['areaSize'].toString();
            }
            if (d['livingAreaSize'] != null) {
              _livingArea.text = d['livingAreaSize'].toString();
            }
            if (d['roomCount'] != null) {
              _rooms.text = d['roomCount'].toString();
            }
            if (d['floor'] != null) {
              _floor.text = d['floor'].toString();
            }
            if (d['totalFloors'] != null) {
              _totalFloors.text = d['totalFloors'].toString();
            }
            if (d['contactPhone'] != null) {
              _phone.text = d['contactPhone'].toString();
            }
            if (d['dealType'] != null) {
              _deal = d['dealType'].toString();
            }
            if (d['postedBy'] != null) _postedBy = d['postedBy'].toString();
            if (d['buildingCondition'] != null) {
              _buildingCondition = d['buildingCondition'].toString();
            }
          });
        }
      }
    } catch (_) {}
  }

  void _saveDraft() {
    if (_submitted) return;
    final title = _title.text;
    final desc = _desc.text;
    final price = _price.text;
    final area = _area.text;
    final livingArea = _livingArea.text;
    final rooms = _rooms.text;
    final floor = _floor.text;
    final totalFloors = _totalFloors.text;
    final phone = _phone.text;
    final deal = _deal;
    final postedBy = _postedBy;
    final building = _buildingCondition;
    SharedPreferences.getInstance()
        .then((prefs) {
          prefs.setString('${_draftPrefix}title', title);
          prefs.setString('${_draftPrefix}desc', desc);
          prefs.setString('${_draftPrefix}price', price);
          prefs.setString('${_draftPrefix}area', area);
          prefs.setString('${_draftPrefix}livingArea', livingArea);
          prefs.setString('${_draftPrefix}rooms', rooms);
          prefs.setString('${_draftPrefix}floor', floor);
          prefs.setString('${_draftPrefix}totalFloors', totalFloors);
          prefs.setString('${_draftPrefix}phone', phone);
          prefs.setString('${_draftPrefix}deal', deal);
          prefs.setString('${_draftPrefix}postedBy', postedBy);
          prefs.setString('${_draftPrefix}buildingCondition', building);
        })
        .catchError((_) {});

    if (title.isNotEmpty || desc.isNotEmpty || price.isNotEmpty) {
      // `ref` dispose'dan keyin ishlatilmasligi uchun repozitoriyni oldindan olamiz.
      _pendingCloudSave = _saveCloudDraft(ref.read(draftsRepositoryProvider), {
        'title': title,
        'description': desc,
        'price': price,
        'areaSize': area,
        'livingAreaSize': livingArea,
        'roomCount': rooms,
        'floor': floor,
        'totalFloors': totalFloors,
        'contactPhone': phone,
        'dealType': deal,
        'postedBy': postedBy,
        'buildingCondition': building,
      });
      unawaited(_pendingCloudSave);
    }
  }

  /// Serverda bitta qoralama saqlanadi: yangisi yaratiladi, so'ng eskisi o'chiriladi
  /// (shunda har chiqishda dublikat qoralama to'planib qolmaydi).
  Future<void> _saveCloudDraft(
    DraftsRepository repo,
    Map<String, dynamic> data,
  ) async {
    final previousId = _cloudDraftId;
    final saved = await repo.saveDraft(type: 'real-estate', data: data);
    if (saved == null) return;
    _cloudDraftId = saved.id;
    if (previousId != null && previousId != saved.id) {
      await repo.deleteDraft(previousId);
    }
  }

  Future<void> _clearDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in [
        'title',
        'desc',
        'price',
        'area',
        'livingArea',
        'rooms',
        'floor',
        'totalFloors',
        'phone',
        'deal',
      ]) {
        await prefs.remove('$_draftPrefix$key');
      }
      await _pendingCloudSave?.catchError((_) {});
      if (_cloudDraftId != null) {
        await ref.read(draftsRepositoryProvider).deleteDraft(_cloudDraftId!);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _saveDraft();
    for (final c in [
      _title,
      _desc,
      _price,
      _area,
      _livingArea,
      _rooms,
      _floor,
      _totalFloors,
      _plotSize,
      _phone,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      // Katta suratlar serverning (nginx) so'rov hajmi chegarasidan oshib
      // ketmasligi uchun o'lchamini kamaytiramiz (413 oldini olish).
      final picked = await ImagePicker().pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (picked.isEmpty) return;
      setState(() => _images.addAll(picked));
    } catch (_) {
      if (mounted) {
        showAppErrorDialog(
          context,
          ref.read(stringsProvider)('add_listing.pick_image_failed'),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (shot != null) setState(() => _images.add(shot));
    } catch (_) {}
  }

  Future<void> _pickPoint() async {
    final p = await LocationPointPickerPage.show(context, initial: _point);
    if (p != null) setState(() => _point = p);
  }

  void _generateDescription() {
    final desc = buildAutoDescription(
      categoryLabel: _category.label,
      dealType: _deal,
      areaSize: _area.text,
      roomCount: _rooms.text,
      floor: _floor.text,
      totalFloors: _totalFloors.text,
      livingArea: _livingArea.text,
      repairType: _repair,
      gas: _gas,
      heating: _heating,
      sewage: _sewage,
      water: _water,
      electricity: _electricity,
      parking: _parking,
      buildingType: _isHouseLike ? _buildingType : null,
      locationName: _locationName,
    );
    setState(() => _desc.text = desc);
    if (_title.text.trim().isEmpty) {
      final roomsTxt = _rooms.text.isNotEmpty ? '${_rooms.text} xonali' : '';
      final dealTxt = _deal == 'RENT' ? 'ijaraga beriladi' : 'sotiladi';
      _title.text = [
        _category.label,
        roomsTxt,
        dealTxt,
      ].where((e) => e.isNotEmpty).join(', ');
    }
  }

  String? _validate() {
    final s = ref.read(stringsProvider);
    if (_title.text.trim().isEmpty) return s('add_listing.enter_title');
    if (num.tryParse(_price.text) == null || num.parse(_price.text) <= 0) {
      return s('add_listing.enter_price');
    }
    if (_locationId == null) return s('add_listing.select_region');
    if (_point == null) {
      return s('add_listing.mark_point_required');
    }
    if (_floor.text.isNotEmpty) {
      final f = int.tryParse(_floor.text);
      if (f == null) return s('add_listing.enter_floor_valid');
    }
    if (_totalFloors.text.isNotEmpty) {
      final tf = int.tryParse(_totalFloors.text);
      if (tf == null) return s('add_listing.enter_total_floors_valid');
    }
    if (num.tryParse(_area.text) == null || num.parse(_area.text) <= 0) {
      return s('add_listing.enter_area');
    }
    if (int.tryParse(_rooms.text) == null) {
      return s('add_listing.enter_rooms');
    }
    if (normalizePhone(_phone.text).isEmpty ||
        !isValidPhone(normalizePhone(_phone.text))) {
      return s('become_master.enter_phone_valid');
    }
    if (_images.isEmpty) return s('add_listing.add_at_least_one_photo');
    return null;
  }

  Future<void> _submit() async {
    final err = _validate();
    if (err != null) {
      showAppErrorDialog(context, err);
      return;
    }
    setState(() => _busy = true);
    try {
      // Birinchi rasm (majburiy) e'lon bilan birga multipart orqali yuboriladi
      final firstImage = _images.first;
      final firstBytes = await firstImage.readAsBytes();

      final created = await ref
          .read(realEstateRepositoryProvider)
          .create(
            {
              'title': _title.text.trim(),
              'description': _desc.text.trim(),
              'price': num.parse(_price.text),
              'propertyType': _category.propertyType,
              'dealType': _deal,
              'sellerType': 'INDIVIDUAL',
              'postedBy': _postedBy,
              if (_hasBuilding) 'buildingCondition': _buildingCondition,
              'locationId': _locationId,
              'contactPhone': normalizePhone(_phone.text),
              'areaSize': num.parse(_area.text),
              'roomCount': int.parse(_rooms.text),
              if (_floor.text.isNotEmpty) 'floor': int.tryParse(_floor.text),
              if (_totalFloors.text.isNotEmpty)
                'totalFloors': int.tryParse(_totalFloors.text),
              if (_isHouseLike && _plotSize.text.isNotEmpty)
                'plotSize': num.tryParse(_plotSize.text),
              'address': _locationName ?? '',
              'latitude': _point!.latitude,
              'longitude': _point!.longitude,
            },
            fileBytes: firstBytes,
            filename: firstImage.name,
          );

      // Qolgan rasmlarni (agar bo'lsa) birma-bir yuklaymiz
      for (var i = 1; i < _images.length; i++) {
        try {
          final bytes = await _images[i].readAsBytes();
          await ref
              .read(realEstateRepositoryProvider)
              .uploadImage(created.id, bytes, _images[i].name, isMain: false);
        } catch (_) {
          // Bitta qo'shimcha rasm muvaffaqiyatsiz bo'lsa ham e'lon joylangan —
          // qolganlarini yuklashda davom etamiz.
        }
      }

      _submitted = true;
      await _clearDraft();
      if (!mounted) return;
      final s = ref.read(stringsProvider);
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('become_master.congrats_title')),
          content: Text(s('add_listing.posted_success')),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      if (mounted) context.pop(created.id);
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final authed = ref.watch(isAuthenticatedProvider);

    if (!authed) {
      return Scaffold(
        appBar: AppBar(title: Text(s('estate.add'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  CupertinoIcons.lock_shield_fill,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(s('auth.need_login'), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                CupertinoButton(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                  onPressed: () => context.push(Routes.registerFlow),
                  child: Text(
                    s('auth.login'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s('estate.add'))),
      body: Center(
        child: ConstrainedBox(
          // Planshetda forma cheksiz cho'zilib ketmasin uchun.
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              _Hero(s: s),
              const SizedBox(height: 18),

              _sectionCard(
                icon: CupertinoIcons.tag_fill,
                color: AppColors.primary,
                title: s('add_listing.deal_and_category'),
                children: [
                  _seg(
                    label: s('filter.deal'),
                    value: _deal,
                    options: {
                      'SALE': s('estate.deal_sale'),
                      'RENT': s('estate.deal_rent'),
                    },
                    onChanged: (v) => setState(() => _deal = v),
                  ),
                  const SizedBox(height: 16),
                  _seg(
                    label: s('add_listing.posted_by'),
                    value: _postedBy,
                    options: {
                      'OWNER': s('add_listing.posted_owner'),
                      'REALTOR': s('add_listing.posted_realtor'),
                    },
                    onChanged: (v) => setState(() => _postedBy = v),
                  ),
                  if (_hasBuilding) ...[
                    const SizedBox(height: 16),
                    _seg(
                      label: s('add_listing.building_condition'),
                      value: _buildingCondition,
                      options: {
                        'SECONDARY': s('add_listing.building_secondary'),
                        'NEW': s('add_listing.building_new'),
                      },
                      onChanged: (v) => setState(() => _buildingCondition = v),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    s('add_listing.property_category'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: propertyCategories
                        .map(
                          (c) => AppleFilterChip(
                            label: c.label,
                            selected: _category.label == c.label,
                            onTap: () => setState(() => _category = c),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),

              _sectionCard(
                icon: CupertinoIcons.location_solid,
                color: const Color(0xFF0F80FF),
                title: s('add_listing.address'),
                required: true,
                children: [
                  LocationField(
                    locationId: _locationId,
                    required: true,
                    onChanged: (l) {
                      setState(() {
                        _locationId = l.id;
                        _locationName = l.name;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s('add_listing.exact_map_point'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppPressable(
                    onTap: _pickPoint,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: context.isDark
                            ? AppColors.darkSurfaceAlt
                            : const Color(0xFFF1F3F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.map_fill,
                            size: 18,
                            color: context.muted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _point == null
                                  ? s('add_listing.tap_to_pick_on_map')
                                  : '${_point!.latitude.toStringAsFixed(6)}, ${_point!.longitude.toStringAsFixed(6)}',
                              maxLines: 2,
                              style: TextStyle(
                                color: _point == null ? context.muted : null,
                                fontWeight: _point == null
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: context.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              _sectionCard(
                icon: CupertinoIcons.arrow_left_right,
                color: AppColors.accent,
                title: s('add_listing.characteristics'),
                children: [
                  _text(
                    _area,
                    s('add_listing.area_sqm'),
                    required: true,
                    number: true,
                    decimal: true,
                    icon: CupertinoIcons.square_stack_3d_up,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _text(
                          _rooms,
                          s('add_listing.rooms_count'),
                          required: true,
                          number: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _text(
                          _livingArea,
                          s('add_listing.living_area_sqm'),
                          number: true,
                          decimal: true,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _text(
                          _floor,
                          s('add_listing.floor'),
                          number: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _text(
                          _totalFloors,
                          s('add_listing.total_floors'),
                          number: true,
                        ),
                      ),
                    ],
                  ),
                  if (_isHouseLike)
                    _text(
                      _plotSize,
                      s('add_listing.plot_size_sotix'),
                      number: true,
                      decimal: true,
                      icon: CupertinoIcons.viewfinder,
                    ),
                ],
              ),

              _sectionCard(
                icon: CupertinoIcons.slider_horizontal_3,
                color: const Color(0xFF7F4DFF),
                title: s('add_listing.amenities'),
                dense: true,
                children: [
                  _amenity(
                    CupertinoIcons.paintbrush_fill,
                    s('add_listing.repair'),
                    repairOptions,
                    _repair,
                    (v) => setState(() => _repair = v),
                  ),
                  _amenity(
                    CupertinoIcons.flame_fill,
                    s('add_listing.gas'),
                    gasOptions,
                    _gas,
                    (v) => setState(() => _gas = v),
                  ),
                  _amenity(
                    CupertinoIcons.thermometer,
                    s('add_listing.heating'),
                    heatingOptions,
                    _heating,
                    (v) => setState(() => _heating = v),
                  ),
                  _amenity(
                    CupertinoIcons.drop_fill,
                    s('add_listing.water_supply'),
                    waterOptions,
                    _water,
                    (v) => setState(() => _water = v),
                  ),
                  _amenity(
                    CupertinoIcons.wrench_fill,
                    s('add_listing.sewage'),
                    sewageOptions,
                    _sewage,
                    (v) => setState(() => _sewage = v),
                  ),
                  _amenity(
                    CupertinoIcons.bolt_fill,
                    s('add_listing.electricity_supply'),
                    electricityOptions,
                    _electricity,
                    (v) => setState(() => _electricity = v),
                  ),
                  _amenity(
                    CupertinoIcons.car_fill,
                    s('add_listing.parking'),
                    parkingOptions,
                    _parking,
                    (v) => setState(() => _parking = v),
                    isLast: !_isHouseLike,
                  ),
                  if (_isHouseLike)
                    _amenity(
                      CupertinoIcons.building_2_fill,
                      s('add_listing.building_type'),
                      buildingTypeOptions,
                      _buildingType,
                      (v) => setState(() => _buildingType = v),
                      isLast: true,
                    ),
                ],
              ),

              _sectionCard(
                icon: CupertinoIcons.photo_fill_on_rectangle_fill,
                color: const Color(0xFF10B782),
                title: s('add_listing.photos'),
                required: true,
                children: [_photosGrid()],
              ),

              _sectionCard(
                icon: CupertinoIcons.pencil_ellipsis_rectangle,
                color: const Color(0xFFE5484D),
                title: s('add_listing.title_and_description'),
                children: [
                  _text(
                    _title,
                    s('add_listing.title_field'),
                    required: true,
                    icon: CupertinoIcons.textformat,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _generateDescription,
                      icon: const Icon(CupertinoIcons.sparkles, size: 18),
                      label: Text(s('add_listing.generate_description')),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _text(_desc, s('estate.description'), maxLines: 6),
                ],
              ),

              _sectionCard(
                icon: CupertinoIcons.money_dollar_circle_fill,
                color: AppColors.primaryDeep,
                title: s('add_listing.price_and_contact'),
                children: [
                  _text(
                    _price,
                    s('add_listing.price_usd'),
                    required: true,
                    number: true,
                    decimal: true,
                    icon: CupertinoIcons.money_dollar,
                  ),
                  _text(
                    _phone,
                    s('auth.phone'),
                    required: true,
                    icon: CupertinoIcons.phone,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, context.bottomBarPadding),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: CupertinoButton(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            padding: EdgeInsets.zero,
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const CupertinoActivityIndicator(
                    color: Colors.white,
                    radius: 10,
                  )
                : Text(
                    s('common.save'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: -0.3,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Har bir bo'lim endi alohida, ikonkali karta — avvalgi "1. 2. 3."
  /// oddiy matn sarlavhalar bir-biriga o'xshab, ko'zga tashlanmasdi.
  Widget _sectionCard({
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> children,
    bool required = false,
    bool dense = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(dense ? 16 : 18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
              ),
              if (required)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    ref.read(stringsProvider)('add_listing.required_badge'),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: dense ? 14 : 18),
          ...children,
        ],
      ),
    );
  }

  Widget _photosGrid() {
    final s = ref.read(stringsProvider);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < _images.length; i++)
          _ImageThumb(
            s: s,
            file: _images[i],
            isMain: i == 0,
            onRemove: () => setState(() => _images.removeAt(i)),
          ),
        AppPressable(
          onTap: () async {
            HapticFeedback.lightImpact();
            final source = await pushPhotoSourcePicker(
              context,
              title: ref.read(stringsProvider)('add_listing.add_photo'),
            );
            if (source == ImageSource.gallery) {
              _pickImages();
            } else if (source == ImageSource.camera) {
              _takePhoto();
            }
          },
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.4,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  CupertinoIcons.camera_fill,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  s('add_listing.add_short'),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: context.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _amenity(
    IconData icon,
    String label,
    List<String> options,
    String? value,
    ValueChanged<String?> onChanged, {
    bool isLast = false,
  }) {
    return Container(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14, top: isLast ? 0 : 0),
      margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: context.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (o) => AppleFilterChip(
                    label: o,
                    selected: value == o,
                    onTap: () => onChanged(value == o ? null : o),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _text(
    TextEditingController c,
    String label, {
    bool required = false,
    bool number = false,
    bool decimal = false,
    int maxLines = 1,
    IconData? icon,
  }) {
    // Yorliq maydon ustida matn sifatida: floating label maydon chetiga
    // chiqib, matnni kesib qo'yardi.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            required ? '$label *' : label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.muted,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            maxLines: maxLines,
            keyboardType: number
                ? TextInputType.numberWithOptions(decimal: decimal)
                : TextInputType.text,
            inputFormatters: number
                ? [
                    FilteringTextInputFormatter.allow(
                      decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
                    ),
                  ]
                : null,
            decoration: InputDecoration(
              prefixIcon: icon != null ? Icon(icon, size: 20) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _seg({
    required String label,
    required String value,
    required Map<String, String> options,
    required ValueChanged<String> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: context.muted,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<String>(
            groupValue: value,
            backgroundColor: isDark
                ? const Color(0xFF2C2C2E)
                : const Color(0xFFE5E5EA).withValues(alpha: 0.7),
            thumbColor: isDark ? const Color(0xFF3A3A3C) : Colors.white,
            children: options.map(
              (k, v) => MapEntry(
                k,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Text(
                    v,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            onValueChanged: (val) {
              if (val != null) {
                HapticFeedback.selectionClick();
                onChanged(val);
              }
            },
          ),
        ),
      ],
    );
  }
}

/// Sahifa tepasidagi brend gradienti — kontekst beradi va boshqa
/// "usta bo'lish" kabi sahifalar bilan vizual izchillikni saqlaydi.
class _Hero extends StatelessWidget {
  const _Hero({required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              AppIllustrations.realEstate,
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s('estate.add'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  s('add_listing.subtitle'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12,
                    height: 1.35,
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

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({
    required this.s,
    required this.file,
    required this.isMain,
    required this.onRemove,
  });
  final AppStrings s;
  final XFile file;
  final bool isMain;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: FutureBuilder<Uint8List>(
            future: file.readAsBytes(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return Container(width: 88, height: 88, color: context.border);
              }
              return Image.memory(
                snap.data!,
                width: 88,
                height: 88,
                fit: BoxFit.cover,
              );
            },
          ),
        ),
        if (isMain)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                s('add_listing.main_badge'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        Positioned(
          right: 2,
          top: 2,
          child: AppPressable(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Tooltip(
                message: s('add_listing.remove_photo'),
                child: const Icon(
                  CupertinoIcons.xmark,
                  color: Colors.white,
                  size: 11,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
