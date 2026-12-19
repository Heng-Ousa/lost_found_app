import 'package:l_f_app/core/models/cursor_response.dart';
import 'package:l_f_app/features/saved_item/models/saved_item_model.dart';
import 'package:l_f_app/features/saved_item/services/saved_item_service.dart';

class SavedItemRepository {
  final SavedItemService _service;

  SavedItemRepository(this._service);

  Future<SavedItemModel> saveItem(String itemId) async {
    final response = await _service.saveItem(itemId);

    return SavedItemModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  Future<void> unsaveItem(String itemId) async {
    await _service.unsaveItem(itemId);
  }

  Future<CursorResponse<SavedItemModel>> getSavedItems({
    int size = 20,
    String? cursor,
  }) async {
    final response = await _service.getSavedItems(
      size: size,
      cursor: cursor,
    );

    return CursorResponse<SavedItemModel>.fromJson(
      response['data'] as Map<String, dynamic>,
      SavedItemModel.fromJson,
    );
  }
}