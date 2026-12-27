import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mek/mek.dart';
import 'package:mek/src/notifiers/notifier_mount.dart';

class MutationControllerV1<T> extends ValueNotifier<MutationState<T>>
    with MutationController<T>, DisposableMixin {
  final ValueNotifier<int>? _parent;
  final ProviderContainer Function() _containerReader;

  MutationControllerV1(WidgetRef ref)
    : _containerReader = (() => ref.container),
      _parent = null,
      super(MutationIdle<T>());

  MutationControllerV1.internal(this._containerReader, [this._parent]) : super(MutationIdle<T>());

  @override
  ProviderContainer readProviderContainer() => _containerReader();

  @override
  Future<R> run<R extends T>({
    required bool canPop,
    required double? progress,
    required Future<R> Function(MutationRef ref) mutator,
  }) async {
    _parent?.value += 1;
    try {
      return await super.run(canPop: canPop, progress: progress, mutator: mutator);
    } finally {
      if (mounted) _parent?.value -= 1;
    }
  }
}
