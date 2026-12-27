import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mek/mek.dart';
import 'package:mek/src/riverpod/notifiers/mutation_controller_v3.dart';

mixin MutableStateMixinV3<T extends StatefulWidget> on State<T> {
  ModalRoute<dynamic>? _route;
  late final _PopEntry _popEntry;
  final _canPopNotifier = ValueNotifier(true);

  late final _providerContainer = ProviderScope.containerOf(context, listen: false);

  var _elements = <Object?, _MutationElement>{};
  final _isPendingNotifier = ValueNotifier(false);
  var _isListening = false;

  bool get isPending {
    if (!_isListening) {
      _isListening = true;
      _isPendingNotifier.addListener(() => setState(() {}));
    }
    return _isPendingNotifier.value;
  }

  @Deprecated('In favour of mutation function')
  MutationController<Object?> get mutator => mutation(null);

  @optionalTypeArgs
  MutationController<R> mutation<R>(Object? key) {
    final element = _elements.putIfAbsent(key, () {
      return _MutationElement(providerContainer: _providerContainer)
        .._notifier.addListener(() {
          _isPendingNotifier.value = _elements.values.any((e) => e._notifier.value.isPending);
          _canPopNotifier.value = _elements.entries.every((e) {
            return !e.value._notifier.value.isPending || e.value._notifier.value.canPop;
          });
        });
    });
    return element.getController<R>();
  }

  @override
  void initState() {
    super.initState();
    _popEntry = _PopEntry(_canPopNotifier);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final ModalRoute<dynamic>? nextRoute = ModalRoute.of(context);
    if (nextRoute != _route) {
      _route?.unregisterPopEntry(_popEntry);
      _route = nextRoute;
      _route?.registerPopEntry(_popEntry);
    }

    assert(
      _providerContainer == ProviderScope.containerOf(context),
      'Not support provider container change',
    );
  }

  @override
  void dispose() {
    _route?.unregisterPopEntry(_popEntry);
    _canPopNotifier.dispose();
    for (final element in _elements.values) {
      element.dispose();
    }
    _elements = const {};
    _isPendingNotifier.dispose();
    super.dispose();
  }
}

class _MutationElement({required final ProviderContainer providerContainer}) {
  final _notifier = ValueNotifier(MutationStatus.idle());
  var _controllers = <Type, MutationController<Object?>>{};

  MutationController<R> getController<R>() {
    final controller = _controllers.putIfAbsent(R, () {
      return MutationControllerV3<R>(providerContainer, _notifier);
    });
    return controller as MutationController<R>;
  }

  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers = const {};
    _notifier.dispose();
  }
}

class _PopEntry(final ValueNotifier<bool> _notifier) extends PopEntry<dynamic> {
  @override
  ValueListenable<bool> get canPopNotifier => _notifier;
}
