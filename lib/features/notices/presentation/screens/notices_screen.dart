import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';
import '../providers/notices_controller.dart';
import '../providers/notices_state.dart';
import '../utils/notice_time_formatter.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notices_options_sheet.dart';
import '../widgets/notices_skeleton_list.dart';
import '../widgets/notices_state_views.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final colors = context.appColors;
    final spacing = context.appSpacing;
    final lang = context.locale.languageCode;
    final data = noticesAsync.value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: spacing.lg,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('app_title'.tr()),
            if (data != null && data.unreadCount > 0) ...[
              SizedBox(width: spacing.sm),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.brandSoft,
                  borderRadius: BorderRadius.circular(spacing.chipRadius),
                ),
                child: Text(
                  formatCount(data.unreadCount, lang),
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.brand,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (data != null && data.notices.isNotEmpty)
            TextButton(
              onPressed: data.hasUnread && !data.isMarkingAllRead
                  ? () => _handleMarkAllRead(context, ref)
                  : null,
              child: Text(
                'mark_all_read'.tr(),
                style: context.textTheme.labelLarge?.copyWith(
                  color: data.hasUnread && !data.isMarkingAllRead
                      ? colors.brand
                      : colors.inkMuted.withValues(alpha: 0.45),
                ),
              ),
            ),
          IconButton(
            tooltip: 'debug.menu_title'.tr(),
            onPressed: () => _openOptionsSheet(context, ref),
            icon: Icon(Icons.tune_rounded, color: colors.inkMuted),
          ),
          SizedBox(width: spacing.xs),
        ],
      ),
      body: noticesAsync.when(
        loading: () => const NoticesSkeletonList(),
        error: (_, _) => NoticesErrorView(
          onRetry: () =>
              ref.read(noticesControllerProvider.notifier).retryLoad(),
        ),
        data: (state) => _NoticesContent(
          state: state,
          onFilterChanged: (filter) =>
              ref.read(noticesControllerProvider.notifier).setFilter(filter),
          onRefresh: () =>
              ref.read(noticesControllerProvider.notifier).refresh(),
          onNoticeTap: (notice) => _handleNoticeTap(context, ref, notice),
          onSwipeToggle: (notice) => _handleSwipeToggle(context, ref, notice),
          onAttachmentTap: (notice) => _openAttachment(context, notice),
        ),
      ),
    );
  }

  Future<void> _handleNoticeTap(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final controller = ref.read(noticesControllerProvider.notifier);
    final succeeded = await controller.toggleNotice(notice.id);
    if (!succeeded && context.mounted) {
      _showActionSnackBar(
        context,
        message: 'snackbar.mark_read_failed'.tr(),
        actionLabel: 'error.retry_upper'.tr(),
        onAction: () =>
            _retrySingleReadStatus(context, ref, id: notice.id, isRead: true),
      );
    }
  }

  Future<void> _handleSwipeToggle(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final targetIsRead = !notice.isRead;
    final controller = ref.read(noticesControllerProvider.notifier);
    final succeeded = await controller.setReadStatus(
      notice.id,
      isRead: targetIsRead,
    );

    if (!context.mounted) return;

    if (!succeeded) {
      _showActionSnackBar(
        context,
        message: targetIsRead
            ? 'snackbar.mark_read_failed'.tr()
            : 'snackbar.mark_unread_failed'.tr(),
        actionLabel: 'error.retry_upper'.tr(),
        onAction: () => _retrySingleReadStatus(
          context,
          ref,
          id: notice.id,
          isRead: targetIsRead,
        ),
      );
      return;
    }

    _showActionSnackBar(
      context,
      message: targetIsRead
          ? 'snackbar.marked_as_read'.tr()
          : 'snackbar.marked_as_unread'.tr(),
      actionLabel: 'snackbar.undo'.tr(),
      onAction: () => _retrySingleReadStatus(
        context,
        ref,
        id: notice.id,
        isRead: !targetIsRead,
      ),
    );
  }

  Future<void> _retrySingleReadStatus(
    BuildContext context,
    WidgetRef ref, {
    required String id,
    required bool isRead,
  }) async {
    final succeeded = await ref
        .read(noticesControllerProvider.notifier)
        .setReadStatus(id, isRead: isRead);
    if (!succeeded && context.mounted) {
      _showActionSnackBar(
        context,
        message: isRead
            ? 'snackbar.mark_read_failed'.tr()
            : 'snackbar.mark_unread_failed'.tr(),
        actionLabel: 'error.retry_upper'.tr(),
        onAction: () =>
            _retrySingleReadStatus(context, ref, id: id, isRead: isRead),
      );
    }
  }

  Future<void> _handleMarkAllRead(BuildContext context, WidgetRef ref) async {
    final succeeded = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();
    if (!context.mounted) return;

    if (!succeeded) {
      _showActionSnackBar(
        context,
        message: 'snackbar.mark_all_failed'.tr(),
        actionLabel: 'error.retry_upper'.tr(),
        onAction: () => _handleMarkAllRead(context, ref),
      );
    }
  }

  Future<void> _openAttachment(BuildContext context, Notice notice) async {
    final rawUrl = notice.attachmentUrl;
    if (rawUrl == null || rawUrl.isEmpty) return;

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      _showActionSnackBar(
        context,
        message: 'snackbar.attachment_open_failed'.tr(),
      );
    }
  }

  void _openOptionsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: context.appColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.appSpacing.xl),
        ),
      ),
      builder: (_) => NoticesOptionsSheet(
        onResetComplete: () {
          if (context.mounted) {
            _showActionSnackBar(context, message: 'debug.reset_done'.tr());
          }
          ref.read(noticesControllerProvider.notifier).refresh();
        },
      ),
    );
  }

  void _showActionSnackBar(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(label: actionLabel, onPressed: onAction)
              : null,
        ),
      );
  }
}

class _NoticesContent extends StatelessWidget {
  const _NoticesContent({
    required this.state,
    required this.onFilterChanged,
    required this.onRefresh,
    required this.onNoticeTap,
    required this.onSwipeToggle,
    required this.onAttachmentTap,
  });

  final NoticesState state;
  final ValueChanged<NoticeFilter> onFilterChanged;
  final Future<void> Function() onRefresh;
  final ValueChanged<Notice> onNoticeTap;
  final Future<void> Function(Notice) onSwipeToggle;
  final ValueChanged<Notice> onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appSpacing;

    if (state.notices.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: const NoticesEmptyView(
                variant: EmptyViewVariant.noNotices,
              ),
            ),
          ),
        ),
      );
    }

    final visible = state.visibleNotices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NoticeFilterBar(
          activeFilter: state.activeFilter,
          unreadCount: state.unreadCount,
          onSelected: onFilterChanged,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: visible.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: NoticesEmptyView(
                          variant: state.activeFilter == NoticeFilter.unread
                              ? EmptyViewVariant.allCaughtUp
                              : EmptyViewVariant.noCategoryMatches,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: spacing.xxl),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final notice = visible[index];
                      return NoticeCard(
                        notice: notice,
                        isExpanded: state.expandedNoticeId == notice.id,
                        isPending: state.isPending(notice.id),
                        onTap: () => onNoticeTap(notice),
                        onSwipeToggleRead: () => onSwipeToggle(notice),
                        onAttachmentTap: () => onAttachmentTap(notice),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
