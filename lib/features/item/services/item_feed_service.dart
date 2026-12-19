import 'package:l_f_app/core/network/api_client.dart';

class ItemFeedService {
  final ApiClient _apiClient;

  ItemFeedService(this._apiClient);

  Future<Map<String, dynamic>> getItems({
    int size = 10,
    String? cursor,
    String? categoryId,
    String? type,
    String? keyword
  }){

    return _apiClient.get(
      '/api/items/cursor',
      query: {
        'size': size,
        if (cursor != null) 'cursor': cursor,
        if (categoryId != null) 'categoryId': categoryId,
        if (type != null) 'type': type,
        if (keyword != null) 'q': keyword
      }
    );

  }
}