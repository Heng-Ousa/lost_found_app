import 'package:l_f_app/core/network/api_client.dart';

class CategoryService {
  final ApiClient _apiClient;

  CategoryService(this._apiClient);

  Future<Map<String, dynamic>> getCategories() {
    return _apiClient.get('/api/categories');
  }
}
