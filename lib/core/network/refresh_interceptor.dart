import 'package:dio/dio.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/core/storage/tokens.dart';

/// Gets new tokens when the access token has expired, then repeats the request.
///
/// The server accepts a refresh token only once, so requests that fail together
/// wait for the same refresh.
class RefreshInterceptor extends Interceptor {
  RefreshInterceptor(
    this._store, {
    required this._client,
    required this._refreshClient,
  });

  static const _isRepeated = 'isRepeated';
  static const _session = 'session';

  final TokenStore _store;

  /// Repeats the requests.
  final Dio _client;

  /// Asks for the tokens. It has no interceptor, so it cannot wait for itself.
  final Dio _refreshClient;

  Future<void>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Kept when the request is repeated: it still belongs to the same person.
    options.extra.putIfAbsent(_session, () => _store.session);
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final refused = options.headers['Authorization'];
    bool isSamePerson() =>
        _store.current != null && options.extra[_session] == _store.session;

    if (err.response?.statusCode != 401 ||
        refused == null ||
        options.extra[_isRepeated] == true ||
        !isSamePerson()) {
      return handler.next(err);
    }

    try {
      // Another request may already have changed the tokens.
      if (refused == 'Bearer ${_store.current!.access}') {
        await (_refreshing ??= _refresh().whenComplete(
          () => _refreshing = null,
        ));
      }
      if (!isSamePerson()) return handler.next(err);

      options.extra[_isRepeated] = true;
      if (options.data case final FormData form) options.data = form.clone();
      handler.resolve(await _client.fetch<Object?>(options));
    } on DioException catch (error) {
      // Without a connection, the session stays and the request simply fails.
      handler.next(error);
    }
  }

  /// Throws a [DioException] when the server gives no clear answer.
  Future<void> _refresh() async {
    final session = _store.session;
    final Tokens tokens;
    try {
      final response = await _refreshClient.post<Object?>(
        ApiPaths.refreshSession,
        data: {'refresh': _store.current!.refresh},
      );
      try {
        tokens = Tokens.fromJson(response.data);
      } on FormatException catch (error) {
        // Such as the sign-in page of a public Wi-Fi network.
        throw DioException(
          requestOptions: response.requestOptions,
          error: error,
        );
      }
    } on DioException catch (error) {
      if (error.response?.statusCode != 401) rethrow;
      if (_store.session == session) await _store.expire();
      return;
    }
    // Saved before anything else: the server already refuses the old ones.
    if (_store.session == session) await _store.replace(tokens);
  }
}
