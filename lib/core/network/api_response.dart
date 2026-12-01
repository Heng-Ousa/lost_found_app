/// Expected backend envelope:
/// { "success": true, "message": "OK", "data": {...}, "meta": {...} }
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? parse,
  ) {
    return ApiResponse(
      success: json['success'] ?? true,
      message: (json['message'] ?? '').toString(),
      data: json['data'] != null && parse != null ? parse(json['data']) : null,
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }
}
