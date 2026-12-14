part of 'field_bloc.dart';

class ListControlState<T>
    extends FormControlStateBase<FormListControl<T>, ListControlState<T>, List<T>> {
  final bool _isValidating;
  final List<FormControl<T>> children;
  final bool isChildrenValidating;

  new({
    required super.disabled,
    required super.touched,
    required super.validators,
    required super.asyncValidators,
    required this._isValidating,
    required this.children,
    required FormError? error,
  }) : isChildrenValidating = children.any((e) => e.state.isValidating),
       super(
         error: GroupFormError.from(error, {
           for (var index = 0; index < children.length; index++)
             if (children[index].state.error case final error?) index: error,
         }),
         initialValue: children.map((e) => e.state.initialValue).toList(),
         updatedValue: children.map((e) => e.state.updatedValue).toList(),
         value: children.map((e) => e.state.value).toList(),
       );

  @override
  bool get isValidating => _isValidating || isChildrenValidating;

  @override
  ListControlState<T> copyWith({
    FutureOr<List<ControlValidator<FormListControl<T>, List<T>>>> validators = const _Unspecified(),
    FutureOr<List<AsyncControlValidator<FormListControl<T>, List<T>>>> asyncValidators =
        const _Unspecified(),
    FutureOr<bool> disabled = const _Unspecified(),
    FutureOr<bool> isValidating = const _Unspecified(),
    FutureOr<FormError?> error = const _Unspecified(),
    FutureOr<bool> touched = const _Unspecified(),
    FutureOr<List<FormControl<T>>> children = const _Unspecified(),
  }) {
    return ListControlState(
      validators: _Unspecified.resolve(this.validators, validators),
      asyncValidators: _Unspecified.resolve(this.asyncValidators, asyncValidators),
      disabled: _Unspecified.resolve(this.disabled, disabled),
      isValidating: _Unspecified.resolve(this.isValidating, isValidating),
      error: _Unspecified.resolve(this.error, error),
      touched: _Unspecified.resolve(this.touched, touched),
      children: _Unspecified.resolve(this.children, children),
    );
  }
}

class FormListControl<T> extends FormControlBase<FormListControl<T>, ListControlState<T>, List<T>> {
  new({
    bool disabled = false,
    List<ControlValidator<FormListControl<T>, List<T>>> validators = const [],
    List<AsyncControlValidator<FormListControl<T>, List<T>>> asyncValidators = const [],
    List<FormControl<T>> children = const [],
  }) : super(
         ListControlState(
           validators: validators,
           asyncValidators: asyncValidators,
           disabled: disabled,
           isValidating: false,
           error: null,
           touched: false,
           children: children,
         ),
       ) {
    setControls(children);
  }

  @override
  void markAs({bool? touched, bool? disabled, bool updateParent = true}) {
    for (final formBloc in state.children) {
      formBloc.markAs(updateParent: false, touched: touched, disabled: disabled);
    }
    super.markAs(touched: touched, disabled: disabled, updateParent: updateParent);
  }

  @override
  void updateInitialValue(
    List<T> value, {
    bool touched = false,
    bool updateValue = true,
    bool changeValue = true,
    bool updateParent = true,
  }) {
    if (state.children.length != value.length) throw StateError('Invalid');

    for (var index = 0; index < state.children.length; index++) {
      state.children[index].updateInitialValue(
        updateParent: false,
        touched: touched,
        updateValue: updateValue,
        changeValue: changeValue,
        value[index],
      );
    }

    state = state.copyWith(touched: touched);
    validate(updateParent: updateParent);
  }

  @override
  void updateValue(
    List<T> value, {
    bool touched = false,
    bool changeValue = true,
    bool updateParent = true,
  }) {
    if (state.children.length != value.length) throw StateError('Invalid');

    for (var index = 0; index < state.children.length; index++) {
      state.children[index].updateValue(
        updateParent: false,
        touched: touched,
        changeValue: changeValue,
        value[index],
      );
    }

    state = state.copyWith(touched: touched);
    validate(updateParent: updateParent);
  }

  @override
  void changeValue(List<T> value, {bool updateParent = true}) {
    if (state.children.length != value.length) throw StateError('Invalid');

    for (var index = 0; index < state.children.length; index++) {
      state.children[index].changeValue(updateParent: false, value[index]);
    }

    state = state.copyWith(touched: true);
    validate(updateParent: updateParent);
  }

  void setControls(List<FormControl<T>> controls) {
    for (final control in state.children) {
      control._parent = null;
    }
    for (final control in controls) {
      control._parent = this;
    }
    state = state.copyWith(children: controls);
    validate();
  }
}
