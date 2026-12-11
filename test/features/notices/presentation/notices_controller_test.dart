import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_category.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice101/features/notices/presentation/providers/notices_controller.dart';

class _FakeNoticesRepository implements NoticesRepository {
  _FakeNoticesRepository(this.items);

  final List<Notice> items;
  bool shouldFailFetch = false;
  bool shouldFailSave = false;
  int markReadCalls = 0;
  Completer<void>? pendingSaveGate;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    if (shouldFailFetch) {
      throw Exception('Network error');
    }
    return unreadOnly ? items.where((n) => !n.isRead).toList() : List.of(items);
  }

  @override
  Future<void> markAsRead(String id) async {
    markReadCalls++;
    if (pendingSaveGate != null) {
      await pendingSaveGate!.future;
    }
    if (shouldFailSave) {
      throw Exception('Save failed');
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    if (shouldFailSave) {
      throw Exception('Save failed');
    }
  }

  @override
  Future<int> markAllAsRead() async {
    if (shouldFailSave) {
      throw Exception('Mark all failed');
    }
    return items.where((n) => !n.isRead).length;
  }
}

List<Notice> _sampleNotices() => const [
  Notice(
    id: 'n_1',
    category: NoticeCategory.exams,
    titleEn: 'Exam routine',
    titleBn: 'পরীক্ষার রুটিন',
    bodyEn: 'Check dates.',
    bodyBn: 'তারিখ দেখুন।',
    publishedAt: '09:00:00',
    isRead: false,
  ),
  Notice(
    id: 'n_2',
    category: NoticeCategory.classes,
    titleEn: 'Live class',
    titleBn: 'লাইভ ক্লাস',
    bodyEn: 'Join at 5 PM.',
    bodyBn: 'বিকাল ৫টায় যুক্ত হোন।',
    publishedAt: '10:00:00',
    isRead: false,
  ),
  Notice(
    id: 'n_3',
    category: NoticeCategory.general,
    titleEn: 'Holiday',
    titleBn: 'ছুটি',
    bodyEn: 'Off Monday.',
    bodyBn: 'সোমবার বন্ধ।',
    publishedAt: '11:00:00',
    isRead: true,
  ),
];

void main() {
  ProviderContainer createContainer(_FakeNoticesRepository repo) {
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('loads notices and updates unread count', () async {
    final repo = _FakeNoticesRepository(_sampleNotices());
    final container = createContainer(repo);

    final state = await container.read(noticesControllerProvider.future);
    expect(state.notices.length, 3);
    expect(state.unreadCount, 2);
  });

  test('optimistically marks read on open and rolls back on failure', () async {
    final repo = _FakeNoticesRepository(_sampleNotices())
      ..shouldFailSave = true;
    final container = createContainer(repo);
    await container.read(noticesControllerProvider.future);

    final controller = container.read(noticesControllerProvider.notifier);
    final ok = await controller.toggleNotice('n_1');

    expect(ok, isFalse);
    final updated = container.read(noticesControllerProvider).requireValue;
    expect(updated.expandedNoticeId, 'n_1');
    expect(updated.notices.firstWhere((n) => n.id == 'n_1').isRead, isFalse);
    expect(updated.unreadCount, 2);
  });

  test('protects against rapid double-taps while save is in flight', () async {
    final gate = Completer<void>();
    final repo = _FakeNoticesRepository(_sampleNotices())
      ..pendingSaveGate = gate;
    final container = createContainer(repo);
    await container.read(noticesControllerProvider.future);

    final controller = container.read(noticesControllerProvider.notifier);
    final firstTap = controller.toggleNotice('n_1');
    final secondTap = controller.toggleNotice('n_1');

    gate.complete();
    await Future.wait([firstTap, secondTap]);

    expect(repo.markReadCalls, 1);
  });

  test(
    'markAllAsRead rolls back only previously unread items on failure',
    () async {
      final repo = _FakeNoticesRepository(_sampleNotices())
        ..shouldFailSave = true;
      final container = createContainer(repo);
      await container.read(noticesControllerProvider.future);

      final ok = await container
          .read(noticesControllerProvider.notifier)
          .markAllAsRead();

      expect(ok, isFalse);
      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.unreadCount, 2);
      expect(state.notices.firstWhere((n) => n.id == 'n_3').isRead, isTrue);
    },
  );

  test(
    'filters notices and retries cleanly after initial load failure',
    () async {
      final repo = _FakeNoticesRepository(_sampleNotices())
        ..shouldFailFetch = true;
      final container = createContainer(repo);
      final sub = container.listen(noticesControllerProvider, (_, _) {});
      addTearDown(sub.close);

      // Let the initial async build settle into AsyncError.
      await Future<void>.delayed(Duration.zero);
      expect(container.read(noticesControllerProvider).hasError, isTrue);

      repo.shouldFailFetch = false;
      await container.read(noticesControllerProvider.notifier).retryLoad();

      final controller = container.read(noticesControllerProvider.notifier);
      controller.setFilter(NoticeFilter.exams);

      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.visibleNotices.map((n) => n.id).toList(), ['n_1']);
    },
  );
}
