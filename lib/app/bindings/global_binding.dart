import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_info.dart';
import '../../core/network/push_installation_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/localization/language_controller.dart';
import '../../core/theme/theme_controller.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/location/controllers/location_controller.dart';
import '../../features/location/services/location_service.dart';

/// Services & dependencies that live for the whole app lifetime.
class GlobalBinding extends Bindings {
  @override
  void dependencies() {
    // Storage
    Get.put(SecureStorageService(), permanent: true);
    if (!Get.isRegistered<LocalStorageService>()) {
      Get.put(LocalStorageService(), permanent: true);
    }
    if (!Get.isRegistered<ThemeController>()) {
      Get.put(
        ThemeController(Get.find<LocalStorageService>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<LanguageController>()) {
      Get.put(
        LanguageController(Get.find<LocalStorageService>()),
        permanent: true,
      );
    }

    // Network
    Get.put(NetworkInfo(), permanent: true);
    Get.put(DioClient(Get.find()), permanent: true);
    Get.put(
      PushInstallationService(Get.find<DioClient>().dio),
      permanent: true,
    );
    Get.put(ApiClient(Get.find()), permanent: true);

    // Auth (needed globally for session handling)
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => LoginUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SignupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => LogoutUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => LocationService(), fenix: true);
    Get.lazyPut(
      () => LocationController(Get.find(), Get.find<LocalStorageService>()),
      fenix: true,
    );
    Get.put(
      AuthController(
        Get.find(),
        Get.find(),
        Get.find(),
        push: Get.find<PushInstallationService>(),
      ),
      permanent: true,
    );
  }
}
