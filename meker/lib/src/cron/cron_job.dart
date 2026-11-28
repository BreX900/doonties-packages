import 'dart:async';

import 'package:mek_data_class/mek_data_class.dart';
import 'package:mekart/mekart.dart';
import 'package:meta/meta.dart';
import 'package:timezone/timezone.dart' as tz;

enum CronStatus { idle, waiting, executing, error, success }

class const CronState({
  required final int count,
  required final CronStatus status,
  required final DateTime? startsAt,
  required final DateTime? startedAt,
  required final Duration? completedIn,
  required final (Object, StackTrace)? errorAndStackTrace,
  required final String? successMessage,
}) {
  factory CronState.idle() => const CronState(
    count: 0,
    status: .idle,
    startsAt: null,
    startedAt: null,
    completedIn: null,
    errorAndStackTrace: null,
    successMessage: null,
  );

  // CronState _toIdle() => copyWith(status: .idle);

  CronState _toWaiting(DateTime startsAt) => copyWith(status: .waiting, startsAt: startsAt);

  CronState _toExecuting(DateTime startedAt) => copyWith(
    count: count + 1,
    status: .executing,
    startedAt: startedAt,
    completedIn: null,
    errorAndStackTrace: null,
    successMessage: null,
  );

  CronState _toError(Duration completedIn, Object error, StackTrace stackTrace) =>
      copyWith(status: .error, completedIn: completedIn, errorAndStackTrace: (error, stackTrace));

  CronState _toSuccess(Duration completedIn, String message) =>
      copyWith(status: .success, completedIn: completedIn, successMessage: message);

  CronState copyWith({
    FutureOr<int> count = const Unspecified(),
    FutureOr<DateTime> startsAt = const Unspecified(),
    FutureOr<DateTime?> startedAt = const Unspecified(),
    FutureOr<Duration?> completedIn = const Unspecified(),
    FutureOr<CronStatus> status = const Unspecified(),
    FutureOr<(Object, StackTrace)?> errorAndStackTrace = const Unspecified(),
    FutureOr<String?> successMessage = const Unspecified(),
  }) {
    return CronState(
      count: Unspecified.resolve(this.count, count),
      startsAt: Unspecified.resolve(this.startsAt, startsAt),
      startedAt: Unspecified.resolve(this.startedAt, startedAt),
      completedIn: Unspecified.resolve(this.completedIn, completedIn),
      status: Unspecified.resolve(this.status, status),
      errorAndStackTrace: Unspecified.resolve(this.errorAndStackTrace, errorAndStackTrace),
      successMessage: Unspecified.resolve(this.successMessage, successMessage),
    );
  }
}

final class CronContext._({required final DateTime startedAt, required final int count});

@optionalTypeArgs
final class CronJob(
  final String name,
  final Future<String> Function(CronContext context) _executor, {
  final String timezone = 'Etc/UTC',
  final List<int>? weekdays,
  final List<int>? days,
  final List<int>? hours,
  final List<int>? minutes,
}) {
  static const String europeRome = 'Europe/Rome';

  var _state = CronState.idle();

  String get _prefix => 'CronJob.$name:';

  CronState get state => _state;

  this
    : assert(
        (weekdays != null && weekdays.isNotEmpty) ||
            (days != null && days.isNotEmpty) ||
            (hours != null && hours.isNotEmpty) ||
            (minutes != null && minutes.isNotEmpty),
      );

  Future<void> wait(DateTime startsAt, Duration duration) async {
    _state = _state._toWaiting(startsAt);

    lg.info('$_prefix ⏳ Waiting $duration, so will starts at ${startsAt.toIso8601String()}.');

    await Future<void>.delayed(duration);
  }

  Future<String> execute() async {
    final startedAt = tz.TZDateTime.now(tz.getLocation(timezone));
    _state = _state._toExecuting(startedAt);
    try {
      final context = CronContext._(startedAt: startedAt, count: _state.count);
      final message = await _executor(context);

      final endedAt = tz.TZDateTime.now(tz.getLocation(timezone));
      _state = _state._toSuccess(endedAt.difference(startedAt), message);
      return message;
    } catch (error, stackTrace) {
      final endedAt = tz.TZDateTime.now(tz.getLocation(timezone));
      _state = _state._toError(endedAt.difference(startedAt), error, stackTrace);
      rethrow;
    }
  }

  Future<void> executeGuarded() async {
    lg.info('$_prefix 🚜 Working...');
    try {
      final message = await execute();
      lg.info('$_prefix ✅ Completed: $message');
    } catch (error, stackTrace) {
      lg.severe('$_prefix 🆘 Terminated with error!', error, stackTrace);
    }
  }
}
