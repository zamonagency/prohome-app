import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/strings.dart';
import '../../masters/master_model.dart';
import '../../masters/master_repository.dart';
import '../auth_controller.dart';
import '../auth_repository.dart';

class BecomeMasterPage extends ConsumerStatefulWidget {
  const BecomeMasterPage({super.key});

  @override
  ConsumerState<BecomeMasterPage> createState() => _BecomeMasterPageState();
}

class _BecomeMasterPageState extends ConsumerState<BecomeMasterPage> {
  final _phone = TextEditingController(text: '+998 ');
  final _otp = TextEditingController();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _experience = TextEditingController();
  final _salary = TextEditingController();
  final _bio = TextEditingController();
  final _referral = TextEditingController();

  SkillType? _skillType;
  final Set<int> _selectedSkillIds = {};
  bool _otpSent = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [
      _phone,
      _otp,
      _first,
      _last,
      _experience,
      _salary,
      _bio,
      _referral,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final s = ref.read(stringsProvider);
    final phone = normalizePhone(_phone.text);
    if (!isValidPhone(phone)) {
      showAppErrorDialog(context, s('become_master.enter_phone_valid'));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendOtp(phone, OtpPurpose.register);
      if (mounted) setState(() => _otpSent = true);
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final s = ref.read(stringsProvider);
    // Login qilgan foydalanuvchida telefon/OTP/ism allaqachon bor.
    final authed = ref.read(isAuthenticatedProvider);
    if (!authed) {
      if (_otp.text.trim().length < 4) {
        showAppErrorDialog(context, s('become_master.enter_otp'));
        return;
      }
      if (_first.text.trim().isEmpty) {
        showAppErrorDialog(context, s('become_master.enter_first_name'));
        return;
      }
      if (_last.text.trim().isEmpty) {
        showAppErrorDialog(context, s('become_master.enter_last_name'));
        return;
      }
    }
    if (_skillType == null) {
      showAppErrorDialog(context, s('become_master.select_specialization'));
      return;
    }
    final experience = int.tryParse(_experience.text);
    if (experience == null) {
      showAppErrorDialog(context, s('become_master.enter_experience'));
      return;
    }
    if (_selectedSkillIds.isEmpty) {
      showAppErrorDialog(context, s('become_master.select_skill'));
      return;
    }
    setState(() => _busy = true);
    try {
      if (authed) {
        await ref
            .read(authControllerProvider.notifier)
            .becomeMasterFromAccount(
              experience: experience,
              skillIds: _selectedSkillIds.toList(),
              salary: num.tryParse(_salary.text),
              bio: _bio.text.trim(),
            );
      } else {
        await ref
            .read(authControllerProvider.notifier)
            .registerAsMaster(
              phone: normalizePhone(_phone.text),
              otp: _otp.text.trim(),
              firstName: _first.text.trim(),
              lastName: _last.text.trim(),
              experience: experience,
              skillTypeId: _skillType!.id,
              skillIds: _selectedSkillIds.toList(),
              salary: num.tryParse(_salary.text),
              bio: _bio.text.trim(),
              referralCode: _referral.text.trim().toUpperCase(),
            );
      }
      if (!mounted) return;
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(s('become_master.congrats_title')),
          content: Text(s('become_master.congrats_body')),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) showAppErrorDialog(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final skills = ref.watch(skillTypesProvider);
    final authed = ref.watch(isAuthenticatedProvider);
    // Mehmon — telefon + OTP bilan yangi akkaunt; login qilgan — darhol forma.
    final showForm = authed || _otpSent;

    return Scaffold(
      appBar: AppBar(title: Text(s('intent.become_master'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('become_master.title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s('become_master.subtitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  AppIllustrations.master,
                  size: 56,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (!authed) ...[
            TextField(
              controller: _phone,
              enabled: !_otpSent,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              ],
              decoration: InputDecoration(
                labelText: s('auth.phone'),
                hintText: s('auth.phone_hint'),
                prefixIcon: const Icon(CupertinoIcons.phone),
              ),
            ),
            const SizedBox(height: 10),

            if (!_otpSent)
              CupertinoButton(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: _busy ? null : _sendOtp,
                child: _busy
                    ? const CupertinoActivityIndicator(
                        color: Colors.white,
                        radius: 10,
                      )
                    : Text(
                        s('auth.continue'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
              ),
          ],

          if (showForm) ...[
            if (!authed) ...[
              TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: s('auth.otp_title'),
                  counterText: '',
                  prefixIcon: const Icon(CupertinoIcons.chat_bubble_text),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _tf(_first, s('auth.first_name'))),
                  const SizedBox(width: 12),
                  Expanded(child: _tf(_last, s('auth.last_name'))),
                ],
              ),
              const SizedBox(height: 10),
              _tf(_referral, s('become_master.referral_code')),
              const SizedBox(height: 10),
            ],
            skills.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CupertinoActivityIndicator()),
              ),
              error: (_, _) => const SizedBox.shrink(),
              data: (list) => _SkillTypeSelector(
                s: s,
                selected: _skillType,
                types: list,
                onSelected: (v) => setState(() {
                  _skillType = v;
                  _selectedSkillIds.clear();
                }),
              ),
            ),
            const SizedBox(height: 12),
            if (_skillType != null)
              _SkillPicker(
                typeId: _skillType!.id,
                selected: _selectedSkillIds,
                onChanged: (ids) => setState(() {
                  _selectedSkillIds
                    ..clear()
                    ..addAll(ids);
                }),
              )
            else
              _SkillPickerPlaceholder(s: s),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _tf(
                    _experience,
                    s('become_master.experience_years'),
                    number: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _tf(
                    _salary,
                    s('become_master.price_sum'),
                    number: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _tf(_bio, s('estate.description'), maxLines: 4),
            const SizedBox(height: 18),
            CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const CupertinoActivityIndicator(
                      color: Colors.white,
                      radius: 10,
                    )
                  : Text(
                      s('auth.register'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tf(
    TextEditingController c,
    String label, {
    bool number = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration: InputDecoration(labelText: label),
    );
  }
}

/// Apple-style Mutaxassislik (SkillType) tanlash kartasi
class _SkillTypeSelector extends StatelessWidget {
  const _SkillTypeSelector({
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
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
              fontSize: 11.5,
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
              color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasSelection
                    ? AppColors.primary.withValues(alpha: isDark ? 0.6 : 0.4)
                    : (isDark
                          ? const Color(0xFF38383A)
                          : const Color(0xFFE5E5EA)),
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
                          fontSize: 11.5,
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
                          fontSize: 14.5,
                          fontWeight: hasSelection
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: hasSelection
                              ? (isDark
                                    ? Colors.white
                                    : const Color(0xFF1C1C1E))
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

/// Apple modal sheet: Kasb turlari ro'yxati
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
                    fontSize: 18,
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
                      fontSize: 15,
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
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2C2C2E)
                      : const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(fontSize: 14.5),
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
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 0.5,
                indent: 52,
                color: isDark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFF2F2F7),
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
                                : (isDark
                                      ? const Color(0xFF2C2C2E)
                                      : const Color(0xFFF2F2F7)),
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
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primary
                                  : (isDark
                                        ? Colors.white
                                        : const Color(0xFF1C1C1E)),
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

/// Tanlangan kasb turi (`SkillType`) ichidagi aniq ko'nikmalar — Apple Style Multi-Select
class _SkillPicker extends ConsumerWidget {
  const _SkillPicker({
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
          color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
            width: 0.8,
          ),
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
            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
              width: 0.8,
            ),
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
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s('become_master.select_at_least_one'),
                        style: TextStyle(fontSize: 12, color: context.muted),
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
                              fontSize: 11.5,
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
                            fontSize: 12.5,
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
                  return GestureDetector(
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
                            : (isDark
                                  ? const Color(0xFF2C2C2E)
                                  : const Color(0xFFF2F2F7)),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                    ? const Color(0xFF38383A)
                                    : const Color(0xFFE5E5EA)),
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
                                  : (isDark
                                        ? Colors.white
                                        : const Color(0xFF1C1C1E)),
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              fontSize: 13,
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

/// Kasb tanlanmaganda ko'rinadigan Apple ko'rinishidagi eslatma
class _SkillPickerPlaceholder extends StatelessWidget {
  const _SkillPickerPlaceholder({required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s('become_master.exact_skills_hint'),
                  style: const TextStyle(
                    fontSize: 11.5,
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
