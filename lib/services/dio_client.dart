import 'package:dio/dio.dart';

import 'endpoints.dart';
import 'exceptions.dart';

class DioClient {
  DioClient([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Endpoints.baseUrl,
              connectTimeout: Endpoints.connectionTimeout,
              receiveTimeout: Endpoints.receiveTimeout,
              headers: {'Accept': 'application/vnd.github+json'},
            ),
          );

  final Dio _dio;

  /// Returns the decoded body, or throws an [ApiException].
  Future<dynamic> get(
    String uri, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        uri,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
