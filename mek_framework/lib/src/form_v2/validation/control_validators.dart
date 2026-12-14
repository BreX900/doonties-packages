import 'package:mek/src/form_v2/controls/field_bloc.dart';
import 'package:mek/src/form_v2/validation/validation_error.dart';

abstract mixin class ControlValidator<FC extends FormControl<T>, T> {
  factory(FieldError? Function(FC control, T value) validator) = _ControlValidator<FC, T>;

  factory from(FieldError? Function(T value) validator) => .new((_, value) => validator(value));

  FieldError? call(FC fieldControl, T value);
}

class _ControlValidator<FC extends FormControl<T>, T> with ControlValidator<FC, T> {
  final FieldError? Function(FC control, T value) _validator;

  new(this._validator);

  @override
  FieldError? call(FC fieldControl, T value) => _validator(fieldControl, value);
}

abstract mixin class AsyncControlValidator<FC extends FormControl<T>, T> {
  factory(Future<FieldError?> Function(FC control, T value) validator) =
      _AsyncControlValidator<FC, T>;

  factory from(Future<FieldError?> Function(T value) validator) =>
      .new((_, value) => validator(value));

  Future<FieldError?> call(FC fieldControl, T value);
}

class _AsyncControlValidator<FC extends FormControl<T>, T> with AsyncControlValidator<FC, T> {
  final Future<FieldError?> Function(FC control, T value) _validator;

  new(this._validator);

  @override
  Future<FieldError?> call(FC fieldControl, T value) => _validator(fieldControl, value);
}
