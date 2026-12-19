import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/item_report/models/create_item_request.dart';

class ItemService {
  final ApiClient _apiClient;

  ItemService(this._apiClient);

  Future<Map<String, dynamic>> createItem(
    CreateItemRequest request,
    List<XFile> images,
  ) async {
    if (images.isEmpty) {
      return _apiClient.post(
        '/api/items',
        data: request.toJson(),
      );
    }
    final formData = FormData();

    // Map the item request to form data
    formData.files.add(
      MapEntry(
        'item',
        MultipartFile.fromString(
          jsonEncode(request.toJson()),
          contentType: DioMediaType('application', 'json'),
        ),
      ),
    );

    // Map images to files
    for (final image in images) {
      final file = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );

      formData.files.add(
        MapEntry('files', file)
      );
    }

    // Result
    return _apiClient.post(
      '/api/items',
      data: formData,
      options: Options(
        contentType: Headers.multipartFormDataContentType
      )
    );
  }
}
