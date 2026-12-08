import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';
import 'api_endpoints.dart';

class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final SecureStorageService _storage;
  String? _rotatedHeader;
  String? _rotatedAccess;

  AuthInterceptor(this._dio, this._storage);

  static const _publicPaths = {
    ApiEndpoints.login,
    ApiEndpoints.googleMobile,
    ApiEndpoints.signup,
    ApiEndpoints.refreshToken,
    ApiEndpoints.forgotPassword,
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicPaths.contains(options.uri.path)) {
      final token = await _storage.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final originalHeader = options.headers['Authorization'];
    if (err.response?.statusCode != 401 ||
        originalHeader == null ||
        _publicPaths.contains(options.uri.path)) {
      return handler.next(err);
    }

    // A separate pipeline lets the queued interceptor await the retry safely.
    final transport = _dio.clone(interceptors: Interceptors());
    var access = await _storage.accessToken;
    if (access == null) return handler.next(err);
    if (originalHeader == 'Bearer $access') {
      final refresh = await _storage.refreshToken;
      if (refresh == null) return handler.next(err);
      try {
        final response = await transport.post<Map<String, dynamic>>(
          ApiEndpoints.refreshToken,
          data: {'refreshToken': refresh},
        );
        final data = response.data?['data'];
        if (data is! Map ||
            data['accessToken'] is! String ||
            data['refreshToken'] is! String) {
          throw const FormatException('Invalid token refresh response');
        }
        if (await _storage.refreshToken != refresh) return handler.next(err);
        access = data['accessToken'] as String;
        await _storage.saveTokens(
          access: access,
          refresh: data['refreshToken'] as String,
        );
        _rotatedHeader = originalHeader as String;
        _rotatedAccess = access;
      } on DioException catch (failure) {
        final status = failure.response?.statusCode;
        if ((status == 401 || status == 403) &&
            await _storage.refreshToken == refresh) {
          await _storage.clear();
        }
        return handler.next(failure);
      } on FormatException catch (failure) {
        return handler.next(
          DioException(requestOptions: options, error: failure),
        );
      }
    } else if (originalHeader != _rotatedHeader || access != _rotatedAccess) {
      // The account changed while the original request was in flight.
      return handler.next(err);
    }

    options.headers['Authorization'] = 'Bearer $access';
    try {
      final data = options.data;
      if (data is FormData) options.data = data.clone();
      handler.resolve(await transport.fetch<dynamic>(options));
    } on DioException catch (failure) {
      handler.next(failure);
    }
  }
}
