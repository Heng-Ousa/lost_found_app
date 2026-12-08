import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';
import '../models/login_request_model.dart';
import '../models/signup_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;
  AuthRepositoryImpl(this._remote, this._storage);

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) =>
      _saveLogin(
        _remote.login(LoginRequestModel(email: email, password: password)),
      );

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle(String idToken) =>
      _saveLogin(_remote.loginWithGoogle(idToken));

  Future<Either<Failure, UserEntity>> _saveLogin(
    Future<AuthResponseModel> request,
  ) async {
    try {
      final res = await request;
      await _storage.saveTokens(
        access: res.accessToken,
        refresh: res.refreshToken,
      );
      await cacheUser(res.user);
      return Right(res.user);
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signup(
    String name,
    String email,
    String password, {
    String? phone,
  }) async {
    try {
      final res = await _remote.signup(
        SignupRequestModel(
          name: name,
          email: email,
          password: password,
          phone: phone,
        ),
      );
      await _storage.saveTokens(
        access: res.accessToken,
        refresh: res.refreshToken,
      );
      await cacheUser(res.user);
      return Right(res.user);
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async {
    try {
      await _remote.requestPasswordReset(email);
      return const Right(unit);
    } catch (e) {
      return Left(ErrorHandler.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      /* ignore – always clear local session */
    }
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
  Future<UserEntity?> getCachedUser() async {
    final cachedUser = await _storage.cachedUser;
    if (cachedUser == null) return null;

    final decodedUser = jsonDecode(cachedUser);
    if (decodedUser is! Map<String, dynamic>) {
      throw const FormatException('Invalid cached user data');
    }
    return UserModel.fromJson(decodedUser);
  }

  @override
  Future<void> cacheUser(UserEntity user) {
    return _storage.saveCachedUser(
      jsonEncode({
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'avatar': user.avatar,
      }),
    );
  }

  @override
  Future<bool> hasToken() async => (await _storage.accessToken) != null;

  @override
  Future<void> clearLocalSession() => _storage.clear();
}
