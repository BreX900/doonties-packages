import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mek/src/notifiers/notifier_mount.dart';

abstract class MutationRef with Disposable, DisposableMixin {
  final ProviderContainer _ref;
  var _dependencies = <ProviderListenable<Object?>, ProviderSubscription>{};

  MutationRef(this._ref);

  T read<T>(ProviderListenable<T> provider) {
    debugEnsureIsMounted();
    return _subscribe(provider).read();
  }

  T refresh<T>(Refreshable<T> provider) {
    debugEnsureIsMounted();
    final result = _ref.refresh(provider);
    _subscribe(provider);
    return result;
  }

  void invalidate(ProviderOrFamily provider, {bool asReload = false}) {
    debugEnsureIsMounted();
    _ref.invalidate(provider, asReload: asReload);
  }

  Future<T> readOrRefresh<T>(Refreshable<Future<T>> refreshable) async {
    try {
      return await read(refreshable);
    } on Object {
      return await refresh(refreshable);
    }
  }

  void updateProgress(double value);

  ProviderSubscription<T> _subscribe<T>(ProviderListenable<T> provider) {
    return _dependencies.putIfAbsent(provider, () => _ref.listen(provider, (_, _) {}))
        as ProviderSubscription<T>;
  }

  @override
  void dispose() {
    for (final subscription in _dependencies.values) {
      subscription.close();
    }
    _dependencies = const {};
    super.dispose();
  }
}
