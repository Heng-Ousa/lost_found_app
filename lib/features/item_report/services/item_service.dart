import 'dart:convert';

import '../../ai/ai_api.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/item_report/models/create_item_request.dart';

class ItemService {
  final ApiClient _apiClient;

  ItemService(this._apiClient);

  Future<Map<String, dynamic>> createItem(
    CreateItemRequest request,
    List<XFile> images, {
    String? id,
    bool replace = false,
  }) async {
    final data = request.toJson();
    if (id != null) {
      data.remove('clientRequestId');
      data.remove('type');
      for (final key in [
        'description',
        'brand',
        'color',
        if (request.type == 'FOUND') 'storageLocation',
      ]) {
        data[key] ??= '';
      }
      if (request.type == 'LOST') data['rewardAmount'] ??= 0;
      if (replace) data['replaceAllImages'] = true;
      if (images.isEmpty) return _apiClient.put('/api/items/$id', data: data);
    }
    if (images.isEmpty) {
      return _apiClient.post('/api/items', data: request.toJson());
    }
    final formData = FormData();

    // Map the item request to form data
    formData.files.add(
      MapEntry(
        'item',
        MultipartFile.fromString(
          jsonEncode(data),
          contentType: DioMediaType('application', 'json'),
        ),
      ),
    );

    // Map images to files
    for (final image in images) {
      final file = (await ItemPhoto.fromFile(image)).part();

      formData.files.add(MapEntry('files', file));
    }

    if (id != null) {
      return _apiClient.put(
        '/api/items/$id',
        data: formData,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
    }
    return _apiClient.post(
      '/api/items',
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
  }
}
