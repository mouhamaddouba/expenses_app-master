import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';

abstract class AuthenticationRepository {
  Future<Either<AppFailure, UserEntity>> loginByEmail(
      String email, String password);
  Future<Either<AppFailure, bool>> logOut();
  Future<Either<AppFailure, UserEntity?>> getUserData();
  Future<Either<AppFailure, bool>> saveUserData(UserEntity user);
}
