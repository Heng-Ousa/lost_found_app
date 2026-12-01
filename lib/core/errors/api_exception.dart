import 'app_exception.dart';

class ApiException extends AppException {
  final int? statusCode;
  final Map<String, dynamic>? errors;
  const ApiException(super.message, {this.statusCode, this.errors});
}
