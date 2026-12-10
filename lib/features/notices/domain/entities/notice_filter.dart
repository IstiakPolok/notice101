import 'notice.dart';
import 'notice_category.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  String get translationKey => switch (this) {
    NoticeFilter.all => 'filters.all',
    NoticeFilter.unread => 'filters.unread',
    NoticeFilter.exams => 'filters.exams',
    NoticeFilter.classes => 'filters.classes',
    NoticeFilter.general => 'filters.general',
  };

  bool matches(Notice notice) {
    return switch (this) {
      NoticeFilter.all => true,
      NoticeFilter.unread => !notice.isRead,
      NoticeFilter.exams => notice.category == NoticeCategory.exams,
      NoticeFilter.classes => notice.category == NoticeCategory.classes,
      NoticeFilter.general => notice.category == NoticeCategory.general,
    };
  }
}
