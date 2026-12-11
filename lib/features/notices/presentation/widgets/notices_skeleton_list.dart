import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_extension.dart';

class NoticesSkeletonList extends StatefulWidget {
  const NoticesSkeletonList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<NoticesSkeletonList> createState() => _NoticesSkeletonListState();
}

class _NoticesSkeletonListState extends State<NoticesSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pulseColor = Color.lerp(
          colors.skeletonBase,
          colors.skeletonHighlight,
          Curves.easeInOut.transform(_controller.value),
        )!;

        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.lg,
            vertical: spacing.md,
          ),
          itemCount: widget.itemCount,
          separatorBuilder: (_, _) => SizedBox(height: spacing.md),
          itemBuilder: (_, index) {
            return Container(
              padding: EdgeInsets.all(spacing.lg),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(spacing.cardRadius),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: pulseColor,
                      borderRadius: BorderRadius.circular(spacing.md),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: index.isEven ? 0.78 : 0.65,
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: pulseColor,
                              borderRadius: BorderRadius.circular(spacing.sm),
                            ),
                          ),
                        ),
                        SizedBox(height: spacing.sm + 2),
                        FractionallySizedBox(
                          widthFactor: index.isEven ? 0.48 : 0.54,
                          child: Container(
                            height: 11,
                            decoration: BoxDecoration(
                              color: pulseColor,
                              borderRadius: BorderRadius.circular(spacing.sm),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
