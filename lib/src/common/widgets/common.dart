import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/settings_controller.dart';
import '../../app/theme.dart';

export 'app_buttons.dart';
export 'app_empty_widgets.dart';
export 'app_error_widgets.dart';
export 'app_loaders.dart';
export 'app_pressable.dart';

/// Ko'rishlar va layklar soni — ko'chmas mulk, usta, ish e'loni va h.k.
/// kartalarida bir xil uslubda ko'rsatiladi.
class StatCounters extends StatelessWidget {
  const StatCounters({
    super.key,
    required this.viewCount,
    required this.likeCount,
    this.size = 12.5,
  });
  final int viewCount;
  final int likeCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CupertinoIcons.eye, size: size + 2, color: context.muted),
        const SizedBox(width: 3),
        Text(
          '$viewCount',
          style: TextStyle(fontSize: size, color: context.muted),
        ),
        const SizedBox(width: 10),
        Icon(CupertinoIcons.heart_fill, size: size + 1, color: context.muted),
        const SizedBox(width: 3),
        Text(
          '$likeCount',
          style: TextStyle(fontSize: size, color: context.muted),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.seeAllLabel,
  });
  final String title;
  final VoidCallback? onSeeAll;
  final String? seeAllLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.texts.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          if (onSeeAll != null)
            CupertinoButton(
              onPressed: onSeeAll,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              child: Row(
                children: [
                  Text(
                    seeAllLabel ?? 'Barchasi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(CupertinoIcons.chevron_right, size: 14),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.filled = false,
    this.dense = false,
  });
  final String label;
  final IconData? icon;
  final Color? color;
  final bool filled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: filled ? c : c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: filled ? Colors.white : c),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: dense ? 10.5 : 12,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : c,
            ),
          ),
        ],
      ),
    );
  }
}

/// Apple HIG standartidagi interaktiv filtr chipi (pill/squircle).
/// Material ChoiceChip/FilterChip o'rniga — haptik chertish, Apple uslubidagi
/// silliq rang almashinuvi va tabiiy mikro-soya bilan.
class AppleFilterChip extends StatelessWidget {
  const AppleFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 11 : 14,
          vertical: dense ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? const Color(0xFF1C1C1E) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : context.border.withValues(alpha: isDark ? 0.4 : 0.65),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: dense ? 13 : 15,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : const Color(0xFF3C3C43)),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: dense ? 12 : 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: -0.2,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.size = 14,
    this.showValue = true,
  });
  final double value;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(CupertinoIcons.star_fill, size: size + 1, color: AppColors.accent),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            value.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ],
    );
  }
}

/// 2 (yoki ko'p) qatorli "javon" — MUHIM: har bir QATOR o'zining alohida,
/// mustaqil x-o'qi bo'yicha skroliga ega (bitta qatorni surish
/// boshqalariga ta'sir qilmaydi) — bitta umumiy grid sifatida emas, balki
/// bir-biriga bog'liq bo'lmagan bir nechta gorizontal qator sifatida
/// chiziladi. Sahifaning o'zi esa y-o'qi bo'yicha skrol qiladi.
class HGridScroller extends StatelessWidget {
  const HGridScroller({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.rows = 2,
    this.itemWidth = 160,
    this.itemHeight = 210,
    this.spacing = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.visibleColumns,
    this.minItemWidth,
    this.maxItemWidth,
    this.peek = 0,
    this.imageAspectRatio,
    this.footerHeight,
  });

  final int itemCount;
  final int rows;

  /// [visibleColumns] berilmasa — qat'iy kenglik/balandlik shu holicha
  /// ishlatiladi.
  final double itemWidth;
  final double itemHeight;
  final double spacing;
  final EdgeInsets padding;

  /// Berilsa: ekran kengligidan qat'i nazar (eng kichik telefondan
  /// planshetgacha) aynan shuncha ustun bir vaqtda TO'LIQ (keyingisi
  /// hatto bir siqim ham ko'rinmasdan) sig'adigan qilib kenglik
  /// hisoblanadi; ko'proq element bo'lsa — gorizontal skrol (har bir
  /// qator mustaqil, alohida-alohida skrol qiladi).
  final int? visibleColumns;

  /// Juda tor ekranlarda kartaning o'qib bo'lmas darajada torayib
  /// ketishining oldini oladigan pastki chegara.
  final double? minItemWidth;

  /// Juda keng (katta planshet) ekranlarda kartaning haddan tashqari
  /// kattalashib ketishining oldini oladigan yuqori chegara.
  final double? maxItemWidth;

  /// >0 bo'lsa, keyingi kartaning shuncha qismi ko'rinib turadi (skrol
  /// borligini bildiruvchi ishora). Standart 0 — chegaradan tashqari
  /// karta UMUMAN ko'rinmaydi, faqat qo'lda suriganda chiqadi.
  final double peek;

  /// [visibleColumns] bilan ishlatilganda — kartaning YUQORI (rasm)
  /// qismi shu nisbatda (en/bo'y) masshtablanadi.
  final double? imageAspectRatio;

