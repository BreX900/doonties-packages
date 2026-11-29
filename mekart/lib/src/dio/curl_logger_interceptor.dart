import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';

class CurlLoggerInterceptor extends Interceptor {
  const CurlLoggerInterceptor();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logCurl(err.requestOptions);

    handler.next(err); //continue
  }

  void _logCurl(RequestOptions requestOptions) {
    try {
      log(generateCurl(requestOptions));
    } catch (error, stackTrace) {
      Zone.current.handleUncaughtError(error, stackTrace);
    }
  }

  static String generateCurl(RequestOptions request) {
    return <String>[
      // Uri
      "curl '${request.uri}'",
      // Http method
      if (request.method == 'HEAD')
        '  --head'
      else if (request.method != 'GET')
        '  --request ${request.method}',
      // Headers
      ...request.headers.mapTo((k, v) => "  --header '$k: $v'"),
      // Data
      if (request.data case final data?)
        if (Transformer.isJsonMimeType(request.contentType))
          "  --data-raw '${jsonEncode(data)}'"
        else if (request.contentType == Headers.formUrlEncodedContentType)
          "  --data '${data is Map<String, dynamic> ? Transformer.urlEncodeMap(data, request.listFormat) : '$data'}'",
    ].join(' ');
  }
}
