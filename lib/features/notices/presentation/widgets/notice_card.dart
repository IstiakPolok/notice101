import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../utils/notice_time_formatter.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.isPending,
    required this.onTap,
    required this.onSwipeToggleRead,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final bool isExpanded;
  final bool isPending;
  final VoidCallback onTap;
  final Future<void> Function() onSwipeToggleRead;
  final VoidCallback onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;
    final lang = context.locale.languageCode;
    final isUnread = !notice.isRead;

    final swipeLabel = isUnread
        ? 'swipe.mark_read'.tr()
        : 'swipe.mark_unread'.tr();
    final swipeIcon = isUnread
        ? Icons.mark_email_read_outlined
        : Icons.mark_email_unread_outlined;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.xs + 2,
      ),
      child: Dismissible(
        key: ValueKey('notice_${notice.id}'),
        direction: isPending
            ? DismissDirection.none
            : DismissDirection.endToStart,
        confirmDismiss: (_) async {
          await onSwipeToggleRead();
          // Keep the row in place; state updates (and optional Undo snackbar)
          // reflect the new read flag without removing the notice.
          return false;
        },
        background: const SizedBox.shrink(),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: EdgeInsets.symmetric(horizontal: spacing.lg),
          decoration: BoxDecoration(
            color: colors.brandSoft,
            borderRadius: BorderRadius.circular(spacing.cardRadius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(swipeIcon, size: 18, color: colors.brand),
              SizedBox(width: spacing.sm),
              Text(
                swipeLabel,
                style: context.textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  color: colors.brand,
                ),
              ),
            ],
          ),
        ),
        child: Semantics(
          button: true,
          label:
              '${notice.titleFor(lang)}, '
              '${isUnread ? 'a11y.unread_notice'.tr() : 'a11y.read_notice'.tr()}, '
              '${isExpanded ? 'a11y.expanded'.tr() : 'a11y.collapsed'.tr()}',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isUnread ? colors.cardUnread : colors.cardRead,
              borderRadius: BorderRadius.circular(spacing.cardRadius),
              border: Border.all(
                color: isExpanded
                    ? colors.brand.withValues(alpha: 0.45)
                    : colors.border,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(spacing.cardRadius),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    children: [
                      if (isUnread)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(width: 3.5, color: colors.brand),
                        ),
                      Padding(
                        padding: EdgeInsets.all(spacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _CategoryIconBadge(
                                  category: notice.category,
                                  isUnread: isUnread,
                                ),
                                SizedBox(width: spacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notice.titleFor(lang),
                                        style: context.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: isUnread
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                              color: isUnread
                                                  ? colors.ink
                                                  : colors.inkMuted,
                                            ),
                                      ),
                                      SizedBox(height: spacing.xs),
                                      Text(
                                        '${formatNoticeTime(notice.publishedAt, lang)} · ${notice.category.translationKey.tr()}',
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: isUnread
                                                  ? colors.inkMuted
                                                  : colors.inkMuted.withValues(
                                                      alpha: 0.78,
                                                    ),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: spacing.sm),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (isUnread)
                                      _NewBadge()
                                    else
                                      const SizedBox(height: 20),
                                    SizedBox(height: spacing.xs),
                                    AnimatedRotation(
                                      turns: isExpanded ? 0.5 : 0,
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      child: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 20,
                                        color: colors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: isExpanded
                                  ? _ExpandedBody(
                                      notice: notice,
                                      languageCode: lang,
                                      onAttachmentTap: onAttachmentTap,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIconBadge extends StatelessWidget {
  const _CategoryIconBadge({required this.category, required this.isUnread});

  final NoticeCategory category;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;

    final icon = switch (category) {
      NoticeCategory.exams => Icons.campaign_rounded,
      NoticeCategory.classes => Icons.videocam_rounded,
      NoticeCategory.general => Icons.notifications_none_rounded,
    };

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isUnread ? 1.0 : 0.55,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isUnread
                  ? colors.brandSoft
                  : colors.border.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(spacing.md),
            ),
            child: Icon(
              icon,
              size: 21,
              color: isUnread ? colors.brand : colors.inkMuted,
            ),
          ),
        ),
        if (isUnread)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colors.brand,
                shape: BoxShape.circle,
                border: Border.all(color: colors.cardUnread, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}

class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: colors.brandSoft,
        borderRadius: BorderRadius.circular(spacing.chipRadius),
        border: Border.all(color: colors.brand.withValues(alpha: 0.25)),
      ),
      child: Text(
        'badge_new'.tr(),
        style: context.textTheme.labelMedium?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.brand,
        ),
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.notice,
    required this.languageCode,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final String languageCode;
  final VoidCallback onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;
    final attachmentLabel =
        notice.attachmentLabelFor(languageCode) ??
        'attachment.view_attachment'.tr();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: spacing.md),
        Divider(color: colors.border),
        SizedBox(height: spacing.md),
        Text(
          notice.bodyFor(languageCode),
          style: context.textTheme.bodyMedium?.copyWith(color: colors.ink),
        ),
        if (notice.hasAttachment) ...[
          SizedBox(height: spacing.md),
          InkWell(
            borderRadius: BorderRadius.circular(spacing.chipRadius),
            onTap: onAttachmentTap,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.md,
                vertical: spacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.brandSoft,
                borderRadius: BorderRadius.circular(spacing.chipRadius),
                border: Border.all(color: colors.brand.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.attach_file_rounded,
                    size: 16,
                    color: colors.brand,
                  ),
                  SizedBox(width: spacing.xs + 2),
                  Flexible(
                    child: Text(
                      attachmentLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        color: colors.brand,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.xs),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 14,
                    color: colors.brand,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
