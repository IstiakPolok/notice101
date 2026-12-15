import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../domain/repositories/notices_debug_controls.dart';
import 'internet_reachability_stub.dart'
    if (dart.library.io) 'internet_reachability_io.dart';
import 'notices_local_storage.dart';

const _mockAssetPath = 'assets/mock/notices.json';

/// Custom Dio [HttpClientAdapter] backed by the local mock JSON asset.
///
/// Keeps read flags in memory (mirrored to [NoticesLocalStorage] so they
/// survive restarts) and supports deterministic one-time failure switches plus
/// real offline detection.
class MockNoticesAdapter implements HttpClientAdapter, NoticesDebugControls {
  MockNoticesAdapter({
    required NoticesLocalStorage localStorage,
    AssetBundle? assetBundle,
    this.fetchDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 450),
    Future<bool> Function()? isOfflineCheck,
  }) : _localStorage = localStorage,
       _assetBundle = assetBundle ?? rootBundle,
       _isOfflineCheck = isOfflineCheck ?? _defaultOfflineCheck;

  final NoticesLocalStorage _localStorage;
  final AssetBundle _assetBundle;
  final Duration fetchDelay;
  final Duration saveDelay;
  final Future<bool> Function() _isOfflineCheck;

  List<Map<String, dynamic>>? _memoryStore;

  @override
  bool failNextLoadOnce = false;

  @override
  bool failNextSaveOnce = false;

  @override
  bool emptyNextLoadOnce = false;

  @override
  Future<void> resetSavedReadState() async {
    await _localStorage.clear();
    _memoryStore = null;
  }

  static Future<bool> _defaultOfflineCheck() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.isEmpty ||
          results.every((r) => r == ConnectivityResult.none)) {
        return true;
      }
    } catch (_) {
      // Headless tests or unsupported platforms fall through to reachability.
    }

    // Interface up does not guarantee internet (e.g. Wi-Fi with no internet
    // or emulator host offline), so verify actual DNS reachability.
    final reachable = await hasDnsReachability();
    return !reachable;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (method == 'GET' && path == '/notices') {
      return _handleGetNotices(options);
    }

    if (method == 'POST' && path == '/notices/read-all') {
      return _handleMarkAllRead(options);
    }

    final singleReadMatch = RegExp(
      r'^/notices/([^/]+)/(read|unread)$',
    ).firstMatch(path);
    if (method == 'POST' && singleReadMatch != null) {
      final id = singleReadMatch.group(1)!;
      final markRead = singleReadMatch.group(2) == 'read';
      return _handleSetReadStatus(options, id: id, isRead: markRead);
    }

    return _jsonResponse(404, {'message': 'Route not found: $method $path'});
  }

  Future<ResponseBody> _handleGetNotices(RequestOptions options) async {
    if (fetchDelay > Duration.zero) {
      await Future<void>.delayed(fetchDelay);
    }

    if (failNextLoadOnce) {
      failNextLoadOnce = false;
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Simulated load failure',
      );
    }

    if (await _isOfflineCheck()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    if (emptyNextLoadOnce) {
      emptyNextLoadOnce = false;
      return _jsonResponse(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': <Map<String, dynamic>>[],
      });
    }

    final items = await _ensureLoaded();
    final unreadOnly = options.queryParameters['filter'] == 'unread';
    final filtered = unreadOnly
        ? items.where((item) => item['is_read'] != true).toList()
        : items;

    return _jsonResponse(200, {
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'notices': filtered.map(Map<String, dynamic>.from).toList(),
    });
  }

  Future<ResponseBody> _handleSetReadStatus(
    RequestOptions options, {
    required String id,
    required bool isRead,
  }) async {
    if (saveDelay > Duration.zero) {
      await Future<void>.delayed(saveDelay);
    }

    if (failNextSaveOnce) {
      failNextSaveOnce = false;
      return _jsonResponse(500, {'message': 'Simulated save failure'});
    }

    if (await _isOfflineCheck()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final items = await _ensureLoaded();
    final index = items.indexWhere((item) => item['id'] == id);
    if (index == -1) {
      return _jsonResponse(404, {'message': 'Notice not found'});
    }

    items[index]['is_read'] = isRead;
    await _localStorage.setReadStatus(id, isRead);

    return _jsonResponse(200, {'id': id, 'is_read': isRead});
  }

  Future<ResponseBody> _handleMarkAllRead(RequestOptions options) async {
    if (saveDelay > Duration.zero) {
      await Future<void>.delayed(saveDelay);
    }

    if (failNextSaveOnce) {
      failNextSaveOnce = false;
      return _jsonResponse(500, {'message': 'Simulated save failure'});
    }

    if (await _isOfflineCheck()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final items = await _ensureLoaded();
    var updated = 0;
    final ids = <String>[];

    for (final item in items) {
      final id = item['id'] as String;
      ids.add(id);
      if (item['is_read'] != true) {
        item['is_read'] = true;
        updated++;
      }
    }

    await _localStorage.markAllAsRead(ids);
    return _jsonResponse(200, {'updated': updated});
  }

  Future<List<Map<String, dynamic>>> _ensureLoaded() async {
    if (_memoryStore != null) return _memoryStore!;

    // Comment out the lines below and return `[]` to test the empty state directly.
    final rawJson = await _assetBundle.loadString(_mockAssetPath);
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawNotices = (decoded['notices'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    final savedOverrides = _localStorage.loadReadOverrides();
    _memoryStore = rawNotices.map((item) {
      final copy = Map<String, dynamic>.from(item);
      final id = copy['id'] as String;
      if (savedOverrides.containsKey(id)) {
        copy['is_read'] = savedOverrides[id];
      }
      return copy;
    }).toList();

    return _memoryStore!;
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
