import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/ai/ai_api.dart' show ItemPhoto;

/// Proposed backend contract (does not exist yet):
///
/// POST /api/feedback
///  - JSON body:      { "message": "..." }
///  - or multipart:   part `feedback` (application/json, same body)
///                    and optional part `image` (JPEG, PNG or WebP, <= 5 MiB)
class FeedbackService {
  static const String path = '/api/feedback';

  final ApiClient _apiClient;

  FeedbackService(this._apiClient);

  Future<Map<String, dynamic>> sendFeedback(
    String message, {
    XFile? image,
  }) async {
    final payload = {'message': message};

    if (image == null) {
      return _apiClient.post(path, data: payload);
    }

    final photo = await ItemPhoto.fromFile(image);
    final formData = FormData();

    formData.files.add(
      MapEntry(
        'feedback',
        MultipartFile.fromString(
          jsonEncode(payload),
          contentType: DioMediaType('application', 'json'),
        ),
      ),
    );
    formData.files.add(MapEntry('image', photo.part()));

    return _apiClient.post(
      path,
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
  }
}
