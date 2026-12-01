import 'dart:io';

import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'failure.dart';

class ErrorHandler {
  ErrorHandler._();

  static ApiException fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request cancelled.');
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        final code = e.response?.statusCode;
        if (data is Map<String, dynamic>) {
          return ApiException(
            (data['message'] ?? 'Something went wrong').toString(),
            statusCode: code,
            errors: data['errors'] is Map<String, dynamic>
                ? data['errors'] as Map<String, dynamic>
                : null,
          );
        }
        return ApiException('Server error ($code)', statusCode: code);
      default:
        if (e.error is SocketException) {
          return const ApiException('No internet connection.');
        }
        return const ApiException('Unexpected error occurred.');
    }
  }

  static Failure toFailure(Object e) {
    if (e is ApiException) {
      if (e.statusCode == 401) return UnauthorizedFailure(e.message);
      return ServerFailure(e.message, statusCode: e.statusCode);
    }
    return ServerFailure(e.toString());
  }
}
