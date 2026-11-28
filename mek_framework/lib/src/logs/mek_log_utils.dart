import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class MekLogUtils {
  static const ProviderObserver provider = _ProviderObserver();

  static bool handlePlatformError(Object error, StackTrace stackTrace) {
    final details = FlutterErrorDetails(library: '-', exception: error, stack: stackTrace);
    FlutterError.presentError(details);
    return true;
  }

  static void handleFlutterError(FlutterErrorDetails details) {
    FlutterError.presentError(details);
  }
}

final class _ProviderObserver extends ProviderObserver {
  const _ProviderObserver();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    final details = FlutterErrorDetails(library: 'riverpod', exception: error, stack: stackTrace);
    FlutterError.onError?.call(details);
  }
}
