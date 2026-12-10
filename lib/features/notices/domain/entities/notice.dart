import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
    String? attachmentLabelEn,
    String? attachmentLabelBn,
  }) = _Notice;

  String titleFor(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String bodyFor(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;

  String? attachmentLabelFor(String languageCode) {
    if (languageCode == 'bn') {
      return attachmentLabelBn ?? attachmentLabelEn;
    }
    return attachmentLabelEn ?? attachmentLabelBn;
  }

  bool get hasAttachment =>
      attachmentUrl != null && attachmentUrl!.trim().isNotEmpty;
}
