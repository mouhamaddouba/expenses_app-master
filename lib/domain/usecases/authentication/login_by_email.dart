import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';

class LoginByEmail {
  final AuthenticationRepository authenticationRepository;

  LoginByEmail(this.authenticationRepository);

  Future<Either<AppFailure, UserEntity>> loginUser(
      {required String email, required String password}) async {
    return await authenticationRepository.loginByEmail(email, password);
  }
}