  /// [visibleColumns] bilan ishlatilganda — kartaning matn/tugmalar
  /// qismi uchun QAT'IY (kenglikka qarab o'zgarmaydigan) balandlik.
  /// MUHIM: bu qism shrift/ikonka o'lchamlari FIKS bo'lgani uchun butun
  /// kartani "proporsional" kichraytirish balandlikni yetarlicha
  /// hisoblamay, matn tagida sariq-qora "overflow" chizig'iga olib
  /// kelgan edi — shu sabab rasm va footer balandligi ENDI ALOHIDA-
  /// ALOHIDA hisoblanadi: umumiy balandlik = kenglik/[imageAspectRatio]
  /// + [footerHeight].
  final double? footerHeight;

  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (visibleColumns == null) {
      return _HGridRows(
        itemCount: itemCount,
        rows: rows,
        itemWidth: itemWidth,
        itemHeight: itemHeight,
        spacing: spacing,
        padding: padding,
        itemBuilder: itemBuilder,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = visibleColumns!;
        final available = constraints.maxWidth - padding.horizontal - peek;
        var width = (available - spacing * (cols - 1)) / cols;
        final min = minItemWidth;
        final max = maxItemWidth;
        if (min != null && width < min) width = min;
        if (max != null && width > max) width = max;
        final aspect = imageAspectRatio;
        final footer = footerHeight;
        final height = (aspect != null && footer != null)
            ? width / aspect + footer
            : itemHeight * (width / itemWidth);
        return _HGridRows(
          itemCount: itemCount,
          rows: rows,
          itemWidth: width,
          itemHeight: height,
          spacing: spacing,
          padding: padding,
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class _HGridRows extends StatelessWidget {
  const _HGridRows({
    required this.itemCount,
    required this.rows,
    required this.itemWidth,
    required this.itemHeight,
    required this.spacing,
    required this.padding,
    required this.itemBuilder,
  });

  final int itemCount;
  final int rows;
  final double itemWidth;
  final double itemHeight;
  final double spacing;
  final EdgeInsets padding;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    // Elementlar sonini to'ldirmasa (masalan 4 qatorga atigi 2 ta narsa)
    // ular ustma-ust "tushib" yarim qatorga o'xshab qolmasin uchun —
    // shunday holatda bitta qatorga tushirib, yonma-yon joylashtiramiz.
    final effectiveRows = itemCount <= rows ? 1 : rows;

    // Elementlarni qatorlarga navbat bilan (round-robin) taqsimlaymiz —
    // masalan 8 ta element, 4 qator bo'lsa: 0,4 / 1,5 / 2,6 / 3,7.
    final rowIndices = List.generate(
      effectiveRows,
      (r) => [for (var i = r; i < itemCount; i += effectiveRows) i],
    );

    return Column(
      children: [
        for (var r = 0; r < rowIndices.length; r++) ...[
          if (r > 0) SizedBox(height: spacing),
          // Har bir qator o'zining mustaqil gorizontal skroliga ega —
          // bittasini surish boshqalariga ta'sir qilmaydi (`HGridScroller`
          // asosiy xususiyati). `itemHeight` endi faqat YUQORI CHEGARA —
          // haqiqiy balandlik `IntrinsicHeight` bilan kartalarning o'zidan
          // olinadi (aks holda shartli qatorlari — masalan telefonsiz
          // e'lon yoki manzili yo'q ish — qisqaroq kartalar qutining
          // pastida bo'sh joy qoldirardi).
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: itemHeight),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              padding: padding,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < rowIndices[r].length; i++) ...[
                      if (i > 0) SizedBox(width: spacing),
                      SizedBox(
                        width: itemWidth,
                        child: itemBuilder(context, rowIndices[r][i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Ichki gorizontal karusel uchun standart o'lcham.
class HScroller extends StatelessWidget {
  const HScroller({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 250,
    this.itemWidth = 260,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final int itemCount;
  final double height;
  final double itemWidth;
  final EdgeInsets padding;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    // ESLATMA: ilgari bu yerda qat'iy `SizedBox(height: height)` +
    // `ListView.separated` edi — kartaning haqiqiy tarkibi (masalan,
    // telefon raqami yo'q e'lon yoki bo'sh subtitr) `height` qiymatidan
    // kalta bo'lsa, qutining pastida bo'sh joy ko'rinib qolardi (real
    // qurilmada suratga olingan, aniq ko'zga tashlangan xato). Endi
    // `height` faqat YUQORI CHEGARA: haqiqiy balandlik `IntrinsicHeight`
    // orqali kartalarning o'zidan — har doim aniq mos keladi.
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < itemCount; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                SizedBox(width: itemWidth, child: itemBuilder(context, i)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Apple iOS Cupertino uslubidagi modulli xatolik dialogi.
Future<void> showAppErrorDialog(
  BuildContext context,
  String message, {
  String? title,
  String? buttonText,
}) {
  HapticFeedback.mediumImpact();
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title ?? stringsOf(context)('common.error')),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          message,
          style: const TextStyle(fontSize: 14, height: 1.35),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(buttonText ?? 'Tushundim'),
        ),
      ],
    ),
  );
}
