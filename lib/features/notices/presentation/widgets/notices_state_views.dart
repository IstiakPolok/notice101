import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_extension.dart';

enum EmptyViewVariant { noNotices, allCaughtUp, noCategoryMatches }

class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({super.key, required this.variant});

  final EmptyViewVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;

    final (icon, titleKey, subtitleKey) = switch (variant) {
      EmptyViewVariant.noNotices => (
        Icons.campaign_rounded,
        'empty.no_notices_title',
        'empty.no_notices_subtitle',
      ),
      EmptyViewVariant.allCaughtUp => (
        Icons.done_all_rounded,
        'empty.all_caught_up_title',
        'empty.all_caught_up_subtitle',
      ),
      EmptyViewVariant.noCategoryMatches => (
        Icons.filter_list_off_rounded,
        'empty.no_category_title',
        'empty.no_category_subtitle',
      ),
    };

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.brandSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: colors.brand),
            ),
            SizedBox(height: spacing.lg),
            Text(
              titleKey.tr(),
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium?.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: spacing.sm),
            Text(
              subtitleKey.tr(),
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.dangerSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                size: 36,
                color: colors.danger,
              ),
            ),
            SizedBox(height: spacing.lg),
            Text(
              'error.load_failed_title'.tr(),
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium?.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: spacing.sm),
            Text(
              'error.load_failed_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(fontSize: 14),
            ),
            SizedBox(height: spacing.xl),
            FilledButton(onPressed: onRetry, child: Text('error.retry'.tr())),
          ],
        ),
      ),
    );
  }
}
