import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice.dart';

part 'notices_repository.g.dart';

abstract class NoticesRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider must be overridden');
}
