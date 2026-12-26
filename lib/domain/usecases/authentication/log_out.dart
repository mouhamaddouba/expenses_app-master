import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';

class LogOut {
  final AuthenticationRepository _authenticationRepository;

  LogOut(this._authenticationRepository);

  Future<Either<AppFailure, bool>> deleteUser() {
    return _authenticationRepository.logOut();
  }
}
