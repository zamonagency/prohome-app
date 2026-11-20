import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../common/constants/illustrations.dart';
import '../home_repository.dart';

IconData categoryIllustration(String key) => switch (key) {
  'APARTMENT' => AppIllustrations.realEstate,
  'HOUSE' => AppIllustrations.house,
  'RENT' => AppIllustrations.wallet,
  'NEW_BUILDING' => AppIllustrations.newbuild,
  'DACHA' => AppIllustrations.dacha,
  'DAILY_RENTAL' => AppIllustrations.dailyRental,
  'LAND' => AppIllustrations.location,
  'OFFICE' => AppIllustrations.office,
  'RETAIL' => AppIllustrations.retail,
  'GARAGE_WAREHOUSE' => AppIllustrations.storage,
  'MASTER' => AppIllustrations.master,
  'JOB' => AppIllustrations.jobs,
  _ => AppIllustrations.realEstate,
};

void openCategory(BuildContext context, String key) {
  HapticFeedback.lightImpact();
  switch (key) {
    case 'APARTMENT':
    case 'HOUSE':
    case 'OFFICE':
    case 'RETAIL':
    case 'DACHA':
    case 'LAND':
    case 'GARAGE_WAREHOUSE':
      context.push('${Routes.estates}?propertyType=$key');
      break;
    case 'DAILY_RENTAL':
      context.push('${Routes.estates}?dealType=RENT&propertyType=DAILY_RENTAL');
      break;
    case 'RENT':
      context.push('${Routes.estates}?dealType=RENT');
      break;
    case 'NEW_BUILDING':
      context.push(Routes.newbuilds);
      break;
    case 'MASTER':
      context.push(Routes.masters);
      break;
    case 'JOB':
      context.push(Routes.jobs);
      break;
    default:
      context.push(Routes.estates);
  }
}

/// Kategoriya nomi: ilova tilida (kalit bo'yicha). Noma'lum kalit — serverdan keladi.
String _categoryLabel(HomeCategory c, String Function(String) s) =>
    switch (c.key) {
      'APARTMENT' => s('cat.apartment'),
      'HOUSE' => s('cat.house'),
      'RENT' => s('cat.rent'),
      'NEW_BUILDING' => s('cat.new_building'),
      'DACHA' => s('cat.dacha'),
      'DAILY_RENTAL' => s('cat.daily'),
      'LAND' => s('cat.land'),
      'OFFICE' => s('cat.office'),
      'RETAIL' => s('cat.retail'),
      'GARAGE_WAREHOUSE' => s('cat.garage'),
      _ => c.name,
    };

class HomeCategoryGrid extends StatefulWidget {
  const HomeCategoryGrid({super.key, required this.categories, required this.s});
  final List<HomeCategory> categories;
  final String Function(String) s;

  @override
  State<HomeCategoryGrid> createState() => _HomeCategoryGridState();
}

class _HomeCategoryGridState extends State<HomeCategoryGrid> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _columns = 4;
  static const _rows = 2;
  static const _itemsPerPage =
      _columns * _rows; // 8 ta element har bir sahifada
  static const _colSpacing = 12.0;
  static const _rowSpacing = 12.0;
  static const _sidePadding = 16.0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories;
    if (categories.isEmpty) return const SizedBox.shrink();

    final pageCount = (categories.length / _itemsPerPage).ceil();

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth - _sidePadding * 2;
          final rawWidth =
              (available - _colSpacing * (_columns - 1)) / _columns;
          final tileWidth = rawWidth.clamp(68.0, 94.0);
          final iconBoxSize = (tileWidth * 0.65).clamp(48.0, 56.0);
          const iconToLabelSpacing = 6.0;
          const labelHeight = 18.0;
          final tileHeight = iconBoxSize + iconToLabelSpacing + labelHeight;

          const vPadding = 4.0;
          final gridHeight =
              (tileHeight * _rows) +
              (_rowSpacing * (_rows - 1)) +
              (vPadding * 2);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: gridHeight,
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: pageCount,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, pageIndex) {
                    final startIndex = pageIndex * _itemsPerPage;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _sidePadding,
                        vertical: vPadding,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (int r = 0; r < _rows; r++) ...[
                            Row(
                              children: [
                                for (int c = 0; c < _columns; c++) ...[
                                  Expanded(
                                    child: _buildTile(
                                      startIndex + (r * _columns) + c,
                                      categories,
                                      tileWidth,
                                      iconBoxSize,
                                    ),
                                  ),
                                  if (c < _columns - 1)
                                    const SizedBox(width: _colSpacing),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (pageCount > 1) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < pageCount; i++)
                      Container(
                        width: _currentPage == i ? 16 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? AppColors.primary
                              : (context.isDark
                                    ? const Color(0xFF38383A)
                                    : const Color(0xFFE5E5EA)),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTile(
    int index,
    List<HomeCategory> categories,
    double tileWidth,
    double iconBoxSize,
  ) {
    if (index >= categories.length) {
      return const SizedBox.shrink();
    }
    final c = categories[index];
    final illustration = categoryIllustration(c.key);
    return CategoryTile(
      illustration: illustration,
      label: _categoryLabel(c, widget.s),
      tileWidth: tileWidth,
      boxSize: iconBoxSize,
      onTap: () => openCategory(context, c.key),
    );
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.illustration,
    required this.label,
    required this.tileWidth,
    required this.boxSize,
    required this.onTap,
  });

  final IconData illustration;
  final String label;
  final double tileWidth;
  final double boxSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      onPressed: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: boxSize,
            height: boxSize,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF242426) : const Color(0xFFF4F4F7),
              borderRadius: BorderRadius.circular(boxSize * 0.36),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF38383A)
                    : const Color(0xFFE5E5EA),
                width: 0.8,
              ),
            ),
            child: Icon(illustration, size: boxSize * 0.5, color: AppColors.primary),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: tileWidth,
            height: 18,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: isDark ? CupertinoColors.white : CupertinoColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
