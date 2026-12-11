part of 'master_detail_page.dart';

void _openRatingDialog(BuildContext context, WidgetRef ref, int masterId) {
  Navigator.of(context, rootNavigator: true).push(
    CupertinoPageRoute<void>(
      builder: (ctx) => MasterRatingPage(masterId: masterId, ref: ref),
    ),
  );
}

class MasterRatingPage extends StatefulWidget {
  const MasterRatingPage({
    super.key,
    required this.masterId,
    required this.ref,
  });

  final int masterId;
  final WidgetRef ref;

  @override
  State<MasterRatingPage> createState() => _MasterRatingPageState();
}

class _MasterRatingPageState extends State<MasterRatingPage> {
  // 0 — hali tanlanmagan: oldindan 5★ qo'yilsa reyting sun'iy oshadi.
  int _rating = 0;
  final _comment = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<MasterRating?> _findMyRating(MasterRepository repo) async {
    final me = widget.ref.read(currentUserProvider)?.id;
    if (me == null) return null;
    final page = await repo.ratings(widget.masterId, limit: 100);
    for (final r in page.items) {
      if (r.userId == me) return r;
    }
    return null;
  }

  String _ratingLabel(int r) => widget.ref.read(stringsProvider)(
    r == 0 ? 'master.rating_tap' : 'master.rating_label_${r.clamp(1, 5)}',
  );

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final repo = widget.ref.read(masterRepositoryProvider);
      final mine = await _findMyRating(repo);
      await repo.submitRating(
        masterId: widget.masterId,
        rating: _rating,
        comment: _comment.text,
        existingRatingId: mine?.id,
      );
      if (mounted) {
        Navigator.of(context).pop();
        widget.ref.invalidate(masterDetailProvider(widget.masterId));
        widget.ref.invalidate(masterRatingsListProvider(widget.masterId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.ref.read(stringsProvider)('master.rate_thanks'),
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      // Backend 30.11: baho faqat usta bilan yozishgan foydalanuvchidan.
      unawaited(
        showAppErrorDialog(
          context,
          e.statusCode == 403
              ? widget.ref.read(stringsProvider)('master.rate_need_contact')
              : e.message,
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _submitting = false);
        unawaited(
          showAppErrorDialog(
            context,
            widget.ref.read(stringsProvider)('common.error'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = context.cardColor;
    final border = context.hairline;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ref.read(stringsProvider)('master.rate_title')),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Tooltip(
            message: 'Yopish',
            child: Icon(
              CupertinoIcons.xmark,
              size: 22,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SizedBox.expand(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.ref.read(stringsProvider)(
                          'master.rate_hint_title',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: AppFontSize.title3,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.ref.read(stringsProvider)(
                          'master.rate_hint_sub',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSize.footnote,
                          color: context.muted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          final star = i + 1;
                          final active = star <= _rating;
                          return AppPressable(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _rating = star);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Icon(
                                active
                                    ? CupertinoIcons.star_fill
                                    : CupertinoIcons.star,
                                color: active
                                    ? AppColors.amber
                                    : context.muted.withValues(alpha: 0.4),
                                size: 40,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _ratingLabel(_rating),
                        style: const TextStyle(
                          fontSize: AppFontSize.subhead,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: TextField(
                    controller: _comment,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: widget.ref.read(stringsProvider)(
                        'master.rating_comment_hint',
                      ),
                      filled: false,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: CupertinoButton(
                    color: AppColors.primary,
                    disabledColor: AppColors.primary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                    padding: EdgeInsets.zero,
                    onPressed: _submitting || _rating == 0 ? null : _submit,
                    child: _submitting
                        ? const CupertinoActivityIndicator(
                            color: Colors.white,
                            radius: 12,
                          )
                        : Text(
                            widget.ref.read(stringsProvider)(
                              'master.rate_submit',
                            ),
                            style: const TextStyle(
                              fontSize: AppFontSize.callout,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
