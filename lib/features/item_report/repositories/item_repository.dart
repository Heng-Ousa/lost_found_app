import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/features/item_report/models/create_item_request.dart';
import 'package:l_f_app/features/item_report/services/item_service.dart';

class ItemRepository {
  final ItemService _service;

  ItemRepository(this._service);

  Future<String> createItem(
      CreateItemRequest request,
      List<XFile> images,
      ) async {
    final response = await _service.createItem(
      request,
      images,
    );

    final data = response['data'];

    if (data is! Map<String, dynamic> ||
        data['id'] is! String) {
      throw const ApiException(
        'Invalid item response',
      );
    }

    return data['id'] as String;
  }
}