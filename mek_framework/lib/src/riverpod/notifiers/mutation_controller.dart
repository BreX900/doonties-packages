import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mek/mek.dart';
import 'package:mek/src/notifiers/notifier_mount.dart';
import 'package:mek/src/notifiers/notifier_observer.dart';
import 'package:mek/src/riverpod/notifiers/_mutation.dart';
import 'package:mek/src/riverpod/notifiers/mutation_controller_v1.dart';
import 'package:mekart/mekart.dart';

typedef ErrorMutationListenerV2 = FutureOr<void> Function(Object error, StackTrace stackTrace);
typedef DataMutationListenerV2<Result> = FutureOr<void> Function(Result result);
typedef ResultMutationListenerV2<Result> = FutureOr<void> Function(Object? error, Result? result);

abstract mixin class MutationController<T>
    implements ValueListenable<MutationState<T>>, Disposable, MutationDelegate<void> {
  factory MutationController(WidgetRef ref) => MutationControllerV1(ref);

  // ignore: avoid_setters_without_getters
  set value(MutationState<T> value);

  void call<R extends T>(
    Future<R> Function(MutationRef ref) mutator, {
    bool canPop = true,
    double? progress,
    required ErrorMutationListenerV2? onError,
    DataMutationListenerV2<R>? onSuccess,
    ResultMutationListenerV2<R>? onSettled,
  }) {
    ensureCanMutate();

    final originStackTrace = StackTrace.current;
    Future<void>.sync(() async {
      try {
        await _handleRun<R>(
          canPop: canPop,
          progress: progress,
          mutator: mutator,
          onError: onError,
          onSuccess: onSuccess,
          onSettled: onSettled,
        );
      } catch (error, stackTrace) {
        if (!mounted) return;
        NotifierObserver.current.onUncaughtError(this, error, stackTrace.combine(originStackTrace));
      }
    }).unawaited;
  }

  Future<bool?> execute<R extends T>(
    Future<R> Function(MutationRef ref) mutator, {
    bool canPop = true,
    double? progress,
    required ErrorMutationListenerV2? onError,
    DataMutationListenerV2<R>? onSuccess,
    ResultMutationListenerV2<R>? onSettled,
  }) {
    ensureCanMutate();

    final originStackTrace = StackTrace.current;
    return Future.sync(() async {
      try {
        await _handleRun<R>(
          canPop: canPop,
          progress: progress,
          mutator: mutator,
          onError: onError,
          onSuccess: onSuccess,
          onSettled: onSettled,
        );
        if (!mounted) return null;
        return true;
      } catch (error, stackTrace) {
        if (!mounted) return null;
        NotifierObserver.current.onUncaughtError(this, error, stackTrace.combine(originStackTrace));
        return false;
      }
    });
  }

  @protected
  void ensureCanMutate() {
    if (!mounted) throw StateError("Can't mutate if is closed!");
    if (value.isPending) throw StateError("Can't mutate if is mutating!");
  }

  @protected
  ProviderContainer readProviderContainer();

  @protected
  Future<R> run<R extends T>({
    required bool canPop,
    required double? progress,
    required Future<R> Function(MutationRef ref) mutator,
  }) async {
    value = value.toPending(canPop: canPop, progress: progress);

    final ref = MutationRefImpl(readProviderContainer(), this, null);
    try {
      final result = await mutator(ref);
      ref.dispose();
      if (!mounted) return result;

      value = value.toSuccess(data: result);

      return result;
    } catch (error, stackTrace) {
      ref.dispose();
      if (!mounted) rethrow;

      value = value.toFailed(error: error, stackTrace: stackTrace);

      rethrow;
    }
  }

  @override
  void updateProgress(void arg, double value) {
    final state = this.value;
    if (state is! MutationPending<T>) {
      lg.info("Bloc isn't mutating! Cant update progress state. $this");
      return;
    }
    this.value = state.toPending(canPop: state.canPop, progress: value);
  }

  Future<R> _handleRun<R extends T>({
    required bool canPop,
    required double? progress,
    required Future<R> Function(MutationRef ref) mutator,
    required ErrorMutationListenerV2? onError,
    required DataMutationListenerV2<R>? onSuccess,
    required ResultMutationListenerV2<R>? onSettled,
  }) async {
    try {
      final result = await run(canPop: canPop, progress: progress, mutator: mutator);
      if (!mounted) return result;

      unawaited(_tryCall1(onSuccess, result));
      unawaited(_tryCall2(onSettled, null, result));

      return result;
    } catch (error, stackTrace) {
      if (!mounted) rethrow;
      unawaited(_tryCall2(onError, error, stackTrace));
      unawaited(_tryCall2(onSettled, error, null));

      rethrow;
    }
  }

  Future<void>? _tryCall1<T1>(FutureOr<void> Function(T1)? fn, T1 $1) async {
    if (fn == null) return;
    try {
      await fn($1);
    } catch (error, stackTrace) {
      NotifierObserver.current.onUncaughtError(this, error, stackTrace);
    }
  }

  Future<void>? _tryCall2<T1, T2>(FutureOr<void> Function(T1, T2)? fn, T1 $1, T2 $2) async {
    if (fn == null) return;
    try {
      await fn($1, $2);
    } catch (error, stackTrace) {
      NotifierObserver.current.onUncaughtError(this, error, stackTrace);
    }
  }
}

final class CombinedStackTrace._(final StackTrace top, final StackTrace bottom)
    implements StackTrace {
  @override
  String toString() => '$top\n$bottom';
}

extension CombineStackTraceExtension on StackTrace {
  StackTrace combine(StackTrace bottom) {
    if (bottom == .empty) return this;
    if (this == .empty) return bottom;
    return CombinedStackTrace._(this, bottom);
  }
}
