import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';
import 'package:mek/src/form_v2/validation/control_validators.dart';
import 'package:mek/src/form_v2/validation/validation_error.dart';
import 'package:meta/meta.dart';

part 'list_field_bloc.dart';
part 'single_field_bloc.dart';

enum FieldStatus { disabled, validating, error, valid }

sealed class FormControlState<T> {
  final bool disabled;
  final FormError? error;
  final bool touched;
  final T initialValue; // Initial value
  final T updatedValue; // Updated by programmer
  final T value; // Changed by user

  List<ControlValidator<FormControl<T>, T>> get validators;
  List<AsyncControlValidator<FormControl<T>, T>> get asyncValidators;

  const FormControlState({
    required this.disabled,
    required this.error,
    required this.touched,
    required this.initialValue,
    required this.updatedValue,
    required this.value,
  });

  bool get isValidating;

  bool get hasInitialValue => initialValue == value;

  bool get hasUpdatedValue => updatedValue == value;

  bool get hasChangedValue => updatedValue != value;

  FieldStatus get status {
    if (disabled) return .disabled;
    if (error != null) return .error;
    if (isValidating) return .validating;
    return .valid;
  }
}

sealed class FormControl<T> {
  // ignore: unused_field
  FormControl<Object?>? _parent;

  FormControlState<T> get state;

  void setError(FieldError? error);

  void markAs({bool? touched, bool? disabled, bool updateParent = true});

  void updateInitialValue(
    T value, {
    bool touched = false,
    bool updateValue = true,
    bool changeValue = true,
    bool updateParent = true,
  });

  void updateValue(
    T value, {
    bool touched = false,
    bool changeValue = true,
    bool updateParent = true,
  });

  void changeValue(T value, {bool updateParent = true});

  void validate({bool updateParent = true});

  void Function() addListener(
    void Function(FormControlState<T> state) listener, {
    bool fireImmediately,
  });

  @protected
  void rebuild();
}

abstract class FormControlStateBase<
  C extends FormControlBase<C, S, T>,
  S extends FormControlStateBase<C, S, T>,
  T
>
    extends FormControlState<T> {
  @override
  final List<ControlValidator<C, T>> validators;
  @override
  final List<AsyncControlValidator<C, T>> asyncValidators;

  new({
    required super.disabled,
    required super.error,
    required super.touched,
    required super.initialValue,
    required super.updatedValue,
    required super.value,
    required this.validators,
    required this.asyncValidators,
  });

  S copyWith({
    FutureOr<bool> disabled = const _Unspecified(),
    FutureOr<bool> isValidating = const _Unspecified(),
    FutureOr<FormError?> error = const _Unspecified(),
    FutureOr<bool> touched = const _Unspecified(),
    FutureOr<List<ControlValidator<C, T>>> validators = const _Unspecified(),
    FutureOr<List<AsyncControlValidator<C, T>>> asyncValidators = const _Unspecified(),
  });
}

abstract class FormControlBase<
  C extends FormControlBase<C, S, T>,
  S extends FormControlStateBase<C, S, T>,
  T
>
    extends _StateController<S>
    implements FormControl<T> {
  @override
  FormControl<Object?>? _parent;

  C get _this => this as C;

  new(super._state);

  @override
  void setError(FieldError? error) {
    state = state.copyWith(error: error);
    notifyListeners();
  }

  void setValidators(List<ControlValidator<C, T>> validators) {
    state = state.copyWith(validators: validators);
    validate();
  }

  @override
  void markAs({bool? touched, bool? disabled, bool updateParent = true}) {
    state = state.copyWith(
      touched: touched ?? const _Unspecified(),
      disabled: disabled ?? const _Unspecified(),
    );
    notifyListeners();

    if (updateParent) _parent?.markAs(touched: touched, disabled: disabled);
  }

  @override
  void updateInitialValue(
    T value, {
    bool touched = false,
    bool updateValue = true,
    bool changeValue = true,
    bool updateParent = true,
  });

  @override
  void updateValue(
    T value, {
    bool touched = false,
    bool changeValue = true,
    bool updateParent = true,
  });

  @override
  void changeValue(T value, {bool updateParent = true});

  @override
  void validate({bool updateParent = true}) {
    runSyncValidation();
    runAsyncValidation(updateParent: updateParent);
    notifyListeners();

    if (updateParent) _parent?.validate();
  }

  @protected
  @override
  void rebuild() {
    state = state.copyWith();
    notifyListeners();
  }

  @protected
  void runSyncValidation() {
    FieldError? error;
    for (final validator in state.validators) {
      error = validator(_this, state.value);
      if (error != null) break;
    }
    state = state.copyWith(error: error);
  }

  @protected
  void runAsyncValidation({required bool updateParent}) {
    if (state.asyncValidators.isEmpty) return;

    state = state.copyWith(isValidating: true);
    unawaited(_runAsyncValidators(updateParent: updateParent, state.asyncValidators, state.value));
  }

  Future<void> _runAsyncValidators(
    List<AsyncControlValidator<C, T>> validators,
    T value, {
    required bool updateParent,
  }) async {
    FieldError? error;
    for (final validator in validators) {
      error = await validator(_this, value);
      if (error != null) break;
    }
    if (state.asyncValidators != validators || state.value != value) return;

    state = state.copyWith(error: state.error ?? error, isValidating: false);
    notifyListeners();
    if (updateParent) _parent?.rebuild();
  }
}

abstract class _StateController<T> extends StateNotifier<T> {
  late var _nextState = super.state;

  new(super._state);

  @override
  T get state => _nextState;

  @override
  set state(T state) => _nextState = state;

  void notifyListeners() {
    if (super.state == _nextState) return;
    super.state = _nextState;
  }
}

class const _Unspecified<T>() implements Future<T> {
  static R resolve<R>(R previous, FutureOr<R> next) => next is Future<R> ? previous : next;

  @override
  Stream<T> asStream() => throw UnimplementedError();

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) =>
      throw UnimplementedError();

  @override
  Future<R> then<R>(FutureOr<R> Function(T value) onValue, {Function? onError}) =>
      throw UnimplementedError();

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) =>
      throw UnimplementedError();

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) => throw UnimplementedError();
}
