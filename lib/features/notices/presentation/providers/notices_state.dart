import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';

part 'notices_state.freezed.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter activeFilter,
    String? expandedNoticeId,
    @Default(<String>{}) Set<String> pendingIds,
    @Default(false) bool isMarkingAllRead,
  }) = _NoticesState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  bool get hasUnread => unreadCount > 0;

  bool isPending(String id) => isMarkingAllRead || pendingIds.contains(id);

  List<Notice> get visibleNotices {
    return notices.where((notice) {
      // Keep the currently opened notice visible on the Unread tab so it
      // doesn't disappear right after being tapped and marked read.
      if (activeFilter == NoticeFilter.unread &&
          notice.id == expandedNoticeId) {
        return true;
      }
      return activeFilter.matches(notice);
    }).toList();
  }
}
