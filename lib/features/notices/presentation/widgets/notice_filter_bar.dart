import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/entities/notice_filter.dart';
import '../utils/notice_time_formatter.dart';

class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.activeFilter,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter activeFilter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;
    final lang = context.locale.languageCode;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.sm,
        spacing.lg,
        spacing.md,
      ),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: NoticeFilter.values.map((filter) {
          final isSelected = filter == activeFilter;
          final showUnreadBadge =
              filter == NoticeFilter.unread && unreadCount > 0;

          return InkWell(
            borderRadius: BorderRadius.circular(spacing.chipRadius),
            onTap: () => onSelected(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: spacing.md + 2,
                vertical: spacing.sm,
              ),
              decoration: BoxDecoration(
                color: isSelected ? colors.brand : colors.surface,
                borderRadius: BorderRadius.circular(spacing.chipRadius),
                border: Border.all(
                  color: isSelected ? colors.brand : colors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter.translationKey.tr(),
                    style: context.textTheme.labelMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected ? Colors.white : colors.ink,
                    ),
                  ),
                  if (showUnreadBadge) ...[
                    SizedBox(width: spacing.xs + 2),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.xs + 2,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.22)
                            : colors.brandSoft,
                        borderRadius: BorderRadius.circular(spacing.chipRadius),
                      ),
                      child: Text(
                        formatCount(unreadCount, lang),
                        style: context.textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : colors.brand,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
