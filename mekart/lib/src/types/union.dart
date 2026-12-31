import 'dart:async';

sealed class Union2<T1, T2> {
  const Union2._();

  const factory Union2.t1(T1 value) = Union2T1<T1, T2>._;

  const factory Union2.t2(T2 value) = Union2T2<T1, T2>._;

  R map<R>({required R Function(T1 value) t1, required R Function(T2 value) t2}) => switch (this) {
    Union2T1<T1, T2>(:final value) => t1(value),
    Union2T2<T1, T2>(:final value) => t2(value),
  };

  R when<R>(R Function(T1 value) t1, R Function(T2 value) t2) => map(t1: t1, t2: t2);
}

final class const Union2T1<T1, T2>._(final T1 value) extends Union2<T1, T2> {
  this : super._();
}

final class const Union2T2<T1, T2>._(final T2 value) extends Union2<T1, T2> {
  this : super._();
}

sealed class Union3<T1, T2, T3> {
  const Union3._();

  const factory Union3.t1(T1 value) = Union3T1<T1, T2, T3>._;

  const factory Union3.t2(T2 value) = Union3T2<T1, T2, T3>._;

  const factory Union3.t3(T3 value) = Union3T3<T1, T2, T3>._;

  R map<R>({
    required R Function(T1 value) t1,
    required R Function(T2 value) t2,
    required R Function(T3 $value) t3,
  }) => switch (this) {
    Union3T1<T1, T2, T3>(:final value) => t1(value),
    Union3T2<T1, T2, T3>(:final value) => t2(value),
    Union3T3<T1, T2, T3>(:final value) => t3(value),
  };
}

final class const Union3T1<T1, T2, T3>._(final T1 value) extends Union3<T1, T2, T3> {
  this : super._();
}

final class const Union3T2<T1, T2, T3>._(final T2 value) extends Union3<T1, T2, T3> {
  this : super._();
}

final class const Union3T3<T1, T2, T3>._(final T3 value) extends Union3<T1, T2, T3> {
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
class LeftEither<L, R> extends Either<L, R> {
  final L value;

  @Deprecated('In favour of Union')
  const LeftEither(this.value);

  @override
  T when<T>(T Function(L value) left, T Function(R value) right) => left(value);
}

@Deprecated('In favour of Union')
class RightEither<L, R> extends Either<L, R> {
  final R value;

  @Deprecated('In favour of Union')
  const RightEither(this.value);

  @override
  T when<T>(T Function(L value) left, T Function(R value) right) => right(value);
}
