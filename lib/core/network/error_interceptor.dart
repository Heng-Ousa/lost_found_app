import 'package:dio/dio.dart';

import '../errors/error_handler.dart';

/// Converts DioException -> ApiException (stored in `error`).
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err.copyWith(error: ErrorHandler.fromDio(err)));
  }
}
