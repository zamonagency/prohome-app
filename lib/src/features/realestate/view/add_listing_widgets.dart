part of 'add_listing_page.dart';

class _Hero extends StatelessWidget {
  const _Hero({required this.s});
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              AppIllustrations.realEstate,
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s('add_listing.subtitle'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSize.footnote,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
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

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({
    required this.s,
    this.file,
    this.url,
    required this.isMain,
    required this.onRemove,
  });
  final AppStrings s;
  final XFile? file;

  /// Tahrirlashda serverdagi mavjud rasm.
  final String? url;
  final bool isMain;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: url != null
              ? AppNetworkImage(raw: url!, width: 88, height: 88)
              : FutureBuilder<Uint8List>(
                  future: file!.readAsBytes(),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return Container(
                        width: 88,
                        height: 88,
                        color: context.border,
                      );
                    }
                    return Image.memory(
                      snap.data!,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    );
                  },
                ),
        ),
        if (isMain)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                s('add_listing.main_badge'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFontSize.micro,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        Positioned(
          right: 2,
          top: 2,
          child: AppPressable(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Tooltip(
                message: s('add_listing.remove_photo'),
                child: const Icon(
                  CupertinoIcons.xmark,
                  color: Colors.white,
                  size: 11,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
