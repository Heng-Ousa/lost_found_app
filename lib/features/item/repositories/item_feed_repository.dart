import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/core/models/cursor_response.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/item/services/item_feed_service.dart';

class ItemFeedRepository {

  final ItemFeedService _service;

  ItemFeedRepository(this._service);

  Future<CursorResponse<ItemModel>> getItems({
    int size = 10,
    String? cursor,
    String? categoryId,
    String? type,
    String? keyword
  }) async {
    final response = await _service.getItems(
      size: size,
      cursor: cursor,
      categoryId: categoryId,
      type: type,
      keyword: keyword
    );

    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw const ApiException('Invalid item feed response');
    }

    return CursorResponse<ItemModel>.fromJson(
      data,
      ItemModel.fromJson,
    );
  }

}