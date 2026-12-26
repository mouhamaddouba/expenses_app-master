import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';

class SaveUserData {
  final AuthenticationRepository _authenticationRepository;

  SaveUserData(this._authenticationRepository);

  Future<Either<AppFailure, bool>> save(UserEntity user) {
    return _authenticationRepository.saveUserData(user);
  }
}
