import 'package:dio/dio.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/storage/token_store.dart';

/// Adds the access token to the requests that need a session.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._store);

  final TokenStore _store;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final tokens = _store.current;
    if (tokens != null && !ApiPaths.public.contains(options.path)) {
      options.headers['Authorization'] = 'Bearer ${tokens.access}';
      // Written at the last moment, also when the request is repeated with new
      // tokens. The server silently ignores an old refresh token, and the real
      // one would keep working for days.
      if (options.path == ApiPaths.signOut) {
        options
          ..data = {'refresh': tokens.refresh}
          ..contentType = Headers.jsonContentType;
      }
    }
    handler.next(options);
  }
}
