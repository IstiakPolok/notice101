import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_debug_controls.g.dart';

/// Exposed through the domain layer so the debug UI can toggle one-time mock
/// API failures without importing anything from the data layer.
abstract class NoticesDebugControls {
  bool get failNextLoadOnce;
  set failNextLoadOnce(bool value);

  bool get failNextSaveOnce;
  set failNextSaveOnce(bool value);

  bool get emptyNextLoadOnce;
  set emptyNextLoadOnce(bool value);

  Future<void> resetSavedReadState();
}

@Riverpod(keepAlive: true)
NoticesDebugControls noticesDebugControls(Ref ref) {
  throw UnimplementedError('noticesDebugControlsProvider must be overridden');
}
