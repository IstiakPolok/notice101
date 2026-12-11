import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_prefs_provider.dart';
import 'features/notices/data/datasources/mock_notices_adapter.dart';
import 'features/notices/data/datasources/notices_local_storage.dart';
import 'features/notices/data/repositories/notices_repository_impl.dart';
import 'features/notices/domain/repositories/notices_debug_controls.dart';
import 'features/notices/domain/repositories/notices_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final localStorage = NoticesLocalStorage(prefs);
  final mockAdapter = MockNoticesAdapter(localStorage: localStorage);
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..httpClientAdapter = mockAdapter;
  final noticesRepository = NoticesRepositoryImpl(dio);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticesRepositoryProvider.overrideWithValue(noticesRepository),
          noticesDebugControlsProvider.overrideWithValue(mockAdapter),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
