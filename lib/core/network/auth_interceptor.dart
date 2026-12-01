import 'package:dio/dio.dart';

import '../../app/config/app_config.dart';
import '../storage/secure_storage_service.dart';
import 'api_endpoints.dart';

/// Adds Bearer token and transparently refreshes it on 401.
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final SecureStorageService _storage;

  AuthInterceptor(this._dio, this._storage);

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final path = err.requestOptions.path;
    final isRefreshAttempt =
        path.contains(ApiEndpoints.login) ||
        path.contains(ApiEndpoints.signup) ||
        path.contains(ApiEndpoints.logout) ||
        path.contains(ApiEndpoints.refreshToken);
    if (err.response?.statusCode != 401 || isRefreshAttempt) {
      return handler.next(err);
    }

    final refresh = await _storage.refreshToken;
    if (refresh == null) {
      await _storage.clear();
      return handler.next(err);
    }

    try {
      // Use a clean Dio instance to avoid interceptor loops
      final res = await Dio(BaseOptions(baseUrl: AppConfig.baseUrl)).post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refresh},
      );
      if (res.data is! Map) {
        throw const FormatException('Invalid refresh response');
      }
      final body = (res.data as Map).cast<String, dynamic>();
      final data = body['data'];
      if (data is! Map) {
        throw const FormatException('Invalid refresh data');
      }
      final refreshData = data.cast<String, dynamic>();
      final access = refreshData['access_token'];
      final refreshToken = refreshData['refresh_token'];
      if (access is! String || refreshToken is! String) {
        throw const FormatException('Missing refresh tokens');
      }
      await _storage.saveTokens(
        access: access,
        refresh: refreshToken,
      );

      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $access';
      final retry = await _dio.fetch(opts);
      handler.resolve(retry);
    } catch (_) {
      await _storage.clear();
      handler.next(err);
    }
  }
}
