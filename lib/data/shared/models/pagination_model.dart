class PaginationModel {
  final int page;
  final int lastPage;
  final int total;

  const PaginationModel(
      {required this.page, required this.lastPage, required this.total});

  bool get hasMore => page < lastPage;

  factory PaginationModel.fromJson(Map<String, dynamic>? json) =>
      PaginationModel(
        page: json?['page'] ?? 1,
        lastPage: json?['last_page'] ?? 1,
        total: json?['total'] ?? 0,
      );
}
