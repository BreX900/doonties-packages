import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mekart/mekart.dart';

extension MutationProviderExtensions on ProviderListenable<MutationState<Object?>> {
  ProviderListenable<bool> get isIdle => select(_isIdle);
  ProviderListenable<bool> get isPending => select(_isMutating);
  ProviderListenable<double?> get progress => select((state) => state.progress);

  static bool _isIdle(MutationState<Object?> state) => state.isIdle;

  static bool _isMutating(MutationState<Object?> state) => state.isPending;
}

sealed class MutationState<TData> with EquatableAndDescribable {
  const MutationState();

  bool get isIdle => this is MutationIdle<TData>;

  bool get isPending => this is MutationPending<TData>;

  bool get hasError => this is MutationError<TData>;

  bool get isSuccess => this is MutationSuccess<TData>;

  Object? get errorOrNull => whenOrNull(failed: (error) => error);

  double? get progress => null;

  const factory MutationState.idle() = MutationIdle<TData>;

  const factory MutationState.pending() = MutationPending<TData>;

  const factory MutationState.loading({double? progress}) = MutationPending<TData>;

  const factory MutationState.failed(Object error, StackTrace stackTrace) = MutationError<TData>;

  const factory MutationState.error(Object error, StackTrace stackTrace) = MutationError<TData>;

  const factory MutationState.success({required TData data}) = MutationSuccess<TData>;

  MutationState<TData> toIdle() => MutationIdle<TData>();

  MutationState<TData> toPending({required bool canPop, required double? progress}) =>
      MutationPending<TData>(canPop: canPop, progress: progress);

  MutationState<TData> toFailed({required Object error, required StackTrace stackTrace}) =>
      MutationError(error, stackTrace);

  MutationState<TData> toSuccess({required TData data}) => MutationSuccess(data: data);

  R map<R>({
    required R Function(MutationIdle<TData> state) idle,
    required R Function(MutationPending<TData> state) pending,
    required R Function(MutationError<TData> state) failed,
    required R Function(MutationSuccess<TData> state) success,
  }) => switch (this) {
    final MutationIdle<TData> state => idle(state),
    final MutationPending<TData> state => pending(state),
    final MutationError<TData> state => failed(state),
    final MutationSuccess<TData> state => success(state),
  };

  R maybeMap<R>({
    R Function(MutationIdle<TData> state)? idle,
    R Function(MutationPending<TData> state)? pending,
    R Function(MutationError<TData> state)? failed,
    R Function(MutationSuccess<TData> state)? success,
    required R Function(MutationState<TData>) orElse,
  }) => map(
    idle: idle ?? orElse,
    pending: pending ?? orElse,
    failed: failed ?? orElse,
    success: success ?? orElse,
  );

  R? mapOrNull<R>({
    R Function(MutationIdle<TData> state)? idle,
    R Function(MutationPending<TData> state)? pending,
    R Function(MutationError<TData> state)? failed,
    R Function(MutationSuccess<TData> state)? success,
  }) {
    R? orNull(_) => null;
    return map(
      idle: idle ?? orNull,
      pending: pending ?? orNull,
      failed: failed ?? orNull,
      success: success ?? orNull,
    );
  }

  R when<R>({
    required R Function() idle,
    required R Function() pending,
    required R Function(Object error) failed,
    required R Function(TData data) success,
  }) => switch (this) {
    final MutationIdle<TData> _ => idle(),
    final MutationPending<TData> _ => pending(),
    final MutationError<TData> state => failed(state.error),
    final MutationSuccess<TData> state => success(state.data),
  };

  R maybeWhen<R>({
    R Function()? idle,
    R Function()? pending,
    R Function(Object error)? failed,
    R Function(TData data)? success,
    required R Function() orElse,
  }) => map(
    idle: (_) => idle == null ? orElse() : idle(),
    pending: (_) => pending == null ? orElse() : pending(),
    failed: (state) => failed == null ? orElse() : failed(state.error),
    success: (state) => success == null ? orElse() : success(state.data),
  );

  R? whenOrNull<R>({
    R Function()? idle,
    R Function()? pending,
    R Function(Object error)? failed,
    R Function(TData data)? success,
  }) => map(
    idle: (_) => idle?.call(),
    pending: (_) => pending?.call(),
    failed: (state) => failed?.call(state.error),
    success: (state) => success?.call(state.data),
  );

  @override
  Map<String, Object?> get props => {};
}

typedef IdleMutation<TData> = MutationIdle<TData>;

class MutationIdle<TData> extends MutationState<TData> {
  const MutationIdle();
}

typedef LoadingMutation<TData> = MutationPending<TData>;

class MutationPending<TData> extends MutationState<TData> {
  final bool canPop;
  @override
  final double? progress;

  const MutationPending({this.canPop = true, this.progress});

  @override
  Map<String, Object?> get props => super.props
    ..['canPop'] = canPop
    ..['progress'] = progress;
}

typedef FailedMutation<TData> = MutationError<TData>;

class MutationError<TData> extends MutationState<TData> {
  final Object error;
  final StackTrace stackTrace;

  const MutationError(this.error, this.stackTrace);

  @override
  Map<String, Object?> get props => super.props
    ..['error'] = error
    ..['stackTrace'] = stackTrace;
}

typedef SuccessMutation<TData> = MutationSuccess<TData>;

class MutationSuccess<TData> extends MutationState<TData> {
  final TData data;

  const MutationSuccess({required this.data});

  @override
  Map<String, Object?> get props => super.props..['data'] = data;
}
