import 'package:flutter/foundation.dart';

// mixin NotifierMount on ChangeNotifier {
//   var _mounted = true;
//
//   @protected
//   bool get mounted => _mounted;
//
//   @override
//   void dispose() {
//     _mounted = false;
//     super.dispose();
//   }
// }

abstract mixin class Disposable {
  bool get mounted;

  @mustCallSuper
  void dispose() {}
}

mixin DisposableMixin on Disposable {
  var _mounted = true;

  @override
  @protected
  bool get mounted => _mounted;

  @protected
  void debugEnsureIsMounted() {
    assert(mounted, 'MutationRef is not mounted!');
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
}
