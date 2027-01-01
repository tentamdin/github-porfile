import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

/// A failed request, with a message that can be shown to the person.
class ApiException implements Exception {
  const ApiException(this.message, {this.isNotFound = false});

  final String message;
  final bool isNotFound;

  factory ApiException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'GitHub took too long to respond. Try again.',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.connectionError:
        return const ApiException(
          "Can't reach GitHub. Check your connection and try again.",
        );
      default:
        return const ApiException('Something went wrong. Try again.');
    }
  }

  static ApiException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    if (status == 404) {
      return const ApiException('Not found on GitHub.', isNotFound: true);
    }
    final remaining = response?.headers.value('x-ratelimit-remaining');
    if (status == 429 || (status == 403 && remaining == '0')) {
      final reset = int.tryParse(
        response?.headers.value('x-ratelimit-reset') ?? '',
      );
      if (reset == null) {
        return const ApiException(
          "GitHub's request limit is used up. Try again later.",
        );
      }
      final time = DateFormat.jm().format(
        DateTime.fromMillisecondsSinceEpoch(reset * 1000),
      );
      return ApiException(
        "GitHub's hourly request limit is used up. Try again after $time.",
      );
    }
    return ApiException('GitHub returned an error ($status). Try again later.');
  }

  @override
  String toString() => message;
}
