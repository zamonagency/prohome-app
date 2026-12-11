import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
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

/// Maydonga dasturiy qo'yiladigan raqamni ham "90 123 45 67" ko'rinishiga
/// keltiradi (formatlovchi faqat foydalanuvchi yozganda ishlaydi).
String uzPhoneFieldText(String? raw) {
  var d = (raw ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.length == 12 && d.startsWith('998')) d = d.substring(3);
  return UzbekPhoneFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: d))
      .text;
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

/// Kirish sahifalaridagi kiritish qutisi: to'ldirilgan fon, chegarasiz,
/// xato bo'lsa qizil chiziq.
class AuthInputBox extends StatelessWidget {
  const AuthInputBox({
    super.key,
    required this.child,
    this.error = false,
    this.padding = const EdgeInsets.only(left: 16),
  });

  final Widget child;
  final bool error;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: padding,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: context.groupedFill,
        borderRadius: BorderRadius.circular(18),
        border: error ? Border.all(color: AppColors.danger, width: 1.2) : null,
      ),
      child: child,
    );
  }
}

InputDecoration authBareDecoration(BuildContext context, String hint) =>
    InputDecoration(
      filled: false,
      isCollapsed: true,
      // Mavzudagi umumiy contentPadding matn joyini ~30 px kamaytirardi.
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      hintText: hint,
      hintStyle: TextStyle(
        color: context.muted.withValues(alpha: 0.7),
        fontWeight: FontWeight.w500,
      ),
    );

/// O'zbekiston bayrog'i (kod bilan chizilgan — emoji har qurilmada
/// bir xil chiqmaydi).
class UzFlag extends StatelessWidget {
  const UzFlag({super.key, this.width = 26});

  final double width;

  @override
  Widget build(BuildContext context) {
    final h = width * 0.6;
    final stripe = h / 3;
    final line = h * 0.05;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: width,
        height: h,
        child: Column(
          children: [
            Container(height: stripe - line, color: const Color(0xFF0099B5)),
            Container(height: line, color: const Color(0xFFCE1126)),
            Container(height: stripe, color: Colors.white),
            Container(height: line, color: const Color(0xFFCE1126)),
            Container(height: stripe - line, color: const Color(0xFF1EB53A)),
          ],
        ),
      ),
    );
  }
}

/// Mamlakat kodi (+998, bayroq bilan) va raqam maydoni yonma-yon.
class AuthPhoneRow extends StatelessWidget {
  const AuthPhoneRow({
    super.key,
    required this.controller,
    required this.hint,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
  });

  final TextEditingController controller;
  final String hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final error = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bitta quti: bayroq, +998, raqam. Katta shriftda ham raqam to'liq
        // ko'rinsin — maydon balandligi qotirilgan, shuning uchun shrift
        // kattalashuvi 1.3 bilan cheklanadi.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: AuthInputBox(
            error: error,
            padding: const EdgeInsets.only(left: 14, right: 4),
            child: Row(
              children: [
                const UzFlag(width: 24),
                const SizedBox(width: 8),
                const Text(
                  '+998',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppFontSize.headline,
                    letterSpacing: -0.3,
                  ),
                ),
                Container(
                  width: 1,
                  height: 24,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: context.hairline,
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    autofocus: autofocus,
                    keyboardType: TextInputType.phone,
                    textInputAction: textInputAction,
                    autofillHints: const [
                      AutofillHints.telephoneNumberNational,
                    ],
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    style: const TextStyle(
                      fontSize: AppFontSize.headline,
                      fontWeight: FontWeight.w700,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                      UzbekPhoneFormatter(),
                    ],
                    decoration: authBareDecoration(context, hint),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, v, _) => v.text.isEmpty
                      ? const SizedBox(width: 10)
                      : CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(36, 40),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            controller.clear();
                            onChanged?.call('');
                          },
                          child: Icon(
                            CupertinoIcons.clear_circled_solid,
                            size: 20,
                            color: context.muted.withValues(alpha: 0.6),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        FieldErrorText(errorText),
      ],
    );
  }
}

/// Kirish sahifalaridagi asosiy tugma. [enabled] false bo'lsa xira.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !busy;
    return SizedBox(
      height: 58,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        color: AppColors.primary,
        disabledColor: AppColors.primary.withValues(
          alpha: busy ? 0.85 : (context.isDark ? 0.35 : 0.4),
        ),
        borderRadius: BorderRadius.circular(18),
        onPressed: active
            ? () {
                HapticFeedback.mediumImpact();
                onPressed();
              }
            : null,
        child: busy
            ? const CupertinoActivityIndicator(color: Colors.white, radius: 11)
            : Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: enabled ? 1 : 0.8),
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.callout,
                  letterSpacing: -0.3,
                ),
              ),
      ),
    );
  }
}

/// "Davom etib, Foydalanish shartlari va Maxfiylik siyosatiga rozilik
/// bildirasiz" — havolalar bosiladi.
class AuthConsentText extends ConsumerStatefulWidget {
  const AuthConsentText({super.key});

  @override
  ConsumerState<AuthConsentText> createState() => _AuthConsentTextState();
}

class _AuthConsentTextState extends ConsumerState<AuthConsentText> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () => openUrlExternal(context, '${Env.webBaseUrl}/terms');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => openUrlExternal(context, '${Env.webBaseUrl}/privacy');

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final base = TextStyle(
      color: context.muted,
      fontSize: AppFontSize.footnote,
      height: 1.45,
    );
    final link = base.copyWith(
      color: context.primaryText,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: s('auth.agree_prefix')),
          TextSpan(text: s('profile.terms'), style: link, recognizer: _terms),
          TextSpan(text: s('auth.agree_and')),
          TextSpan(
            text: s('profile.privacy'),
            style: link,
            recognizer: _privacy,
          ),
          TextSpan(text: s('auth.agree_suffix')),
        ],
      ),
    );
  }
}
