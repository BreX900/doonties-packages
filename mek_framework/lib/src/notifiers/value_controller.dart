import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mek/mek.dart';

class ValueController<T> extends ValueNotifier<T> {
  new(super._value);

  factory ValueController.lifted(T value, ValueChanged<T> onChange) = _LiftedController<T>;

  factory ValueController.storage(ValueStorage<T> storage) = _StorageController<T>;
}

class _LiftedController<T> implements ValueController<T> {
  final T _value;
  final ValueChanged<T> onChange;

  new(this._value, this.onChange);

  @override
  bool get hasListeners => throw UnimplementedError();

  @override
  T get value => _value;

  @override
  set value(T newValue) => onChange(newValue);

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  void notifyListeners() => throw UnimplementedError();

  @override
  void dispose() => throw UnimplementedError();
}

class _StorageController<T> implements ValueController<T> {
  final ValueStorage<T> storage;

  new(this.storage);

  var _listenerRemovers = <VoidCallback, VoidCallback>{};

  @override
  bool get hasListeners => _listenerRemovers.isNotEmpty;

  @override
  T get value => storage.read();

  @override
  set value(T newValue) => storage.write(newValue);

  @override
  void addListener(VoidCallback listener) => _listenerRemovers[listener] = storage.observable
      .addListener((_) => listener(), fireImmediately: false);

  @override
  void removeListener(VoidCallback listener) => _listenerRemovers.remove(listener)?.call();

  @override
  void notifyListeners() => throw UnimplementedError();

  @override
  void dispose() {
    for (final remove in _listenerRemovers.values) {
      remove();
    }
    _listenerRemovers = const {};
  }
}

abstract class ConsumerRef {
  T watch<T>(ValueListenable<T> listenable);
}

abstract class ValueListenableConsumer extends StatefulWidget {
  const ValueListenableConsumer({super.key});

  Widget build(BuildContext context, ConsumerRef ref);

  @override
  State<StatefulWidget> createState() => _ValueListenableConsumerState();
}

class _ValueListenableConsumerState extends State<ValueListenableConsumer> implements ConsumerRef {
  var _previous = <ValueListenable<Object?>>{};
  var _current = <ValueListenable<Object?>>{};

  @override
  R watch<R>(ValueListenable<R> listenable) {
    if (_current.add(listenable)) {
      if (!_previous.remove(listenable)) listenable.addListener(_markAsDirty);
    }
    return listenable.value;
  }

  @override
  void dispose() {
    for (final listenable in _previous) {
      listenable.removeListener(_markAsDirty);
    }
    _previous = const {};
    for (final listenable in _current) {
      listenable.removeListener(_markAsDirty);
    }
    _current = const {};
    super.dispose();
  }

  void _markAsDirty() => setState(_noop);

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    _previous = _current;
    _current = {};
    try {
      return widget.build(context, this);
    } finally {
      for (final listenable in _previous) {
        listenable.removeListener(_markAsDirty);
      }
      _previous = const {};
    }
  }
}
