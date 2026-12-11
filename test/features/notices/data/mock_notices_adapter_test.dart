import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice101/features/notices/data/datasources/mock_notices_adapter.dart';
import 'package:notice101/features/notices/data/datasources/notices_local_storage.dart';
import 'package:notice101/features/notices/data/repositories/notices_repository_impl.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._payload);

  final Map<String, dynamic> _payload;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return jsonEncode(_payload);
  }

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final samplePayload = <String, dynamic>{
    'notices': [
      {
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class rescheduled',
        'title_bn': 'ক্লাসের সময় পরিবর্তন',
        'body_en': 'Math moved to 5 PM.',
        'body_bn': 'গণিত ক্লাস ৫টায় হবে।',
        'published_at': '09:45:00',
        'is_read': false,
      },
      {
        'id': 'n_002',
        'category': 'general',
        'title_en': 'Holiday notice',
        'title_bn': 'ছুটির বিজ্ঞপ্তি',
        'body_en': 'Closed on Monday.',
        'body_bn': 'সোমবার ক্লাস বন্ধ।',
        'published_at': '11:59:59',
        'is_read': true,
      },
      {
        'id': 'n_003',
        'category': 'exams',
        'title_en': 'Exam reminder',
        'title_bn': 'পরীক্ষার অনুস্মারক',
        'body_en': 'Model Test 2 starts at 10 AM.',
        'body_bn': 'মডেল টেস্ট ২ সকাল ১০টায়।',
        'published_at': '16:00:01',
        'is_read': false,
      },
    ],
  };

  Future<({NoticesRepositoryImpl repo, MockNoticesAdapter adapter})> buildRepo({
    bool isOffline = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final storage = NoticesLocalStorage(prefs);
    final adapter = MockNoticesAdapter(
      localStorage: storage,
      assetBundle: _FakeAssetBundle(samplePayload),
      fetchDelay: Duration.zero,
      saveDelay: Duration.zero,
      isOfflineCheck: () async => isOffline,
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
      ..httpClientAdapter = adapter;
    return (repo: NoticesRepositoryImpl(dio), adapter: adapter);
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fetches all notices and supports unread filter', () async {
    final (:repo, adapter: _) = await buildRepo();

    final all = await repo.fetchNotices();
    expect(all.length, 3);
    expect(all.where((n) => !n.isRead).length, 2);

    final unread = await repo.fetchNotices(unreadOnly: true);
    expect(unread.map((n) => n.id).toList(), ['n_001', 'n_003']);
  });

  test('persists read flags across fresh adapter instances', () async {
    final first = await buildRepo();
    await first.repo.markAsRead('n_001');

    // Simulate an app restart by creating a new adapter sharing the same prefs.
    final second = await buildRepo();
    final notices = await second.repo.fetchNotices();
    final updated = notices.firstWhere((n) => n.id == 'n_001');
    expect(updated.isRead, isTrue);
  });

  test(
    'markAllAsRead updates remaining unread notices and returns count',
    () async {
      final (:repo, adapter: _) = await buildRepo();

      final updatedCount = await repo.markAllAsRead();
      expect(updatedCount, 2);

      final unread = await repo.fetchNotices(unreadOnly: true);
      expect(unread, isEmpty);
    },
  );

  test(
    'debug switches trigger one-time load, save, and empty behaviors',
    () async {
      final (:repo, :adapter) = await buildRepo();

      adapter.failNextLoadOnce = true;
      await expectLater(repo.fetchNotices(), throwsA(isA<DioException>()));
      // Second call succeeds automatically.
      expect((await repo.fetchNotices()).length, 3);

      adapter.emptyNextLoadOnce = true;
      expect(await repo.fetchNotices(), isEmpty);
      expect((await repo.fetchNotices()).length, 3);

      adapter.failNextSaveOnce = true;
      await expectLater(repo.markAsRead('n_001'), throwsA(isA<DioException>()));
      // Read flag remained false after failed save.
      final afterFail = await repo.fetchNotices();
      expect(afterFail.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
    },
  );

  test('offline check fails GET and POST requests', () async {
    final (:repo, adapter: _) = await buildRepo(isOffline: true);

    await expectLater(repo.fetchNotices(), throwsA(isA<DioException>()));
    await expectLater(repo.markAsRead('n_001'), throwsA(isA<DioException>()));
  });
}
