import 'dart:io';

import 'package:dio/dio.dart';

/// Runs a request and turns every error into an [ApiFailure].
///
/// Throw a [FormatException] in [request] when the answer cannot be read.
Future<T> callApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (exception, stackTrace) {
    Error.throwWithStackTrace(ApiFailure.fromDio(exception), stackTrace);
  } on FormatException catch (_, stackTrace) {
    Error.throwWithStackTrace(const UnexpectedFailure(), stackTrace);
  }
}

/// Why a request failed.
///
/// The server writes its messages in English only, so a screen chooses its own
/// text from the type of failure and the names of the fields.
sealed class ApiFailure implements Exception {
  const ApiFailure();

  factory ApiFailure.fromDio(DioException exception) =>
      switch (exception.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout => const TimeoutFailure(),
        DioExceptionType.connectionError ||
        DioExceptionType.badCertificate => const NetworkFailure(),
        DioExceptionType.cancel => const CancelledFailure(),
        DioExceptionType.badResponse => _fromResponse(exception.response),
        // Dio does not name every socket error, such as a cut in mid-answer.
        DioExceptionType.unknown =>
          exception.error is IOException
              ? const NetworkFailure()
              : const UnexpectedFailure(),
      };

  /// Names only, never values, so that logs hold no personal data.
  @override
  String toString() => '$runtimeType';
}

/// No answer: no connection, wrong address, or a connection cut on the way.
final class NetworkFailure extends ApiFailure {
  const NetworkFailure();
}

/// The server took too long.
final class TimeoutFailure extends ApiFailure {
  const TimeoutFailure();
}

/// The app itself stopped the request.
final class CancelledFailure extends ApiFailure {
  const CancelledFailure();
}

/// 400. One or more fields were refused.
final class InvalidRequestFailure extends ApiFailure {
  const InvalidRequestFailure(this.fields);

  /// The server's texts by field. A problem with the first photo is stored
  /// under `photos.0`.
  final Map<String, List<String>> fields;

  /// Whether [field], or a part of it, was refused.
  bool concerns(String field) =>
      fields.keys.any((key) => key == field || key.startsWith('$field.'));

  @override
  String toString() => '$runtimeType(${fields.keys.join(', ')})';
}

/// 401. The session is missing, invalid or expired.
final class UnauthorizedFailure extends ApiFailure {
  const UnauthorizedFailure({this.code});

  /// `token_not_valid` when the token itself was refused.
  final String? code;

  @override
  String toString() => '$runtimeType($code)';
}

/// 403. This role may not do this.
final class ForbiddenFailure extends ApiFailure {
  const ForbiddenFailure();
}

/// 404. It does not exist, or this citizen may not see it.
final class NotFoundFailure extends ApiFailure {
  const NotFoundFailure();
}

/// 409. Not possible in the current state.
final class ConflictFailure extends ApiFailure {
  const ConflictFailure();
}

/// 429. A limit was reached.
final class TooManyRequestsFailure extends ApiFailure {
  const TooManyRequestsFailure({this.retryAfter});

  /// How long to wait, when the server says it.
  final Duration? retryAfter;

  @override
  String toString() => '$runtimeType($retryAfter)';
}

/// 5xx. The server or its database has a problem.
final class ServerFailure extends ApiFailure {
  const ServerFailure(this.statusCode);

  final int statusCode;

  @override
  String toString() => '$runtimeType($statusCode)';
}

/// An answer that the app does not understand.
final class UnexpectedFailure extends ApiFailure {
  const UnexpectedFailure({this.statusCode});

  final int? statusCode;

  @override
  String toString() => '$runtimeType($statusCode)';
}

ApiFailure _fromResponse(Response<Object?>? response) {
  final body = response?.data;
  return switch (response?.statusCode) {
    400 => InvalidRequestFailure(_fieldErrors(body)),
    401 => UnauthorizedFailure(
      code: switch (body) {
        {'code': final String code} => code,
        _ => null,
      },
    ),
    403 => const ForbiddenFailure(),
    404 => const NotFoundFailure(),
    409 => const ConflictFailure(),
    429 => TooManyRequestsFailure(retryAfter: _retryAfter(response!.headers)),
    final int status when status >= 500 => ServerFailure(status),
    final status => UnexpectedFailure(statusCode: status),
  };
}

/// Turns `{"photos": {"0": ["text"]}}` into `{"photos.0": ["text"]}`.
Map<String, List<String>> _fieldErrors(Object? body) {
  final errors = <String, List<String>>{};

  void collect(String path, Object? value) {
    switch (value) {
      case Map<Object?, Object?>():
        for (final MapEntry(:key, value: child) in value.entries) {
          collect(path.isEmpty ? '$key' : '$path.$key', child);
        }
      case List<Object?>():
        for (final child in value) {
          collect(path, child);
        }
      case null:
        break;
      default:
        errors.putIfAbsent(path, () => []).add('$value');
    }
  }

  // An HTML page is not a map, and gives no field.
  if (body is Map<Object?, Object?>) collect('', body);
  return errors;
}

Duration? _retryAfter(Headers headers) {
  final seconds = int.tryParse(headers.value('retry-after') ?? '');
  return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
}
