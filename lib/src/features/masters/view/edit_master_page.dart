import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/common.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/thousands_formatter.dart';
import '../master_model.dart';
import '../master_repository.dart';

class EditMasterPage extends ConsumerStatefulWidget {
  const EditMasterPage({super.key, required this.master});
  final Master master;

  @override
  ConsumerState<EditMasterPage> createState() => _EditMasterPageState();
}

class _EditMasterPageState extends ConsumerState<EditMasterPage> {
  late final _bio = TextEditingController(text: widget.master.bio ?? '');
  late final _experience = TextEditingController(
    text: widget.master.experience > 0 ? '${widget.master.experience}' : '',
  );
  late final _salary = TextEditingController(
    text: (widget.master.salary ?? 0) > 0
        ? groupThousands(widget.master.salary!.round().toString())
        : '',
  );
  late MasterWorkType _workType = widget.master.workType;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_bio, _experience, _salary]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) setState(() => _error = null);
  }

  @override
  void dispose() {
    _bio.dispose();
    _experience.dispose();
    _salary.dispose();
    super.dispose();
  }

  bool _isDirty() =>
      _bio.text.trim() != (widget.master.bio ?? '').trim() ||
      (int.tryParse(_experience.text) ?? 0) != widget.master.experience ||
      (num.tryParse(digitsOf(_salary.text)) ?? 0) !=
          (widget.master.salary ?? 0).round() ||
      _workType != widget.master.workType;

  Future<void> _save() async {
    final s = ref.read(stringsProvider);
    final exp = int.tryParse(_experience.text.trim());
    if (exp == null || exp < 0 || exp > 70) {
      setState(() => _error = s('become_master.enter_experience'));
      return;
    }
    final salary = num.tryParse(digitsOf(_salary.text));
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _busy = true);
    try {
      await ref
          .read(masterRepositoryProvider)
          .updateMaster(
            widget.master.id,
            bio: _bio.text.trim(),
            experience: exp,
            salary: salary,
            workType: _workType,
          );
      ref.invalidate(masterDetailProvider(widget.master.id));
      if (!mounted) return;
      showAppToast(context, s('profile.update_success'));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) unawaited(showAppErrorDialog(context, e.message));
    } catch (_) {
      if (mounted) unawaited(showAppErrorDialog(context, s('common.error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: AppFontSize.footnote,
        color: context.muted,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isDark = context.isDark;
    return UnsavedChangesScope(
      isDirty: _isDirty,
      child: Scaffold(
        appBar: AppBar(title: Text(s('master.edit_profile'))),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: context.border.withValues(alpha: isDark ? 0.35 : 0.65),
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(s('master.work_type')),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<MasterWorkType>(
                      groupValue: _workType,
                      // E'lon formasidagi segmentlar bilan bir xil: yashil.
                      thumbColor: AppColors.primary,
                      onValueChanged: (v) {
                        if (v != null) setState(() => _workType = v);
                      },
                      children: {
                        for (final (t, key) in [
                          (MasterWorkType.individual, 'master.single'),
                          (MasterWorkType.team, 'master.team'),
                        ])
                          t: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              s(key),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: t == _workType ? Colors.white : null,
                              ),
                            ),
                          ),
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(s('become_master.experience_years')),
                            TextField(
                              controller: _experience,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: '3',
                                errorText: _error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(s('become_master.price_sum')),
                            TextField(
                              controller: _salary,
                              keyboardType: TextInputType.number,
                              inputFormatters: const [ThousandsFormatter()],
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: '200 000',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _label(s('estate.description')),
                  TextField(
                    controller: _bio,
                    minLines: 4,
                    maxLines: null,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(hintText: s('master.bio_hint')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: CupertinoButton(
                color: AppColors.primary,
                // O'zgarish bo'lmaguncha o'chiq — lekin tugma ekani bilinsin.
                disabledColor: AppColors.primary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
                padding: EdgeInsets.zero,
                onPressed: _busy || !_isDirty() ? null : _save,
                child: _busy
                    ? const CupertinoActivityIndicator(color: Colors.white)
                    : Text(
                        s('common.save'),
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
    );
  }
}
