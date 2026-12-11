import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/location_picker.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/error_reporter.dart';
import '../../../core/utils/geocode.dart';
import '../../../core/utils/thousands_formatter.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../auth/auth_repository.dart';
import '../../map/regions_data.dart';
import '../drafts_repository.dart';
import '../real_estate_model.dart';
import '../real_estate_repository.dart';
import 'add_listing_amenities.dart';
import 'location_point_picker_page.dart';

part 'add_listing_fields.dart';
part 'add_listing_widgets.dart';

class AddListingPage extends ConsumerStatefulWidget {
  const AddListingPage({super.key, this.editing});

  /// Berilsa — tahrirlash rejimi (`PATCH /real-estates/{id}`).
  final RealEstate? editing;

  @override
  ConsumerState<AddListingPage> createState() => _AddListingPageState();
}

class _AddListingPageState extends ConsumerState<AddListingPage>
    with FieldErrors {
  final Map<Object, GlobalKey> _fieldKeys = {};

  GlobalKey _keyFor(Object field) => _fieldKeys[field] ??= GlobalKey();

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _priceDesc = TextEditingController();
  final _area = TextEditingController();
  final _livingArea = TextEditingController();
  final _rooms = TextEditingController(text: '1');
  final _floor = TextEditingController();
  final _totalFloors = TextEditingController();
  final _plotSize = TextEditingController();
  final _phone = TextEditingController();

  String _deal = 'SALE';

  String _postedBy = 'OWNER';

  String _buildingCondition = 'NEW';
  bool get _hasBuilding => _category.propertyType != 'LAND';
  PropertyCategory _category = propertyCategories.first;

  /// Narx valyutasi: `USD` | `UZS` (server 26.11 dan qabul qiladi).
  String _currency = 'USD';
  int? _locationId;
  String? _locationName;
  LatLng? _point;

  /// Qulayliklar bloki boshida yig'ilgan — forma qisqaroq ko'rinsin.
  bool _amenitiesOpen = false;

  String? _repair,
      _gas,
      _heating,
      _sewage,
      _water,
      _electricity,
      _parking,
      _buildingType;

  final List<XFile> _images = [];

  /// Tahrirlash: serverdagi rasmlar va o'chirishga belgilanganlari.
  final List<PropertyMedia> _existing = [];
  final Set<int> _removedMedia = {};
  bool get _isEdit => widget.editing != null;
  int get _photoCount =>
      _images.length +
      _existing.where((m) => !_removedMedia.contains(m.id)).length;
  bool _busy = false;
  int _uploaded = 0;
  static const _maxImages = 15;

  bool get _isHouseLike =>
      _category.propertyType == 'HOUSE' || _category.propertyType == 'DACHA';

  static const _draftPrefix = 'add_listing_draft_';
  String? _cloudDraftId;
  bool _submitted = false;
  Future<void>? _pendingCloudSave;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      _prefill(e);
    } else {
      _loadDraft();
    }
  }

  /// Tahrirlash: forma mavjud e'lon qiymatlari bilan to'ldiriladi.
  void _prefill(RealEstate e) {
    _title.text = e.title;
    _desc.text = e.description ?? '';
    _price.text = groupThousands(digitsOf(e.price.round().toString()));
    _priceDesc.text = e.priceNote ?? '';
    if (e.areaSize > 0) _area.text = _numText(e.areaSize);
    _rooms.text = '${e.roomCount}';
    if (e.floor != null) _floor.text = '${e.floor}';
    if (e.totalFloors != null) _totalFloors.text = '${e.totalFloors}';
    if ((e.plotSize ?? 0) > 0) _plotSize.text = _numText(e.plotSize!);
    _phone.text = e.contactPhone;
    _deal = e.dealType;
    _currency = e.currency == 'UZS' ? 'UZS' : 'USD';
    _postedBy = e.postedBy ?? 'OWNER';
    _buildingCondition = e.buildingCondition ?? 'NEW';
    _category = propertyCategories.firstWhere(
      (c) => c.propertyType == e.propertyType,
      orElse: () => propertyCategories.first,
    );
    _locationId = e.location?.id;
    _locationName = e.location?.name;
    if (e.latitude != null && e.longitude != null) {
      _point = LatLng(e.latitude!, e.longitude!);
    }
    _existing.addAll(e.media.where((m) => !m.isVideo));
  }

  static String _numText(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> _loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final title = prefs.getString('${_draftPrefix}title');
      if (title != null && title.isNotEmpty && _title.text.isEmpty) {
        setState(() {
          _title.text = title;
          _desc.text = prefs.getString('${_draftPrefix}desc') ?? '';
          _price.text = groupThousands(
            digitsOf(prefs.getString('${_draftPrefix}price') ?? ''),
          );
          _priceDesc.text = prefs.getString('${_draftPrefix}priceDesc') ?? '';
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
      } else if (ref.read(isAuthenticatedProvider)) {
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
              _price.text = groupThousands(
                digitsOf(d['price'].toString().split('.').first),
              );
            }
            if (d['priceDesc'] != null) {
              _priceDesc.text = d['priceDesc'].toString();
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
    } catch (e, st) {
      reportError(e, st, 'addListing.restoreDraft');
    }
    final myPhone = ref.read(currentUserProvider)?.phone ?? '';
    if (mounted && _phone.text.trim().isEmpty && myPhone.isNotEmpty) {
      setState(() => _phone.text = prettyPhone(myPhone));
    }
  }

  /// Chiqishda ogohlantirish kerakmi: rasm, manzil va boshqa maydonlar
  /// qoralamaga to'liq kirmaydi, shuning uchun so'raymiz.
  bool _isDirty() =>
      !_submitted &&
      (_isEdit ||
          _title.text.trim().isNotEmpty ||
          _desc.text.trim().isNotEmpty ||
          _price.text.trim().isNotEmpty ||
          _area.text.trim().isNotEmpty ||
          _images.isNotEmpty ||
          _point != null ||
          _locationId != null);

  void _saveDraft() {
    if (_submitted || _isEdit) return;
    final title = _title.text;
    final desc = _desc.text;
    final price = _price.text;
    final priceDesc = _priceDesc.text;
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
          prefs.setString('${_draftPrefix}priceDesc', priceDesc);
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
      _pendingCloudSave = _saveCloudDraft(ref.read(draftsRepositoryProvider), {
        'title': title,
        'description': desc,
        'price': price,
        'priceDesc': priceDesc,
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
        'priceDesc',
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
    } catch (e, st) {
      reportError(e, st, 'addListing.clearDraft');
    }
  }

  @override
  void dispose() {
    _saveDraft();
    for (final c in [
      _title,
      _desc,
      _price,
      _priceDesc,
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
      final picked = await ImagePicker().pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (picked.isEmpty) return;
      clearFieldError(#images);
      final room = _maxImages - _images.length;
      if (picked.length > room && mounted) {
        showAppToast(
          context,
          ref
              .read(stringsProvider)('add_listing.max_photos')
              .replaceAll('{n}', '$_maxImages'),
        );
      }
      if (room <= 0) return;
      setState(() => _images.addAll(picked.take(room)));
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('add_listing.pick_image_failed'),
          ),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    final s = ref.read(stringsProvider);
    if (_photoCount >= _maxImages) {
      showAppToast(
        context,
        s('add_listing.max_photos').replaceAll('{n}', '$_maxImages'),
      );
      return;
    }
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (shot != null) {
        clearFieldError(#images);
        setState(() => _images.add(shot));
      }
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('add_listing.camera_failed')));
      }
    }
  }

  Future<void> _pickPoint() async {
    final s = ref.read(stringsProvider);
    // Hudud tanlanmasa xarita Toshkentda ochilib, nuqta boshqa viloyatga
    // tushib qolardi (test ishida "Chust" + Toshkentdagi nuqta).
    if ((_locationName ?? '').trim().isEmpty) {
      showFieldError(#location, s('add_listing.select_region_first'));
      return;
    }
    // Tanlangan tuman markazi (geokoder), bo'lmasa viloyat markazi.
    final center =
        await AreaGeocoder.instance.center(_locationName) ??
        regionCenterFor(_locationName);
    if (!mounted) return;
    final p = await LocationPointPickerPage.show(
      context,
      initial: _point,
      approximate: _point == null ? center : null,
    );
    if (p != null) {
      clearFieldError(#point);
      setState(() => _point = p);
      if (center != null &&
          const Distance().as(LengthUnit.Kilometer, center, p) > 80 &&
          mounted) {
        showAppToast(context, s('add_listing.point_far'));
      }
    }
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

  /// Barcha xatolar (tartib bo'yicha) — har maydon uchun bittadan.
  List<(Object, String)> _validateAll() {
    final s = ref.read(stringsProvider);
    final out = <(Object, String)>[];
    if (_locationId == null) {
      out.add((#location, s('add_listing.select_region')));
    }
    if (_point == null) {
      out.add((#point, s('add_listing.mark_point_required')));
    }
    final area = num.tryParse(_area.text);
    if (area == null || area <= 0) {
      out.add((_area, s('add_listing.enter_area')));
    } else if (area < 5 || area > 100000) {
      out.add((_area, s('add_listing.area_out_of_range')));
    }
    final rooms = int.tryParse(_rooms.text);
    if (rooms == null) {
      out.add((_rooms, s('add_listing.enter_rooms')));
    } else if (rooms < 0 || rooms > 50) {
      out.add((_rooms, s('add_listing.rooms_out_of_range')));
    }
    final floor = int.tryParse(_floor.text);
    final total = int.tryParse(_totalFloors.text);
    if (_floor.text.isNotEmpty && floor == null) {
      out.add((_floor, s('add_listing.enter_floor_valid')));
    } else if (floor != null && total != null && floor > total) {
      out.add((_floor, s('add_listing.floor_gt_total')));
    }
    if (_totalFloors.text.isNotEmpty && total == null) {
      out.add((_totalFloors, s('add_listing.enter_total_floors_valid')));
    }
    if (_photoCount == 0) {
      out.add((#images, s('add_listing.add_at_least_one_photo')));
    }
    if (_title.text.trim().isEmpty) {
      out.add((_title, s('add_listing.enter_title')));
    } else if (!RegExp(
      r'^[\p{L}\p{N}"«(]',
      unicode: true,
    ).hasMatch(_title.text.trim())) {
      out.add((_title, s('add_listing.title_starts_with_letter')));
    }
    if (num.tryParse(digitsOf(_price.text)) == null ||
        num.parse(digitsOf(_price.text)) <= 0) {
      out.add((_price, s('add_listing.enter_price')));
    }
    if (normalizePhone(_phone.text).isEmpty ||
        !isValidPhone(normalizePhone(_phone.text))) {
      out.add((_phone, s('become_master.enter_phone_valid')));
    }
    return out;
  }

  Map<String, dynamic> _body() => {
    'title': _title.text.trim(),
    'description': _desc.text.trim(),
    'price': num.parse(digitsOf(_price.text)),
    'currency': _currency,
    // Yangi e'londa bo'sh bo'lsa, tahrirda o'zgarmagan bo'lsa yuborilmaydi.
    if (_priceDesc.text.trim() != (widget.editing?.priceNote ?? ''))
      'priceDesc': _priceDesc.text.trim(),
    'propertyType': _category.propertyType,
    'dealType': _deal,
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
  };

  /// Tahrirlash: maydonlar PATCH, o'chirilgan rasmlar DELETE, yangilari upload.
  Future<void> _saveEdit() async {
    final e = widget.editing!;
    final repo = ref.read(realEstateRepositoryProvider);
    final s = ref.read(stringsProvider);
    setState(() => _busy = true);
    var failed = 0;
    try {
      await repo.update(e.id, _body());
      for (final id in _removedMedia) {
        try {
          await repo.deleteMedia(e.id, id);
        } catch (_) {
          failed++;
        }
      }
      for (final f in _images) {
        try {
          await repo.uploadImage(e.id, await f.readAsBytes(), f.name);
        } catch (_) {
          failed++;
        }
      }
      _submitted = true;
      ref.invalidate(realEstateDetailProvider(e.id));
      ref.read(estatesVersionProvider.notifier).bump();
      if (!mounted) return;
      showAppToast(
        context,
        failed == 0
            ? s('estate.edit_saved')
            : '${s('estate.edit_saved')} · '
                  '${s('add_listing.photos_failed').replaceAll('{n}', '$failed')}',
      );
      context.pop(true);
    } on ApiException catch (err) {
      if (mounted) unawaited(showAppErrorDialog(context, err.message));
    } catch (_) {
      if (mounted) {
        unawaited(showAppErrorDialog(context, s('common.error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final errors = _validateAll();
    if (errors.isNotEmpty) {
      // Hamma majburiy maydon birdan belgilanadi, sahifa birinchisiga suriladi.
      showFieldErrors(errors);
      final (field, _) = errors.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _fieldKeys[field]?.currentContext;
        if (ctx != null && ctx.mounted) {
          unawaited(
            Scrollable.ensureVisible(
              ctx,
              alignment: 0.2,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
            ),
          );
        }
      });
      return;
    }
    if (_isEdit) return _saveEdit();
    setState(() {
      _busy = true;
      _uploaded = 0;
    });
    var failed = 0;
    try {
      final firstImage = _images.first;
      final firstBytes = await firstImage.readAsBytes();

      final created = await ref
          .read(realEstateRepositoryProvider)
          .create(
            {..._body(), 'sellerType': 'INDIVIDUAL'},
            fileBytes: firstBytes,
            filename: firstImage.name,
          );

      if (mounted) setState(() => _uploaded = 1);
      for (var i = 1; i < _images.length; i++) {
        try {
          final bytes = await _images[i].readAsBytes();
          await ref
              .read(realEstateRepositoryProvider)
              .uploadImage(created.id, bytes, _images[i].name);
        } catch (_) {
          failed++;
        }
        if (mounted) setState(() => _uploaded = i + 1);
      }

      _submitted = true;
      await _clearDraft();
      if (!mounted) return;
      final s = ref.read(stringsProvider);
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('become_master.congrats_title')),
          content: Text(
            failed == 0
                ? s('add_listing.posted_success')
                : '${s('add_listing.posted_success')}\n\n'
                      '${s('add_listing.photos_failed').replaceAll('{n}', '$failed')}',
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      // Joylangan e'lon holatini (moderatsiyada) ko'rishi uchun — "Mening
      // e'lonlarim"ga, bosh sahifaga emas.
      ref.read(estatesVersionProvider.notifier).bump();
      if (mounted) context.pushReplacement('${Routes.estates}?mine=1');
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) {
        unawaited(
          showAppErrorDialog(
            context,
            ref.read(stringsProvider)('common.error'),
          ),
        );
      }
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
        appBar: AppBar(title: Text(s(_isEdit ? 'estate.edit' : 'estate.add'))),
        body: EmptyView(
          icon: CupertinoIcons.lock_shield_fill,
          imagePath: CupertinoIcons.lock_shield_fill,
          message: s('auth.gate_listing'),
          action: EmptyAction(
            label: s('auth.login'),
            onTap: () => context.push(Routes.login),
          ),
        ),
      );
    }

    return UnsavedChangesScope(
      isDirty: _isDirty,
      child: Scaffold(
        appBar: AppBar(title: Text(s(_isEdit ? 'estate.edit' : 'estate.add'))),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(20000),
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
                      onChanged: (v) => setState(() {
                        _deal = v;
                        // Sotuvda "Sutkalik ijara" ma'nosiz — boshqasiga o'tamiz.
                        if (v == 'SALE' && _category.rentOnly) {
                          _category = propertyCategories.first;
                          _buildingCondition = 'NEW';
                        }
                      }),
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
                        onChanged: (v) => setState(() {
                          _buildingCondition = v;
                          final apt = _category.propertyType;
                          if (v == 'NEW' && apt == 'APARTMENT') {
                            _category = propertyCategories.firstWhere(
                              (c) => c.propertyType == 'NEW_BUILDING',
                            );
                          } else if (v == 'SECONDARY' &&
                              apt == 'NEW_BUILDING') {
                            _category = propertyCategories.firstWhere(
                              (c) => c.propertyType == 'APARTMENT',
                            );
                          }
                        }),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      s('add_listing.property_category'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.footnote,
                        color: context.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: propertyCategories
                          .where((c) => _deal == 'RENT' || !c.rentOnly)
                          .map(
                            (c) => AppleFilterChip(
                              label: s('add_listing.${c.key}'),
                              selected: _category.label == c.label,
                              onTap: () => setState(() {
                                _category = c;
                                if (c.propertyType == 'NEW_BUILDING') {
                                  _buildingCondition = 'NEW';
                                } else if (c.propertyType == 'APARTMENT') {
                                  _buildingCondition = 'SECONDARY';
                                }
                              }),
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
                      key: _keyFor(#location),
                      hasError: errorOf(#location) != null,
                      locationId: _locationId,
                      required: true,
                      onChanged: (l) {
                        clearFieldError(#location);
                        setState(() {
                          _locationId = l.id;
                          _locationName = l.name;
                        });
                      },
                    ),
                    FieldErrorText(errorOf(#location)),
                    const SizedBox(height: 12),
                    Text(
                      s('add_listing.exact_map_point'),
                      style: TextStyle(
                        fontSize: AppFontSize.caption,
                        fontWeight: FontWeight.w700,
                        color: context.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppPressable(
                      key: _keyFor(#point),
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
                          border: errorOf(#point) != null
                              ? Border.all(color: AppColors.danger, width: 1.2)
                              : null,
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
                                    : s('add_listing.point_marked'),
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
                    FieldErrorText(errorOf(#point)),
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
                  icon: CupertinoIcons.photo_fill_on_rectangle_fill,
                  color: const Color(0xFF10B782),
                  title: s('add_listing.photos'),
                  required: true,
                  children: [
                    KeyedSubtree(key: _keyFor(#images), child: _photosGrid()),
                    FieldErrorText(errorOf(#images)),
                  ],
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
                      icon: CupertinoIcons.pencil,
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
                    _seg(
                      label: s('add_listing.currency'),
                      value: _currency,
                      options: const {'USD': 'USD (\$)', 'UZS': 'So‘m'},
                      onChanged: (v) => setState(() => _currency = v),
                    ),
                    const SizedBox(height: 12),
                    _text(
                      _price,
                      _currency == 'UZS'
                          ? s('add_listing.price_uzs')
                          : s('add_listing.price_usd'),
                      required: true,
                      number: true,
                      grouped: true,
                      icon: _currency == 'UZS'
                          ? CupertinoIcons.tag
                          : CupertinoIcons.money_dollar,
                    ),
                    _text(
                      _priceDesc,
                      s('add_listing.price_note'),
                      hint: s('add_listing.price_note_hint'),
                      maxLength: 120,
                      icon: CupertinoIcons.text_bubble,
                    ),
                    _text(
                      _phone,
                      s('auth.phone'),
                      required: true,
                      icon: CupertinoIcons.phone,
                      autofill: AutofillHints.telephoneNumber,
                      action: TextInputAction.done,
                      keyboard: TextInputType.phone,
                    ),
                  ],
                ),

                _sectionCard(
                  icon: CupertinoIcons.slider_horizontal_3,
                  color: const Color(0xFF7F4DFF),
                  title: s('add_listing.amenities'),
                  dense: true,
                  children: [
                    if (!_amenitiesOpen)
                      _expandAmenities(s)
                    else ...[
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
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CupertinoActivityIndicator(color: Colors.white),
                        if (_uploaded > 0 && _images.length > 1) ...[
                          const SizedBox(width: 10),
                          Text(
                            s('add_listing.uploading_photos')
                                .replaceAll('{done}', '$_uploaded')
                                .replaceAll('{total}', '${_images.length}'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    )
                  : Text(
                      s(_isEdit ? 'estate.edit_save' : 'add_listing.publish'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFontSize.callout,
                        letterSpacing: -0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// Yig'ilgan qulayliklar: nechta tanlangani va ochish tugmasi.
  Widget _expandAmenities(AppStrings s) {
    final picked = [
      _repair,
      _gas,
      _heating,
      _water,
      _sewage,
      _electricity,
      _parking,
      _buildingType,
    ].where((v) => v != null).length;
    return AppPressable(
      onTap: () => setState(() => _amenitiesOpen = true),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                picked == 0
                    ? s('add_listing.amenities_optional')
                    : s(
                        'add_listing.amenities_picked',
                      ).replaceAll('{n}', '$picked'),
                style: TextStyle(color: context.muted),
              ),
            ),
            Text(
              s('add_listing.amenities_open'),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_down,
              size: 16,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photosGrid() {
    final s = ref.read(stringsProvider);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final m in _existing)
          if (!_removedMedia.contains(m.id))
            _ImageThumb(
              s: s,
              url: m.fullUrl,
              isMain: m.isMain,
              onRemove: () => setState(() => _removedMedia.add(m.id)),
            ),
        for (var i = 0; i < _images.length; i++)
          _ImageThumb(
            s: s,
            file: _images[i],
            isMain: !_isEdit && i == 0,
            onRemove: () => setState(() => _images.removeAt(i)),
          ),
        AppPressable(
          onTap: () async {
            unawaited(HapticFeedback.lightImpact());
            final source = await pushPhotoSourcePicker(
              context,
              title: ref.read(stringsProvider)('add_listing.add_photo'),
            );
            if (source == ImageSource.gallery) {
              unawaited(_pickImages());
            } else if (source == ImageSource.camera) {
              unawaited(_takePhoto());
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
                    fontSize: AppFontSize.caption2,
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
}
