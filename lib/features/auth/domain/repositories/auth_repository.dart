import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> loginWithGoogle(String idToken);
  Future<Either<Failure, UserEntity>> signup(
    String name,
    String email,
    String password, {
    String? phone,
  });
  Future<Either<Failure, Unit>> logout();
  Future<Either<Failure, Unit>> requestPasswordReset(String email);
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<UserEntity?> getCachedUser();
  Future<void> cacheUser(UserEntity user);
  Future<bool> hasToken();
  Future<void> clearLocalSession();
}
