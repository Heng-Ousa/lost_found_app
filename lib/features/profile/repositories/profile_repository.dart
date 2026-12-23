import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/features/ai/ai_api.dart' show ItemPhoto;
import 'package:l_f_app/features/profile/models/profile_model.dart';
import 'package:l_f_app/features/profile/services/profile_service.dart';

class ProfileRepository {
  final ProfileService _service;

  ProfileRepository(this._service);

  Future<ProfileModel> updateProfile({
    required String name,
    required String phone,
    ItemPhoto? avatar,
  }) async {
    final response = await _service.updateProfile(
      name: name,
      phone: phone,
      avatar: avatar,
    );

    final data = response['data'];
    if (data is! Map<String, dynamic> || data['id'] == null) {
      throw const ApiException('Invalid profile response');
    }

    return ProfileModel.fromJson(data);
  }
}
