import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository _repo;
  GetCurrentUserUseCase(this._repo);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) =>
      _repo.getCurrentUser();
}
