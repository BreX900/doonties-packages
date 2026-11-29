import 'dart:async';
import 'dart:js_interop';

import 'package:synchronized/synchronized.dart';
import 'package:web/web.dart' as web;

Lock createHeavyLock(String name) => _WebLock(name);

class _WebLock implements Lock {
  _WebLock(this.name);

  final String name;
  bool _locked = false;

  @override
  bool get locked => _locked;

  @override
  bool get inLock => locked;

  @override
  bool get canLock => !locked;

  @override
  Future<T> synchronized<T>(FutureOr<T> Function() computation, {Duration? timeout}) async {
    final abort = web.AbortController();
    // ignore: unnecessary_lambdas
    final timer = timeout == null ? null : Timer(timeout, () => abort.abort());
    late T value;
    (Object, StackTrace)? failure;

    Future<JSAny?> run() async {
      timer?.cancel();
      _locked = true;
      try {
        value = await computation();
      } catch (error, stackTrace) {
        failure = (error, stackTrace);
      } finally {
        _locked = false;
      }
      return null;
    }

    try {
      await web.window.navigator.locks
          .request(name, web.LockOptions(signal: abort.signal), ((web.Lock _) => run().toJS).toJS)
          .toDart;
    } catch (_) {
      if (abort.signal.aborted) {
        throw TimeoutException('Timed out waiting for $name', timeout);
      }
      rethrow;
    } finally {
      timer?.cancel();
    }

    if (failure case (final error, final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return value;
  }
}
