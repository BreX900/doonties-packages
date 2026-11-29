import 'dart:async';

import 'package:dio/dio.dart';
import 'package:synchronized/synchronized.dart';

abstract class Authentication<T> {
  final Lock _sessionLock;
  final _forbiddenController = StreamController<void>.broadcast();

  Authentication(this._sessionLock);

  String? format(T session);

  Future<T?> read();

  Future<T?> refresh(T session);

  Future<void> expireAccess(T session);

  Future<void> expireRefresh();

  void close() => _forbiddenController.close();
}

class DioAuthenticated<T> extends DioMixin {
  static const String headerKey = 'authorization';

  final Authentication<T> authentication;

  Stream<void> get onForbidden => authentication._forbiddenController.stream;

  DioAuthenticated(BaseOptions options, this.authentication) {
    this.options = options;
    httpClientAdapter = HttpClientAdapter();
  }

  @override
  Future<Response<R>> fetch<R>(RequestOptions requestOptions) {
    if (requestOptions.headers.containsKey(headerKey)) {
      return super.fetch(requestOptions);
    } else {
      return _fetchAuthenticating(requestOptions);
    }
  }

  Future<Response<R>> _fetchAuthenticating<R>(RequestOptions requestOptions) async {
    final authorization = await _readOrFetch();
    if (authorization == null) return await super.fetch(requestOptions);

    try {
      return await super.fetch(
        requestOptions.copyWith(headers: {headerKey: authorization, ...requestOptions.headers}),
      );
    } on DioException catch (exception) {
      if (exception.response?.statusCode != 401) rethrow;

      final shouldRetry = await _shouldRetry(exception.requestOptions);
      switch (shouldRetry) {
        case null: // Authorization not present, rethrow error
          rethrow;
        case false: // Refresh/Access tokens no longer valid
          authentication._forbiddenController.add(null);
          rethrow;
        case true: // Refresh token valid but access token require refresh
          return _fetchAuthenticating(
            requestOptions.copyWith(extra: {'isRetry': true, ...requestOptions.extra}),
          );
      }
    }
  }

  Future<String?> _readOrFetch() async {
    return await authentication._sessionLock.synchronized(() async {
      final session = await authentication.read();
      if (session == null) return null;
      final accessToken = authentication.format(session);
      if (accessToken != null) return accessToken;

      try {
        final freshSession = await authentication.refresh(session);
        if (freshSession == null) {
          authentication._forbiddenController.add(null);
          return null;
        } else {
          return authentication.format(freshSession);
        }
      } catch (error, stackTrace) {
        Zone.current.handleUncaughtError(error, stackTrace);
        return null;
      }
    });
  }

  Future<bool?> _shouldRetry(RequestOptions requestOptions) {
    return authentication._sessionLock.synchronized(() async {
      final session = await authentication.read();
      if (session == null) return null;
      if (requestOptions.headers[headerKey]! != authentication.format(session)) {
        return true;
      }

      if (requestOptions._isRetry) {
        await authentication.expireRefresh();
        return false;
      } else {
        await authentication.expireAccess(session);
        return true;
      }
    });
  }
}

extension on RequestOptions {
  bool get _isRetry => extra['isRetry'] as bool? ?? false;
}
