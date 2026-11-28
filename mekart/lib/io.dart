import 'dart:io';

import 'package:mekart/src/logger.dart';

extension DirectoryExtension on Directory {
  File file(String path) => File('${this.path}${Platform.pathSeparator}$path');

  Directory directory(String path) => Directory('${this.path}${Platform.pathSeparator}$path');

  void createIfNotExistSync({bool recursive = false}) {
    if (existsSync()) return;
    createSync(recursive: recursive);
  }
}

void reportToConsoleUsingStd(LogRecord record) {
  stdout.writeln('[${record.level.name}] ${record.message}');
  if (record.error case final error?) stderr.writeln(error);
  if (record.stackTrace case final stackTrace?) stderr.writeln(stackTrace);
}
