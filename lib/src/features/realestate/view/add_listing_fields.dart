part of 'add_listing_page.dart';

extension _AddListingFields on _AddListingPageState {
  Widget _sectionCard({
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> children,
    bool required = false,
    bool dense = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(dense ? 16 : 18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppFontSize.body,
                  ),
                ),
              ),
              if (required)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    ref.read(stringsProvider)('add_listing.required_badge'),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: AppFontSize.caption2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: dense ? 14 : 18),
          ...children,
        ],
      ),
    );
  }

  Widget _amenity(
    IconData icon,
    String label,
    List<String> options,
    String? value,
    ValueChanged<String?> onChanged, {
    bool isLast = false,
  }) {
    return Container(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14, top: isLast ? 0 : 0),
      margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: context.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.footnote,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (o) => AppleFilterChip(
                    label: amenityLabel(o, ref.read(stringsProvider).lang),
                    selected: value == o,
                    onTap: () => onChanged(value == o ? null : o),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _text(
    TextEditingController c,
    String label, {
    bool required = false,
    bool number = false,
    bool decimal = false,
    bool grouped = false,
    int maxLines = 1,
    IconData? icon,
    String? autofill,
    TextInputAction? action,
    TextInputType? keyboard,
    String? hint,
    int? maxLength,
  }) {
    return Padding(
      key: _keyFor(c),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            required ? '$label *' : label,
            style: TextStyle(
              fontSize: AppFontSize.footnote,
              fontWeight: FontWeight.w600,
              color: context.muted,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            maxLength: maxLength,
            // Ko'p qatorli maydon o'sib boradi: ichki skroll sahifa
            // skrolini "ushlab" qolmasin.
            minLines: maxLines > 1 ? maxLines : null,
            maxLines: maxLines > 1 ? null : 1,
            onChanged: (_) => clearFieldError(c),
            autofillHints: autofill == null ? null : [autofill],
            textInputAction:
                action ??
                (maxLines > 1 ? TextInputAction.newline : TextInputAction.next),
            textCapitalization: number
                ? TextCapitalization.none
                : TextCapitalization.sentences,
            keyboardType:
                keyboard ??
                (number
                    ? TextInputType.numberWithOptions(decimal: decimal)
                    : (maxLines > 1
                          ? TextInputType.multiline
                          : TextInputType.text)),
            inputFormatters: grouped
                ? const [ThousandsFormatter()]
                : number
                ? [
                    FilteringTextInputFormatter.allow(
                      decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
                    ),
                  ]
                : null,
            decoration: InputDecoration(
              errorText: errorOf(c),
              hintText: hint,
              counterText: '',
              prefixIcon: icon != null ? Icon(icon, size: 20) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _seg({
    required String label,
    required String value,
    required Map<String, String> options,
    required ValueChanged<String> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: AppFontSize.footnote,
            color: context.muted,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<String>(
            groupValue: value,
            backgroundColor: isDark
                ? AppColors.darkSurfaceAlt
                : AppColors.lightBorder.withValues(alpha: 0.7),
            // Tanlangan variant aniq ko'rinsin: yashil fon, oq matn
            // (qorong'i rejimda kulrang ustida kulrang deyarli ko'rinmasdi).
            thumbColor: AppColors.primary,
            children: options.map(
              (k, v) => MapEntry(
                k,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Text(
                    v,
                    style: TextStyle(
                      fontSize: AppFontSize.footnote,
                      fontWeight: k == value
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: k == value ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
            onValueChanged: (val) {
              if (val != null) {
                HapticFeedback.selectionClick();
                onChanged(val);
              }
            },
          ),
        ),
      ],
    );
  }
}
