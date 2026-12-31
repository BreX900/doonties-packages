abstract mixin class Identifiable<T extends Object> {
  T get id;
}

extension IdentifiableIterableExtensions<T extends Identifiable<K>, K extends Object>
    on Iterable<T> {
  Iterable<K> get ids => map((e) => e.id);

  T getById(K id) {
    for (final element in this) {
      if (element.id == id) return element;
    }
    throw IdentifiableNotFound<T, K>(id);
  }

  T? getByNullId(K? id) => id != null ? getById(id) : null;

  T? getOrNullBy(K? id) {
    if (id == null) return null;
    for (final element in this) {
      if (element.id == id) return element;
    }
    return null;
  }

  bool containsById(K? id) {
    if (id == null) return false;
    for (final element in this) {
      if (element.id == id) return true;
    }
    return false;
  }

  Iterable<T> whereByIds(Iterable<String> ids) => where((e) => ids.contains(e.id));
}

/// Thrown by [IdentifiableIterableExtensions.getById] when no element has the given id.
///
/// It is a [StateError] to stay compatible with code that already catches it.
class IdentifiableNotFound<T extends Identifiable<K>, K extends Object> extends StateError {
  final K id;

  IdentifiableNotFound(this.id) : super('Not found "$T" with id "$id" ');
}
