enum NoticeCategory {
  exams,
  classes,
  general;

  static NoticeCategory fromRaw(String value) {
    return switch (value.toLowerCase().trim()) {
      'exams' => NoticeCategory.exams,
      'classes' => NoticeCategory.classes,
      _ => NoticeCategory.general,
    };
  }

  String get translationKey => switch (this) {
    NoticeCategory.exams => 'filters.exams',
    NoticeCategory.classes => 'filters.classes',
    NoticeCategory.general => 'filters.general',
  };
}
