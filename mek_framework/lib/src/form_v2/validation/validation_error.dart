import 'dart:collection';

sealed class FormError {
  FieldError get first;

  Iterable<FieldError> get iterable;
}

sealed class FieldError extends FormError {
  @override
  FieldError get first => this;

  @override
  Iterable<FieldError> get iterable sync* {
    yield this;
  }
}

abstract class CustomFieldError extends FieldError {}

class GroupFormError<T extends Object>._(super.map)
    extends UnmodifiableMapView<T?, FormError>
    implements FormError {
  static GroupFormError<R>? from<R extends Object>(FormError? error, Map<R, FormError> errors) {
    if (error == null && errors.isEmpty) return null;
    return GroupFormError._({
      null: ?switch (error) {
        FieldError() => error,
        GroupFormError<Object>() => error[null],
        null => null,
      },
      ...errors,
    });
  }

  @override
  FieldError get first => values.first.first;

  @override
  Iterable<FieldError> get iterable => values.expand((e) => e.iterable);
}
