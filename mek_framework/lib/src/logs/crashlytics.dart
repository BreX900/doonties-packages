import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekart/mekart.dart';

abstract class Crashlytics {
  static late final Crashlytics instance;
  static late final ProviderObserver providerObserver;

  const Crashlytics._();

  void log(LogRecord record);

  void reportDartError(Object error, StackTrace stackTrace);

  void reportFlutterError({required FlutterErrorDetails details});
}
