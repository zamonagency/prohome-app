import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';

/// O‘zbekiston telefon raqamlari uchun avtomatik probel qo‘yuvchi formatter.
/// `901234567` kiritilganda `90 123 45 67` formatiga keltiradi.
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

/// Apple HIG uslubidagi premium telefon kiritish maydoni.
/// Chap tomonda `+998` kodi, o‘ng tomonda tozalash tugmasi.
class ApplePhoneField extends StatelessWidget {
  const ApplePhoneField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          // +998 prefiksi
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '+998',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 1,
                  height: 24,
                  color: isDark
                      ? const Color(0xFF38383A)
                      : const Color(0xFFE5E5EA),
                ),
              ],
            ),
          ),
          // 9 xonali lokal raqam
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              onSubmitted: onSubmitted,
              style: const TextStyle(
                fontSize: 17,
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
          // Matn bo'lsa, tozalash tugmasi
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, val, _) {
              if (val.text.isEmpty) return const SizedBox(width: 8);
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
  }
}

/// Apple uslubidagi 6 xonali alohida PIN katakchalari.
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
              // Fon orqasidagi klaviatura qabul qiluvchi yashirin TextField
              Opacity(
                opacity: 0.0,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.number,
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
              // Vizual Apple-styled PIN katakchalari — tor ekranlarda
              // (masalan 320dp) qat'iy 48px kenglik sig'may, "overflow"
              // chizig'i chiqarardi; shu sabab mavjud kenglikka moslab
              // kichraytiramiz (lekin katta ekranda 48px dan oshmaydi).
              LayoutBuilder(
                builder: (context, constraints) {
                  final boxWidth = (constraints.maxWidth / widget.length)
                      .clamp(34.0, 48.0);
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
                                    ? const Color(0xFF2C2C2E)
                                    : const Color(0xFF1C1C1E))
                              : (isCurrent
                                    ? Colors.white
                                    : const Color(0xFFF2F2F7)),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isCurrent
                                ? AppColors.primary
                                : (isFilled
                                      ? AppColors.primary.withValues(
                                          alpha: 0.6,
                                        )
                                      : (isDark
                                            ? const Color(0xFF38383A)
                                            : const Color(0xFFE5E5EA))),
                            width: isCurrent ? 2.0 : 1.0,
                          ),
                        ),
                        child: Text(
                          char,
                          style: const TextStyle(
                            fontSize: 23,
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
