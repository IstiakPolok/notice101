// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_debug_controls.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticesDebugControls)
final noticesDebugControlsProvider = NoticesDebugControlsProvider._();

final class NoticesDebugControlsProvider
    extends
        $FunctionalProvider<
          NoticesDebugControls,
          NoticesDebugControls,
          NoticesDebugControls
        >
    with $Provider<NoticesDebugControls> {
  NoticesDebugControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDebugControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDebugControlsHash();

  @$internal
  @override
  $ProviderElement<NoticesDebugControls> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesDebugControls create(Ref ref) {
    return noticesDebugControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesDebugControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesDebugControls>(value),
    );
  }
}

String _$noticesDebugControlsHash() =>
    r'495572c5e11add18b0fcfc17499170abd102aff1';
