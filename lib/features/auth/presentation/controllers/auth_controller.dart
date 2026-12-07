import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

/// Global session holder (permanent).
class AuthController extends GetxController {
  final AuthRepository _repo;
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;

  AuthController(this._repo, this._getCurrentUser, this._logout);

  final Rxn<UserEntity> user = Rxn<UserEntity>();
  bool get isLoggedIn => user.value != null;

  Future<void> restoreSession() async {
    if (!await _repo.hasToken()) {
      user.value = null;
      return;
    }
    final cachedUser = await _repo.getCachedUser();
    final result = await _getCurrentUser(const NoParams());
    await result.fold<Future<void>>(
      (failure) async {
        if (failure is UnauthorizedFailure || failure.statusCode == 403) {
          user.value = null;
          await _repo.clearLocalSession();
        } else {
          user.value = cachedUser;
        }
      },
      (restoredUser) async {
        user.value = restoredUser;
        await _repo.cacheUser(restoredUser);
      },
    );
  }

  void setUser(UserEntity u) => user.value = u;

  Future<void> logout() async {
    await _logout(const NoParams());
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
