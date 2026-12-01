import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';
import '../models/signup_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;
  AuthRepositoryImpl(this._remote, this._storage);

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final res = await _remote
          .login(LoginRequestModel(email: email, password: password));
      await _storage.saveTokens(access: res.accessToken, refresh: res.refreshToken);
      return Right(res.user);
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signup(
      String name, String email, String password) async {
    try {
      final res = await _remote.signup(
          SignupRequestModel(name: name, email: email, password: password));
      await _storage.saveTokens(access: res.accessToken, refresh: res.refreshToken);
      return Right(res.user);
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remote.logout();
    } catch (_) {/* ignore – always clear local session */}
    await _storage.clear();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      return Right(await _remote.getCurrentUser());
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<bool> hasToken() async => (await _storage.accessToken) != null;

  @override
  Future<void> clearLocalSession() => _storage.clear();
}
