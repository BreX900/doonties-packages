sealed class ValidationError() {
  Object? get value;
}

class GroupValidationError<T>(@override final T value, final Map<String, ValidationError> errors)
    extends ValidationError;

sealed class PredefinedValidationError() extends ValidationError;

abstract class CustomValidationError() extends ValidationError;

// typedef Validator<T extends Object> = ValidationError? Function(T? value);

abstract class const Validation<T extends Object>() {
  ValidationError? validate(T? value);

  //

  factory structured(Map<String, Validation<T>> validations) = _StructuredValidationV2<T>;

  static Validation<T> field<T extends Object, R extends Object>(
    R? Function(T value) selector, [
    List<Validation<R>> validations = const [],
  ]) => _SelectorValidation(selector, validations);

  //

  static Validation<T> required<T extends Object>() => _RequiredValidator<T>();

  static Validation<bool> trueRequired() => const _TrueRequiredValidator();

  static Validation<List<T>> list<T extends Object>(List<Validation<T>> validations) =>
      _ListValidator<T>(validations);
}

class RequiredValidationError<T extends Object>({@override required final T? value})
    extends ValidationError {}

class const _RequiredValidator<T extends Object>() extends Validation<T> {
  @override
  ValidationError? validate(T? value) {
    if (value != null) return null;
    return RequiredValidationError(value: value);
  }
}

class const _TrueRequiredValidator() extends Validation<bool> {
  @override
  ValidationError? validate(bool? value) {
    if (value == null) return null;
    return RequiredValidationError(value: value);
  }
}

class const _ListValidator<T extends Object>(final List<Validation<T>> validators)
    extends Validation<List<T>> {
  @override
  ValidationError? validate(List<T>? value) {
    if (value == null) return null;

    final errors = <String, ValidationError>{};
    for (var index = 0; index < value.length; index++) {
      for (final validation in validators) {
        final error = validation.validate(value[index]);
        if (error == null) continue;

        errors['$index'] = error;
      }
    }
    return errors.isNotEmpty ? GroupValidationError(value, errors) : null;
  }
}

class _StructuredValidationV2<T extends Object>(final Map<String, Validation<T>> fields)
    extends Validation<T> {
  @override
  ValidationError? validate(T? value) {
    final errors = <String, ValidationError>{};
    fields.forEach((name, validation) {
      final error = validation.validate(value);
      if (error == null) return;

      errors[name] = error;
    });
    return errors.isNotEmpty ? GroupValidationError(value, errors) : null;
  }
}

class _SelectorValidation<T extends Object, R extends Object>(
  final R? Function(T value) _selector,
  final List<Validation<R>> validations,
) extends Validation<T> {
  @override
  ValidationError? validate(T? value) {
    final result = value != null ? _selector(value) : null;
    for (final validation in validations) {
      if (validation.validate(result) case final error?) return error;
    }
    return null;
  }
}

// class Product(final int id, final String name, final List<double> values, final String? code) {
//   static void validate() {
//     final validation = Validation<Product>.structured({
//       'id': .field((e) => e.id),
//       'values': .field((e) => e.values, [
//         .list([.required()]),
//       ]),
//       'code': .field((e) => e.code, <Validation<String>>[.required()]),
//     });
//   }
// }
