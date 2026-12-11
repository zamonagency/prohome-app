import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/router.dart';
import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_back_button.dart';
import '../../../common/widgets/common.dart';
import '../../../common/widgets/location_picker.dart';
import '../../../common/widgets/photo_source_sheet.dart';
import '../../../common/widgets/state_views.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/geocode.dart';
import '../../../core/utils/thousands_formatter.dart';
import '../../../l10n/strings.dart';
import '../../auth/auth_controller.dart';
import '../../auth/auth_repository.dart';
import '../../map/regions_data.dart';
import '../../masters/master_model.dart';
import '../../masters/master_repository.dart';
import '../../masters/widgets/skill_pickers.dart';
import '../../realestate/view/location_point_picker_page.dart';
import '../job_repository.dart';

/// "Ish e'lonini joylash" — `POST /jobs` (multipart, first image required)
/// followed by `POST /jobs/{id}/images` for the remaining photos.
class AddJobPage extends ConsumerStatefulWidget {
  const AddJobPage({super.key});

  @override
  ConsumerState<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends ConsumerState<AddJobPage> with FieldErrors {
  static const _maxImages = 8;

  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  SkillType? _skillType;
  final Set<int> _skillIds = {};
  bool _remote = false;

  /// Byudjet valyutasi (backend 30.11: UZS | USD, standart UZS).
  String _currency = 'UZS';
  int? _locationId;
  String? _locationName;
  LatLng? _point;
  final List<XFile> _images = [];

  bool _busy = false;
  int _uploaded = 0;
  bool _submitted = false;

  final Map<Object, GlobalKey> _keys = {};
  GlobalKey _keyFor(Object f) => _keys.putIfAbsent(f, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _prefillPhone(ref.read(currentUserProvider)?.phone);
    // Opened cold from a link the profile may still be loading.
    ref.listenManual(currentUserProvider, (_, u) => _prefillPhone(u?.phone));
  }

  void _prefillPhone(String? phone) {
    if ((phone ?? '').isNotEmpty && _phone.text.trim().isEmpty) {
      _phone.text = prettyPhone(phone!);
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _desc, _price, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isDirty() =>
      !_submitted &&
      (_title.text.trim().isNotEmpty ||
          _desc.text.trim().isNotEmpty ||
          _price.text.isNotEmpty ||
          _skillType != null ||
          _images.isNotEmpty ||
          _point != null);

  // ---------------------------------------------------------------- photos

  void _maxToast() => showAppToast(
    context,
    ref
        .read(stringsProvider)('add_listing.max_photos')
        .replaceAll('{n}', '$_maxImages'),
  );

  Future<void> _addPhoto() async {
    unawaited(HapticFeedback.lightImpact());
    final s = ref.read(stringsProvider);
    if (_images.length >= _maxImages) return _maxToast();
    final source = await pushPhotoSourcePicker(
      context,
      title: s('add_listing.add_photo'),
    );
    if (source == null || !mounted) return;
    try {
      if (source == ImageSource.gallery) {
        final picked = await ImagePicker().pickMultiImage(
          imageQuality: 85,
          maxWidth: 1920,
          maxHeight: 1920,
        );
        if (picked.isEmpty || !mounted) return;
        final room = _maxImages - _images.length;
        if (picked.length > room) _maxToast();
        clearFieldError(#images);
        setState(() => _images.addAll(picked.take(room)));
      } else {
        final shot = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1920,
          maxHeight: 1920,
        );
        if (shot == null || !mounted) return;
        clearFieldError(#images);
        setState(() => _images.add(shot));
      }
    } catch (_) {
      if (!mounted) return;
      unawaited(
        showAppErrorDialog(
          context,
          s(
            source == ImageSource.camera
                ? 'add_listing.camera_failed'
                : 'add_listing.pick_image_failed',
          ),
        ),
      );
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

  // ---------------------------------------------------------------- submit

  (Object, String)? _validate() {
    final s = ref.read(stringsProvider);
    final title = _title.text.trim();
    if (title.length < 3) return (_title, s('add_listing.enter_title'));
    if (!RegExp(r'^[\p{L}\p{N}"«(]', unicode: true).hasMatch(title)) {
      return (_title, s('add_listing.title_starts_with_letter'));
    }
    if (_desc.text.trim().length < 10) {
      return (_desc, s('jobs.enter_description'));
    }
    if (_skillType == null) {
      return (#skillType, s('become_master.select_specialization'));
    }
    final phone = normalizePhone(_phone.text);
    if (phone.isEmpty || !isValidPhone(phone)) {
      return (_phone, s('become_master.enter_phone_valid'));
    }
    if (!_remote) {
      if (_locationId == null) {
        return (#location, s('add_listing.select_region'));
      }
      if (_point == null) return (#point, s('add_listing.mark_point_required'));
    }
    if (_images.isEmpty) {
      return (#images, s('add_listing.add_at_least_one_photo'));
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final err = _validate();
    if (err != null) {
      final (field, message) = err;
      showFieldError(field, message);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _keys[field]?.currentContext;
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
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _busy = true;
      _uploaded = 0;
    });
    final repo = ref.read(jobRepositoryProvider);
    final s = ref.read(stringsProvider);
    var failed = 0;
    try {
      final first = _images.first;
      final price = num.tryParse(digitsOf(_price.text));
      final address = _address.text.trim();
      final created = await repo.create(
        {
          'title': _title.text.trim(),
          'description': _desc.text.trim(),
          'contactPhone': normalizePhone(_phone.text),
          'skillTypeId': _skillType!.id,
          if (_skillIds.isNotEmpty) 'skillIds': _skillIds.toList(),
          if (price != null && price > 0) 'price': price,
          if (price != null && price > 0) 'currency': _currency,
          'isRemote': _remote,
          if (!_remote) ...{
            'locationId': _locationId,
            'latitude': _point!.latitude,
            'longitude': _point!.longitude,
            'address': address.isNotEmpty ? address : (_locationName ?? ''),
          },
        },
        fileBytes: await first.readAsBytes(),
        filename: first.name,
      );
      if (mounted) setState(() => _uploaded = 1);
      for (var i = 1; i < _images.length; i++) {
        try {
          await repo.uploadImage(
            created.id,
            await _images[i].readAsBytes(),
            _images[i].name,
          );
        } catch (_) {
          failed++;
        }
        if (mounted) setState(() => _uploaded = i + 1);
      }
      _submitted = true;
      if (!mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('become_master.congrats_title')),
          content: Text(
            failed == 0
                ? s('jobs.posted_success')
                : '${s('jobs.posted_success')}\n\n'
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
      if (!mounted) return;
      context.pushReplacement(Routes.job(created.id));
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------------------- UI

  Widget _label(String text, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      required ? '$text *' : text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: AppFontSize.footnote,
        color: context.muted,
      ),
    ),
  );

  Widget _card(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: context.border.withValues(alpha: context.isDark ? 0.35 : 0.65),
        width: 0.5,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _field(
    TextEditingController c,
    String label, {
    bool required = false,
    String? hint,
    int minLines = 1,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    IconData? icon,
    String? helper,
  }) => Padding(
    key: _keyFor(c),
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextField(
          controller: c,
          minLines: maxLines > 1 ? minLines : null,
          maxLines: maxLines > 1 ? null : 1,
          maxLength: maxLength,
          keyboardType:
              keyboard ??
              (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
          inputFormatters: formatters,
          textCapitalization: keyboard == null
              ? TextCapitalization.sentences
              : TextCapitalization.none,
          textInputAction: maxLines > 1
              ? TextInputAction.newline
              : TextInputAction.next,
          onChanged: (_) => clearFieldError(c),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            errorText: errorOf(c),
            prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          ),
        ),
      ],
    ),
  );

  Widget _pointTile(AppStrings s) {
    final hasError = errorOf(#point) != null;
    return AppPressable(
      key: _keyFor(#point),
      onTap: _pickPoint,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.isDark
              ? AppColors.darkSurfaceAlt
              : const Color(0xFFF1F3F6),
          borderRadius: BorderRadius.circular(16),
          border: hasError
              ? Border.all(color: AppColors.danger, width: 1.2)
              : null,
        ),
        child: Row(
          children: [
            Icon(CupertinoIcons.map_fill, size: 18, color: context.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _point == null
                    ? s('add_listing.tap_to_pick_on_map')
                    : s('add_listing.point_marked'),
                style: TextStyle(
                  color: _point == null ? context.muted : null,
                  fontWeight: _point == null
                      ? FontWeight.w500
                      : FontWeight.w700,
                ),
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 16, color: context.muted),
          ],
        ),
      ),
    );
  }

  Widget _photos(AppStrings s) => Wrap(
    key: _keyFor(#images),
    spacing: 10,
    runSpacing: 10,
    children: [
      for (var i = 0; i < _images.length; i++)
        _Thumb(
          file: _images[i],
          badge: i == 0 ? s('add_listing.main_badge') : null,
          onRemove: () => setState(() => _images.removeAt(i)),
        ),
      if (_images.length < _maxImages)
        AppPressable(
          onTap: _addPhoto,
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: errorOf(#images) != null
                    ? AppColors.danger
                    : AppColors.primary.withValues(alpha: 0.35),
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

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    if (!ref.watch(isAuthenticatedProvider)) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(s('jobs.add')),
        ),
        body: EmptyView(
          icon: CupertinoIcons.lock_shield_fill,
          imagePath: CupertinoIcons.lock_shield_fill,
          message: s('auth.gate_job'),
          action: EmptyAction(
            label: s('auth.login'),
            onTap: () => context.push(Routes.login),
          ),
        ),
      );
    }
    final skillTypes = ref.watch(skillTypesProvider);

    return UnsavedChangesScope(
      isDirty: _isDirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(s('jobs.add')),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(20000),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
              children: [
                _card([
                  _field(
                    _title,
                    s('add_listing.title_field'),
                    required: true,
                    hint: s('jobs.title_hint'),
                    maxLength: 120,
                  ),
                  _field(
                    _desc,
                    s('estate.description'),
                    required: true,
                    hint: s('jobs.desc_hint'),
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 2000,
                  ),
                ]),
                _card([
                  _label(s('jobs.specialization'), required: true),
                  KeyedSubtree(
                    key: _keyFor(#skillType),
                    child: skillTypes.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CupertinoActivityIndicator()),
                      ),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (list) => SkillTypeSelector(
                        s: s,
                        selected: _skillType,
                        types: list,
                        onSelected: (v) {
                          clearFieldError(#skillType);
                          setState(() {
                            _skillType = v;
                            _skillIds.clear();
                          });
                        },
                      ),
                    ),
                  ),
                  FieldErrorText(errorOf(#skillType)),
                  const SizedBox(height: 12),
                  if (_skillType != null)
                    SkillPicker(
                      typeId: _skillType!.id,
                      selected: _skillIds,
                      onChanged: (ids) => setState(
                        () => _skillIds
                          ..clear()
                          ..addAll(ids),
                      ),
                    )
                  else
                    SkillPickerPlaceholder(s: s),
                ]),
                _card([
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<String>(
                      groupValue: _currency,
                      thumbColor: AppColors.primary,
                      onValueChanged: (v) {
                        if (v != null) setState(() => _currency = v);
                      },
                      children: {
                        for (final (k, label) in [
                          ('UZS', s('common.sum')),
                          ('USD', r'USD ($)'),
                        ])
                          k: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: k == _currency ? Colors.white : null,
                              ),
                            ),
                          ),
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _price,
                    _currency == 'USD'
                        ? '${s('job.budget')} (USD)'
                        : s('job.budget_sum'),
                    hint: s('job.negotiable'),
                    helper: s('jobs.budget_hint'),
                    keyboard: TextInputType.number,
                    formatters: const [ThousandsFormatter()],
                    icon: CupertinoIcons.money_dollar_circle,
                  ),
                  _field(
                    _phone,
                    s('auth.phone'),
                    required: true,
                    keyboard: TextInputType.phone,
                    icon: CupertinoIcons.phone,
                  ),
                ]),
                _card([
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _remote,
                    title: Text(
                      s('jobs.remote'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      s('jobs.remote_hint'),
                      style: TextStyle(
                        color: context.muted,
                        fontSize: AppFontSize.caption,
                      ),
                    ),
                    onChanged: (v) {
                      clearFieldErrors();
                      setState(() => _remote = v);
                    },
                  ),
                  if (!_remote) ...[
                    const SizedBox(height: 8),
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
                    _field(
                      _address,
                      s('add_listing.address'),
                      hint: s('jobs.address_hint'),
                    ),
                    _label(s('add_listing.exact_map_point')),
                    _pointTile(s),
                    FieldErrorText(errorOf(#point)),
                  ],
                ]),
                _card([
                  _label(s('jobs.photos'), required: true),
                  Text(
                    s('jobs.photos_hint'),
                    style: TextStyle(
                      color: context.muted,
                      fontSize: AppFontSize.caption,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _photos(s),
                  FieldErrorText(errorOf(#images)),
                ]),
                const SizedBox(height: 6),
                SizedBox(
                  height: 54,
                  child: CupertinoButton(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                    padding: EdgeInsets.zero,
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CupertinoActivityIndicator(
                                color: Colors.white,
                              ),
                              if (_images.length > 1) ...[
                                const SizedBox(width: 10),
                                Text(
                                  s('add_listing.uploading_photos')
                                      .replaceAll('{done}', '$_uploaded')
                                      .replaceAll(
                                        '{total}',
                                        '${_images.length}',
                                      ),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ],
                          )
                        : Text(
                            s('add_listing.publish'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppFontSize.callout,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.file, required this.onRemove, this.badge});
  final XFile file;
  final String? badge;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: FutureBuilder<Uint8List>(
            future: file.readAsBytes(),
            builder: (context, snap) => snap.hasData
                ? Image.memory(
                    snap.data!,
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                    cacheWidth: 264,
                  )
                : Container(width: 88, height: 88, color: context.border),
          ),
        ),
        if (badge != null)
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFontSize.caption2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        Positioned(
          right: 4,
          top: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.xmark,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
