import 'dart:async';

import 'package:flutter/foundation.dart';

extension ListenChangesListenableExtension on Listenable {
  void Function() listenChanges(void Function() listener, {bool fireImmediately = false}) {
    addListener(listener);
    if (fireImmediately) Zone.current.runGuarded(listener);
    return () => removeListener(listener);
  }
}

extension ListenValueListenableExtension<T> on ValueListenable<T> {
  void Function() listenValue(void Function(T value) listener, {bool fireImmediately = false}) {
    void onChange() => listener(value);
    addListener(onChange);
    if (fireImmediately) Zone.current.runUnaryGuarded(listener, value);
    return () => removeListener(onChange);
  }
}
