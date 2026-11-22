import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/app_network_image.dart';
import '../../../common/widgets/app_pressable.dart';
import '../../../core/utils/actions.dart';
import '../../../l10n/strings.dart';
import '../home_repository.dart';

class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.banners, required this.s});
  final List<HomeBanner> banners;
  final AppStrings s;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    if (banners.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: BrandHero(s: widget.s),
      );
    }
    final isDark = context.isDark;

    return Column(
      children: [
        const SizedBox(height: 12),
        CarouselSlider.builder(
          itemCount: banners.length,
          options: CarouselOptions(
            height: 220,
            viewportFraction: 1,
            padEnds: false,
            autoPlay: banners.length > 1,
            autoPlayInterval: const Duration(seconds: 6),
            onPageChanged: (i, _) => setState(() => _i = i),
          ),
          itemBuilder: (ctx, i, _) {
            final b = banners[i];
            return AppPressable(
              onTap: (b.link == null || b.link!.isEmpty)
                  ? null
                  : () => openUrlExternal(ctx, b.link!),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.roundedXl,
                  border: Border.all(
                    color: context.border.withValues(
                      alpha: isDark ? 0.35 : 0.65,
                    ),
                    width: 0.5,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(raw: b.image),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x11000000), Color(0xDD000000)],
                          stops: [0.35, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if ((b.title ?? '').trim().isNotEmpty)
                            Text(
                              b.title!.trim(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFontSize.title3,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                height: 1.25,
                              ),
                            ),
                          if ((b.link ?? '').isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5.5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.s('hero.detail'),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w700,
                                      fontSize: AppFontSize.caption,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    CupertinoIcons.arrow_right,
                                    size: 11,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(banners.length, (k) {
              final active = k == _i;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: active ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : context.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class BrandHero extends StatelessWidget {
  const BrandHero({super.key, required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: AppRadius.roundedXl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ProHome',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSize.title1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s('home.brand_tagline'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: AppFontSize.footnote,
                    letterSpacing: -0.2,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          const Icon(
            AppIllustrations.realEstate,
            size: 72,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
