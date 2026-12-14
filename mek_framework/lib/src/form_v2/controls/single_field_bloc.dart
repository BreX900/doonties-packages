part of 'field_bloc.dart';

class FieldControlState<T> extends FormControlStateBase<FieldControl<T>, FieldControlState<T>, T> {
  @override
  final bool isValidating;

  new({
    required super.disabled,
    required super.error,
    required super.touched,
    required super.initialValue,
    required super.updatedValue,
    required super.value,
    required super.validators,
    required super.asyncValidators,
    required this.isValidating,
  });

  @override
  FieldControlState<T> copyWith({
    FutureOr<bool> disabled = const _Unspecified(),
    FutureOr<bool> isValidating = const _Unspecified(),
    FutureOr<FormError?> error = const _Unspecified(),
    FutureOr<bool> touched = const _Unspecified(),
    FutureOr<List<ControlValidator<FieldControl<T>, T>>> validators = const _Unspecified(),
    FutureOr<List<AsyncControlValidator<FieldControl<T>, T>>> asyncValidators =
        const _Unspecified(),
    FutureOr<T> initialValue = const _Unspecified(),
    FutureOr<T> updatedValue = const _Unspecified(),
    FutureOr<T> value = const _Unspecified(),
  }) {
    return FieldControlState(
      disabled: _Unspecified.resolve(this.disabled, disabled),
      isValidating: _Unspecified.resolve(this.isValidating, isValidating),
      error: _Unspecified.resolve(this.error, error),
      touched: _Unspecified.resolve(this.touched, touched),
      validators: _Unspecified.resolve(this.validators, validators),
      asyncValidators: _Unspecified.resolve(this.asyncValidators, asyncValidators),
      initialValue: _Unspecified.resolve(this.initialValue, initialValue),
      updatedValue: _Unspecified.resolve(this.updatedValue, updatedValue),
      value: _Unspecified.resolve(this.value, value),
    );
  }
}

class FieldControl<T> extends FormControlBase<FieldControl<T>, FieldControlState<T>, T> {
  new({
    bool disabled = false,
    List<ControlValidator<FieldControl<T>, T>> validators = const [],
    List<AsyncControlValidator<FieldControl<T>, T>> asyncValidators = const [],
    required T initialValue,
    FutureOr<T> updatedValue = const _Unspecified(),
    FutureOr<T> changedValue = const _Unspecified(),
  }) : super(
         FieldControlState(
           validators: validators,
           asyncValidators: asyncValidators,
           disabled: disabled,
           isValidating: false,
           error: null,
           touched: false,
           initialValue: initialValue,
           updatedValue: _Unspecified.resolve(initialValue, updatedValue),
           value: _Unspecified.resolve(initialValue, changedValue),
         ),
       ) {
    validate();
  }

  @override
  void updateInitialValue(
    T value, {
    bool touched = false,
    bool updateValue = true,
    bool changeValue = true,
    bool updateParent = true,
  }) {
    state = state.copyWith(
      touched: touched,
      initialValue: value,
      updatedValue: updateValue ? value : const _Unspecified(),
      value: changeValue ? value : const _Unspecified(),
    );

    validate(updateParent: updateParent);
  }

  @override
  void updateValue(
    T value, {
    bool touched = false,
    bool changeValue = true,
    bool updateParent = true,
  }) {
    state = state.copyWith(
      touched: touched,
      updatedValue: value,
      value: changeValue ? value : const _Unspecified(),
    );

    validate(updateParent: updateParent);
  }

  @override
  void changeValue(T value, {bool updateParent = true}) {
    state = state.copyWith(touched: true, value: value);

    validate(updateParent: updateParent);
  }
}

// void _fn() {
//   final passwordControl = FieldControl(initialValue: '');
//   final passwordRepeatControl = FieldControl(initialValue: '');
//   final formControl = FormListControl();
//
//   formControl.setControls([passwordControl, passwordRepeatControl]);
//
//   passwordRepeatControl.setValidators([
//     .from((value) {
//       if (passwordControl.state.value == value) return null;
//       return 'Error';
//     }),
//   ]);
//
//   passwordControl.stream.map((e) => e.value).distinct().listen((_) {
//     passwordRepeatControl.validate();
//   });
//
//   // formControl.setValidators([
//   //   .from((control, values) {
//   //     if (values[0] == values[1]) return null;
//   //     if (control.state.children[1].state.validators != values[1])
//   //       control.state.children[1].setError('sadas');
//   //   }),
//   // ]);
// }
