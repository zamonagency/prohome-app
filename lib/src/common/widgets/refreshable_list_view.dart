import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class RefreshableListView extends StatelessWidget {
  const RefreshableListView({
    super.key,
    required this.onRefresh,
    required this.children,
    this.padding,
    this.controller,
  });

  final Future<void> Function() onRefresh;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(
          onRefresh: () async {
            await HapticFeedback.lightImpact();
            try {
              await onRefresh();
            } catch (_) {}
          },
        ),
        SliverPadding(
          padding: padding ?? EdgeInsets.zero,
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}
