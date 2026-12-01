import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignupParams {
  final String name, email, password;
  const SignupParams(this.name, this.email, this.password);
}

class SignupUseCase implements UseCase<UserEntity, SignupParams> {
  final AuthRepository _repo;
  SignupUseCase(this._repo);

  @override
  Future<Either<Failure, UserEntity>> call(SignupParams p) =>
      _repo.signup(p.name, p.email, p.password);
}
