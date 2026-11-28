import 'dart:developer' as developer_lib;

const lg = Logger._();

typedef LoggerReporter = void Function(LogRecord record);

enum LogLevel { off, finest, finer, fine, config, info, warning, severe, shout }

final class LogRecord {
  final DateTime createdAt;
  final LogLevel level;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;

  const LogRecord({
    required this.createdAt,
    required this.level,
    required this.message,
    required this.error,
    required this.stackTrace,
  });
}

final class Logger {
  const Logger._();

  static LogLevel level = LogLevel.finest;

  static LoggerReporter? reporter = _reportToConsoleUsingLog;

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
    final reporter = Logger.reporter;
    if (reporter == null) return;

    if (level.index < Logger.level.index) return;

    final record = LogRecord(
      createdAt: DateTime.now(),
      level: level,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );
    reporter(record);
  }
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
