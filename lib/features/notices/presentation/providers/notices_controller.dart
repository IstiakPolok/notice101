import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';
import '../../domain/repositories/notices_repository.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

@riverpod
class NoticesController extends _$NoticesController {
  @override
  Future<NoticesState> build() async {
    final notices = await ref.read(noticesRepositoryProvider).fetchNotices();
    return NoticesState(notices: notices);
  }

  Future<void> retryLoad() async {
    final previousFilter = state.value?.activeFilter ?? NoticeFilter.all;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final notices = await ref.read(noticesRepositoryProvider).fetchNotices();
      return NoticesState(notices: notices, activeFilter: previousFilter);
    });
  }

  Future<void> refresh() async {
    final previous = state.value;
    final nextState = await AsyncValue.guard(() async {
      final notices = await ref.read(noticesRepositoryProvider).fetchNotices();
      final stillExists = notices.any(
        (n) => n.id == previous?.expandedNoticeId,
      );
      return NoticesState(
        notices: notices,
        activeFilter: previous?.activeFilter ?? NoticeFilter.all,
        expandedNoticeId: stillExists ? previous?.expandedNoticeId : null,
      );
    });
    state = nextState;
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null || current.activeFilter == filter) return;

    // Drop expansion if the opened notice wouldn't belong to the new filter.
    String? nextExpanded = current.expandedNoticeId;
    if (nextExpanded != null) {
      final expanded = current.notices
          .where((n) => n.id == nextExpanded)
          .firstOrNull;
      if (expanded == null || !filter.matches(expanded)) {
        nextExpanded = null;
      }
    }

    state = AsyncData(
      current.copyWith(activeFilter: filter, expandedNoticeId: nextExpanded),
    );
  }

  /// Toggles in-place expansion and optimistically marks an unread notice read.
  ///
  /// Returns `false` if the optimistic save failed and was rolled back.
  Future<bool> toggleNotice(String id) async {
    final current = state.value;
    if (current == null) return true;

    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null) return true;

    final isAlreadyExpanded = current.expandedNoticeId == id;
    final nextExpanded = isAlreadyExpanded ? null : id;

    // Collapsing or opening an already-read notice doesn't need a network call.
    if (isAlreadyExpanded || notice.isRead) {
      state = AsyncData(current.copyWith(expandedNoticeId: nextExpanded));
      return true;
    }

    // Guard against rapid double-taps while a save is already in flight.
    if (current.isPending(id)) {
      state = AsyncData(current.copyWith(expandedNoticeId: nextExpanded));
      return true;
    }

    return _applyReadChange(
      id: id,
      targetIsRead: true,
      expandedNoticeId: nextExpanded,
      overrideExpanded: true,
    );
  }

  /// Updates read status optimistically (used for retry, swipe, and undo).
  ///
  /// Returns `false` when the save fails and the item rolls back.
  Future<bool> setReadStatus(String id, {required bool isRead}) async {
    final current = state.value;
    if (current == null) return true;

    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead == isRead || current.isPending(id)) {
      return true;
    }

    return _applyReadChange(id: id, targetIsRead: isRead);
  }

  /// Marks every unread notice as read optimistically, rolling back on failure.
  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null || !current.hasUnread || current.isMarkingAllRead) {
      return true;
    }

    final previouslyUnreadIds = current.notices
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toSet();

    final updatedNotices = current.notices
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();

    state = AsyncData(
      current.copyWith(notices: updatedNotices, isMarkingAllRead: true),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAllAsRead();
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(isMarkingAllRead: false));
      }
      return true;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        final rolledBack = latest.notices
            .map(
              (n) => previouslyUnreadIds.contains(n.id)
                  ? n.copyWith(isRead: false)
                  : n,
            )
            .toList();
        state = AsyncData(
          latest.copyWith(notices: rolledBack, isMarkingAllRead: false),
        );
      }
      return false;
    }
  }

  Future<bool> _applyReadChange({
    required String id,
    required bool targetIsRead,
    String? expandedNoticeId,
    bool overrideExpanded = false,
  }) async {
    final current = state.value;
    if (current == null) return true;

    final optimisticList = _replaceReadFlag(current.notices, id, targetIsRead);
    final nextPending = {...current.pendingIds, id};

    state = AsyncData(
      current.copyWith(
        notices: optimisticList,
        pendingIds: nextPending,
        expandedNoticeId: overrideExpanded
            ? expandedNoticeId
            : current.expandedNoticeId,
      ),
    );

    try {
      final repo = ref.read(noticesRepositoryProvider);
      if (targetIsRead) {
        await repo.markAsRead(id);
      } else {
        await repo.markAsUnread(id);
      }

      final latest = state.value;
      if (latest != null) {
        final remainingPending = {...latest.pendingIds}..remove(id);
        state = AsyncData(latest.copyWith(pendingIds: remainingPending));
      }
      return true;
    } catch (_) {
      final latest = state.value;
      if (latest != null) {
        final rolledBack = _replaceReadFlag(latest.notices, id, !targetIsRead);
        final remainingPending = {...latest.pendingIds}..remove(id);
        state = AsyncData(
          latest.copyWith(notices: rolledBack, pendingIds: remainingPending),
        );
      }
      return false;
    }
  }

  List<Notice> _replaceReadFlag(List<Notice> list, String id, bool isRead) {
    return list
        .map((item) => item.id == id ? item.copyWith(isRead: isRead) : item)
        .toList();
  }
}
