import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app.dart';
import 'package:notice101/core/storage/shared_prefs_provider.dart';
import 'package:notice101/features/notices/data/datasources/mock_notices_adapter.dart';
import 'package:notice101/features/notices/data/datasources/notices_local_storage.dart';
import 'package:notice101/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:notice101/features/notices/domain/repositories/notices_debug_controls.dart';
import 'package:notice101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_options_sheet.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_skeleton_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAssetBundle extends CachingAssetBundle {
  _TestAssetBundle(this._payload);

  final Map<String, dynamic> _payload;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return jsonEncode(_payload);
  }

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();
}

class _InMemoryAssetLoader extends AssetLoader {
  const _InMemoryAssetLoader(this._translations);

  final Map<String, Map<String, dynamic>> _translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return _translations[locale.languageCode];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, Map<String, dynamic>> translations;

  setUpAll(() {
    translations = {
      'en':
          jsonDecode(File('assets/translations/en.json').readAsStringSync())
              as Map<String, dynamic>,
      'bn':
          jsonDecode(File('assets/translations/bn.json').readAsStringSync())
              as Map<String, dynamic>,
    };
  });

  final mockData = <String, dynamic>{
    'notices': [
      {
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class rescheduled',
        'title_bn': 'ক্লাসের সময় পরিবর্তন',
        'body_en': 'Tomorrow Math moves from 4 PM to 5 PM.',
        'body_bn': 'আগামীকালের গণিত ক্লাস ৫টায় হবে।',
        'published_at': '09:45:00',
        'is_read': false,
      },
      {
        'id': 'n_002',
        'category': 'exams',
        'title_en': 'Exam routine published',
        'title_bn': 'পরীক্ষার রুটিন প্রকাশিত হয়েছে',
        'body_en': 'Mid-term routine is now available.',
        'body_bn': 'মিড-টার্ম রুটিন প্রকাশ হয়েছে।',
        'published_at': '11:30:00',
        'is_read': false,
      },
      {
        'id': 'n_003',
        'category': 'general',
        'title_en': 'Holiday notice',
        'title_bn': 'ছুটির বিজ্ঞপ্তি',
        'body_en': 'Classes are off Monday.',
        'body_bn': 'সোমবার ক্লাস বন্ধ।',
        'published_at': '15:00:00',
        'is_read': true,
      },
    ],
  };

  Future<MockNoticesAdapter> pumpNoticeApp(
    WidgetTester tester, {
    Duration fetchDelay = Duration.zero,
  }) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final storage = NoticesLocalStorage(prefs);
    final adapter = MockNoticesAdapter(
      localStorage: storage,
      assetBundle: _TestAssetBundle(mockData),
      fetchDelay: fetchDelay,
      saveDelay: Duration.zero,
      isOfflineCheck: () async => false,
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
      ..httpClientAdapter = adapter;
    final repo = NoticesRepositoryImpl(dio);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        assetLoader: _InMemoryAssetLoader(translations),
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            noticesRepositoryProvider.overrideWithValue(repo),
            noticesDebugControlsProvider.overrideWithValue(adapter),
          ],
          child: const NoticeApp(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return adapter;
  }

  testWidgets('shows skeleton loader during delay, then renders notices', (
    tester,
  ) async {
    await pumpNoticeApp(tester, fetchDelay: const Duration(milliseconds: 300));

    expect(find.byType(NoticesSkeletonList), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byType(NoticesSkeletonList), findsNothing);
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets(
    'tapping notice expands in place and marks read; mark all works',
    (tester) async {
      await pumpNoticeApp(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Class rescheduled'));
      await tester.pumpAndSettle();

      expect(
        find.text('Tomorrow Math moves from 4 PM to 5 PM.'),
        findsOneWidget,
      );
      expect(find.text('1'), findsWidgets);

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Unread'));
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
    },
  );

  testWidgets('failed save rolls back unread state and shows retry snackbar', (
    tester,
  ) async {
    final adapter = await pumpNoticeApp(tester);
    await tester.pumpAndSettle();

    adapter.failNextSaveOnce = true;

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    // Unread count rolled back to 2.
    expect(find.text('2'), findsWidgets);
  });

  testWidgets(
    'toggling theme in options sheet updates theme and closes sheet',
    (tester) async {
      await pumpNoticeApp(tester);
      await tester.pumpAndSettle();

      final initialBrightness = Theme.of(
        tester.element(find.byType(Scaffold)),
      ).brightness;

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(NoticesOptionsSheet), findsOneWidget);

      await tester.tap(find.text('Toggle theme'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticesOptionsSheet), findsNothing);
      final updatedBrightness = Theme.of(
        tester.element(find.byType(Scaffold)),
      ).brightness;
      expect(updatedBrightness, isNot(initialBrightness));
    },
  );
}
