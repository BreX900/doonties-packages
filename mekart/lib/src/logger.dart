import 'dart:developer' as developer_lib;

import 'package:meta/meta.dart';

const lg = _Logger();

typedef LoggerReporter = void Function(LogRecord record);

enum LogLevel { off, finest, finer, fine, config, info, warning, severe, shout }

final class LogRecord({
  required final DateTime createdAt,
  required final LogLevel level,
  required final String message,
  required final Object? error,
  required final StackTrace? stackTrace,
}) {
  @override
  String toString() {
    var text = '[${level.name} $createdAt]: $message';
    if (error case final error?) text += '\n$error';
    if (stackTrace case final stackTrace?) text += '\n$stackTrace';
    return text;
  }
}
// {
//   factory LogRecord.fromJson(Map<String, dynamic> map) => LogRecord(createdAt: DateTime.parse(map['createdAt']),
//       level: LogLevel.fromJson(level), message: map['message'], error: error, stackTrace: stackTrace);
//   Map<String, dynamic> toJson() => _$LogRecordToJson(this);
// }

abstract final class const Logger._() {
  static LogLevel level = LogLevel.finest;

  static LoggerReporter? reporter = _reportToConsoleUsingLog;

  factory(LoggerReporter reporter) = _LoggerDetached;

  void finest(String message) => log(.finest, message);

  void finer(String message) => log(.finer, message);

  void fine(String message) => log(.fine, message);

  void config(String message) => log(.config, message);

  void info(String message) => log(.info, message);

  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      log(.warning, message, error, stackTrace);

  void severe(String message, Object error, StackTrace stackTrace) =>
      log(.severe, message, error, stackTrace);

  void shout(String message, Object error, StackTrace stackTrace) =>
      log(.shout, message, error, stackTrace);

  void log(LogLevel level, String message, [Object? error, StackTrace? stackTrace]) {
    if (level.index < Logger.level.index) return;

    final record = LogRecord(
      createdAt: DateTime.now(),
      level: level,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );
    report(record);
  }

  @protected
  void report(LogRecord record);
}

final class const _Logger() extends Logger {
  this : super._();

  @protected
  @override
  void report(LogRecord record) => Logger.reporter?.call(record);
}

final class const _LoggerDetached(final LoggerReporter reporter) extends Logger {
  this : super._();

  @protected
  @override
  void report(LogRecord record) => reporter.call(record);
}

void _reportToConsoleUsingLog(LogRecord record) {
  developer_lib.log(
    record.message,
    time: record.createdAt,
    name: record.level.name,
    error: record.error,
    stackTrace: record.stackTrace,
  );
}
