import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<Unit, NoParams> {
  final AuthRepository _repo;
  LogoutUseCase(this._repo);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repo.logout();
}
