class CursorResponse<T> {
  final List<T> content;
  final String? nextCursor;
  final bool hasNext;

  const CursorResponse({
    required this.content,
    required this.nextCursor,
    required this.hasNext,
  });

  factory CursorResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Map<String, dynamic>) fromJson,
      ) {
    final items = json['content'] as List;

    return CursorResponse<T>(
      content: items
          .map((item) => fromJson(
        item as Map<String, dynamic>,
      ))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
      hasNext: json['hasNext'] as bool,
    );
  }
}