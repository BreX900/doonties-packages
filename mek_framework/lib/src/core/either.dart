import 'dart:async';

import 'package:equatable/equatable.dart';

sealed class Union2<T, T1 extends T, T2 extends T> {
  const Union2._();

  T get value;

  const factory Union2.$1(T1 value) = Union2$1<T, T1, T2>._;

  const factory Union2.$2(T2 value) = Union2$2<T, T1, T2>._;
}

final class const Union2$1<T, T1 extends T, T2 extends T>._(@override final T1 value)
    extends Union2<T, T1, T2> {
  this : super._();
}

final class const Union2$2<T, T1 extends T, T2 extends T>._(@override final T2 value)
    extends Union2<T, T1, T2> {
  this : super._();
}

@Deprecated('In favour of Union')
sealed class Either<L, R> {
  @Deprecated('In favour of Union')
  const Either();

  L? get leftOrNull => when((left) => left, (_) => null);
  L? get rightOrNull => when((left) => left, (_) => null);

  bool get isLeft => when((_) => true, (_) => false);
  bool get isRight => when((_) => false, (_) => true);

  @Deprecated('In favour of Union')
  const factory Either.left(L value) = LeftEither<L, R>;
  @Deprecated('In favour of Union')
  const factory Either.right(R value) = RightEither<L, R>;

  T when<T>(T Function(L value) left, T Function(R value) right);

  Future<Either<TL, TR>> mapAsync<TL, TR>(
    FutureOr<TL> Function(L value) left,
    FutureOr<TR> Function(R value) right,
  ) {
    return when(
      (value) async {
        return Either.left(await left(value));
      },
      (value) async {
        return Either.right(await right(value));
      },
    );
  }
}

@Deprecated('In favour of Union')
class LeftEither<L, R> extends Either<L, R> with Equatable {
  final L value;

  @Deprecated('In favour of Union')
  const LeftEither(this.value);

  @override
  T when<T>(T Function(L value) left, T Function(R value) right) => left(value);

  @override
  List<Object?> get props => [value];
}

@Deprecated('In favour of Union')
class RightEither<L, R> extends Either<L, R> with Equatable {
  final R value;

  @Deprecated('In favour of Union')
  const RightEither(this.value);

  @override
  T when<T>(T Function(L value) left, T Function(R value) right) => right(value);

  @override
  List<Object?> get props => [value];
}
