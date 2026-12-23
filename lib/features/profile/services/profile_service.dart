import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/core/network/api_endpoints.dart';
import 'package:l_f_app/features/ai/ai_api.dart' show ItemPhoto;

class ProfileService {
  final ApiClient _apiClient;

  ProfileService(this._apiClient);

  /// PUT /api/users/me (multipart/form-data)
  ///  - `profile`: JSON part with the editable fields
  ///  - `avatar`:  optional image file
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
    ItemPhoto? avatar,
  }) {
    final formData = FormData();

    formData.files.add(
      MapEntry(
        'profile',
        MultipartFile.fromString(
          jsonEncode({'name': name, 'phone': phone}),
          contentType: DioMediaType('application', 'json'),
        ),
      ),
    );

    if (avatar != null) {
      formData.files.add(MapEntry('avatar', avatar.part()));
    }

    return _apiClient.put(
      ApiEndpoints.me,
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
  }
}
