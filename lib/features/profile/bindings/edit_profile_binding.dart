import 'package:get/get.dart';
import 'package:l_f_app/features/profile/controllers/edit_profile_controller.dart';
import 'package:l_f_app/features/profile/models/profile_model.dart';
import 'package:l_f_app/features/profile/repositories/profile_repository.dart';
import 'package:l_f_app/features/profile/services/profile_service.dart';

class EditProfileBinding extends Bindings {
  final ProfileModel profile;

  EditProfileBinding(this.profile);

  @override
  void dependencies() {
    Get.lazyPut<ProfileService>(() => ProfileService(Get.find()));
    Get.lazyPut<ProfileRepository>(() => ProfileRepository(Get.find()));
    Get.lazyPut<EditProfileController>(
      () => EditProfileController(Get.find(), profile),
    );
  }
}
