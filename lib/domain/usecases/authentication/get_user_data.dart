import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';

class GetUserData {
  final AuthenticationRepository _authenticationRepository;

  GetUserData(this._authenticationRepository);

  Future<Either<AppFailure, UserEntity?>> getCurrentUser() {
    return _authenticationRepository.getUserData();
  }
}
