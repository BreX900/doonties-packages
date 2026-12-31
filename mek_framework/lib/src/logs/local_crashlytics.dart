import 'dart:developer' as developer_lib;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mek/src/logs/crashlytics.dart';
import 'package:mekart/mekart.dart'
    '';

class const LocalCrashlytics._() implements Crashlytics {
  static void ensureInitialized() {
    Crashlytics.instance = const LocalCrashlytics._();
    Crashlytics.providerObserver = const _LocalProviderObserver();
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      Crashlytics.instance.reportDartError(error, stackTrace);
      return true;
    };
    FlutterError.onError = (details) {
      Crashlytics.instance.reportFlutterError(details: details);
    };
    Logger.reporter = Crashlytics.instance.log;
  }

  @override
  void log(LogRecord record) {
    developer_lib.log(
      record.message,
      time: record.createdAt,
      name: record.level.name,
      error: record.error,
      stackTrace: record.stackTrace,
    );
  }

  @override
  void reportDartError(Object error, StackTrace stackTrace) {
    final details = FlutterErrorDetails(library: 'dart', exception: error, stack: stackTrace);
    FlutterError.presentError(details);
  }

  @override
  void reportFlutterError({required FlutterErrorDetails details}) {
    FlutterError.presentError(details);
  }
}

final class _LocalProviderObserver extends ProviderObserver {
  const _LocalProviderObserver();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    final details = FlutterErrorDetails(library: 'riverpod', exception: error, stack: stackTrace);
    FlutterError.presentError(details);
  }
}
