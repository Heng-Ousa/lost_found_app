import 'package:l_f_app/core/network/api_client.dart';

class SavedItemService {
  final ApiClient _apiClient;

  SavedItemService(this._apiClient);

  Future<Map<String, dynamic>> saveItem(String itemId) {
    return _apiClient.post('/api/saved-items/$itemId');
  }

  Future<Map<String, dynamic>> unsaveItem(String itemId) {
    return _apiClient.delete('/api/saved-items/$itemId');
  }

  Future<Map<String, dynamic>> getSavedItems({
    int size = 20,
    String? cursor,
  }) {
    return _apiClient.get(
      '/api/saved-items/cursor',
      query: {
        'size': size,
        if (cursor != null) 'cursor': cursor,
      },
    );
  }
}