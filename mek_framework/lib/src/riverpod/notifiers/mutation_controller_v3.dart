import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mek/mek.dart';
import 'package:mek/src/notifiers/notifier_mount.dart';

class MutationStatus._({required final bool canPop, required final bool isPending}) {
  new idle() : this._(canPop: true, isPending: false);

  new pending({required bool canPop}) : this._(canPop: canPop, isPending: true);
}

class MutationControllerV3<T> extends ValueNotifier<MutationState<T>>
    with MutationController<T>, DisposableMixin {
  final ProviderContainer _providerContainer;
  final ValueNotifier<MutationStatus> _statusKeyNotifier;

  MutationControllerV3(this._providerContainer, this._statusKeyNotifier)
    : super(
        _statusKeyNotifier.value.isPending
            ? MutationPending<T>(canPop: _statusKeyNotifier.value.canPop)
            : MutationIdle<T>(),
      ) {
    _statusKeyNotifier.addListener(_onStatusKeyChange);
  }

  @override
  ProviderContainer readProviderContainer() => _providerContainer;

  @override
  Future<R> run<R extends T>({
    required bool canPop,
    required double? progress,
    required Future<R> Function(MutationRef ref) mutator,
  }) async {
    _statusKeyNotifier.removeListener(_onStatusKeyChange);
    _statusKeyNotifier.value = .pending(canPop: canPop);
    try {
      return await super.run(canPop: canPop, progress: progress, mutator: mutator);
    } finally {
      if (mounted) _statusKeyNotifier.value = .idle();
      if (mounted) _statusKeyNotifier.addListener(_onStatusKeyChange);
    }
  }

  @override
  void ensureCanMutate() {
    if (_statusKeyNotifier.value.isPending) throw StateError('Cant mutate');
    super.ensureCanMutate();
  }

  void _onStatusKeyChange() {
    final status = _statusKeyNotifier.value;
    value = status.isPending
        ? value.toPending(canPop: status.canPop, progress: null)
        : value.toIdle();
  }
}
