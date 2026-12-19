import 'dart:async';

import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/push_installation_service.dart';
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

  final PushInstallationService? push;
  AuthController(this._repo, this._getCurrentUser, this._logout, {this.push});

  final Rxn<UserEntity> user = Rxn<UserEntity>();
  bool get isLoggedIn => user.value != null;

  Future<void> restoreSession() async {
    if (!await _repo.hasToken()) {
      setUser(null);
      return;
    }
    final cachedUser = await _repo.getCachedUser();
    final result = await _getCurrentUser(const NoParams());
    await result.fold<Future<void>>(
      (failure) async {
        if (failure is UnauthorizedFailure || failure.statusCode == 403) {
          setUser(null);
          await _repo.clearLocalSession();
        } else {
          setUser(cachedUser);
        }
      },
      (restoredUser) async {
        setUser(restoredUser);
        await _repo.cacheUser(restoredUser);
      },
    );
  }

  Future<void> saveProfile(UserEntity updated) async {
    setUser(updated);
    await _repo.cacheUser(updated);
  }

  void setUser(UserEntity? u) {
    user.value = u;
    unawaited(push?.onSession(u?.id));
  }

  Future<void> logout() async {
    await push?.beforeLogout();
    await _logout(const NoParams());
    setUser(null);
    Get.offAllNamed(AppRoutes.login);
  }
}
