import 'package:dio/dio.dart';

import '../errors/api_exception.dart';
import 'dio_client.dart';

/// Thin wrapper: returns decoded JSON map or throws ApiException.
class ApiClient {
  final Dio _dio;

  ApiClient(DioClient client) : _dio = client.dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) => _send(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(
    String path, {
    dynamic data,
    Options? options,
  }) {
    return _send(() => _dio.post(path, data: data, options: options));
  }

  Future<Map<String, dynamic>> put(
    String path, {
    dynamic data,
    Options? options,
  }) => _send(() => _dio.put(path, data: data, options: options));

  Future<Map<String, dynamic>> patch(String path, {dynamic data}) =>
      _send(() => _dio.patch(path, data: data));

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => _dio.delete(path));

  Future<Map<String, dynamic>> _send(Future<Response> Function() call) async {
    try {
      final res = await call();
      if (res.statusCode == 204 || res.data == null || res.data == "") {
        return {};
      }
      return (res.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      throw e.error is ApiException
          ? e.error as ApiException
          : const ApiException('Unexpected error occurred.');
    }
  }
}
