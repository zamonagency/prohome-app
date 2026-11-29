import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/field_errors.dart';
import '../../../core/config/env.dart';
import '../../../core/utils/actions.dart';

class UzbekPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 9 ? digits.substring(0, 9) : digits;
    final sb = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 2 || i == 5 || i == 7) sb.write(' ');
      sb.write(limited[i]);
    }
    final formatted = sb.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class ApplePhoneField extends StatelessWidget {
  const ApplePhoneField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = true,
    this.errorText,
    this.enabled = true,
  });

  final bool enabled;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final field = Container(
      height: 56,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: errorText != null ? AppColors.danger : (context.hairline),
          width: errorText != null ? 1.2 : 0.8,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '+998',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppFontSize.callout,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 10),
                Container(width: 1, height: 24, color: context.hairline),
              ],
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              autofocus: autofocus,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              onSubmitted: onSubmitted,
              style: const TextStyle(
                fontSize: AppFontSize.headline,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
                UzbekPhoneFormatter(),
              ],
              onChanged: onChanged,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 16,
                ),
                hintText: '90 123 45 67',
                hintStyle: TextStyle(
                  color: context.muted.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, val, _) {
              if (val.text.isEmpty || !enabled) {
                return const SizedBox(width: 8);
              }
              return CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(44, 44),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  controller.clear();
                  onChanged?.call('');
                },
                child: Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 18,
                  color: context.muted.withValues(alpha: 0.7),
                ),
              );
            },
          ),
        ],
      ),
    );
    if (errorText == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [field, FieldErrorText(errorText)],
    );
  }
}

class ApplePinInput extends StatefulWidget {
  const ApplePinInput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onCompleted,
    this.length = 6,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;
  final bool autofocus;

  @override
  State<ApplePinInput> createState() => _ApplePinInputState();
}

class _ApplePinInputState extends State<ApplePinInput> {
  late final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (_, value, _) {
        final text = value.text;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            _focusNode.requestFocus();
          },
          child: Stack(
            children: [
              Opacity(
                opacity: 0.0,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: widget.length,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (v) {
                    widget.onChanged(v);
                    if (v.length == widget.length) {
                      HapticFeedback.mediumImpact();
                      widget.onCompleted?.call(v);
                    }
                  },
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final boxWidth = (constraints.maxWidth / widget.length).clamp(
                    34.0,
                    48.0,
                  );
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(widget.length, (index) {
                      final isFilled = index < text.length;
                      final isCurrent =
                          index == text.length && _focusNode.hasFocus;
                      final char = isFilled ? text[index] : '';

                      return Container(
                        width: boxWidth,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isDark
                              ? (isCurrent
                                    ? AppColors.darkSurfaceAlt
                                    : AppColors.darkSurface)
                              : (isCurrent ? Colors.white : AppColors.lightBg),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isCurrent
                                ? AppColors.primary
                                : (isFilled
                                      ? AppColors.primary.withValues(alpha: 0.6)
                                      : (context.hairline)),
                            width: isCurrent ? 2.0 : 1.0,
                          ),
                        ),
                        child: Text(
                          char,
                          style: const TextStyle(
                            fontSize: AppFontSize.title1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Davom etib, rozilik bildirasiz: Foydalanish qoidalari va Maxfiylik
/// siyosati" — telefon raqami so'raladigan har bir oqim uchun.
class AgreementNote extends ConsumerWidget {
  const AgreementNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final muted = TextStyle(
      color: context.muted,
      fontSize: AppFontSize.caption,
    );
    const link = TextStyle(
      color: AppColors.primary,
      fontSize: AppFontSize.caption,
      fontWeight: FontWeight.w600,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(s('auth.agree_prefix'), style: muted),
        GestureDetector(
          onTap: () => openUrlExternal(context, '${Env.webBaseUrl}/terms'),
          child: Text(s('profile.terms'), style: link),
        ),
        Text(s('auth.agree_and'), style: muted),
        GestureDetector(
          onTap: () => openUrlExternal(context, '${Env.webBaseUrl}/privacy'),
          child: Text(s('profile.privacy'), style: link),
        ),
        Text(s('auth.agree_suffix'), style: muted),
      ],
    );
  }
}
