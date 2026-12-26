import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/core/helper/shared_prefrences.dart';
import 'package:expenses_app/core/network/network_info.dart';
import 'package:expenses_app/core/settings.dart';
import 'package:expenses_app/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:expenses_app/data/data_sources/local_data_sources/employee_local_data_source.dart';
import 'package:expenses_app/data/data_sources/remotely_data_sources/authentication_remotely_data_source.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/domain/repositories/authentication_repository.dart';

class AuthenticationRepositoryImpl extends AuthenticationRepository {
  AuthenticationRepositoryImpl({
    required this.authenticationRemotelyDataSource,
    required this.authenticationLocalDataSource,
    required this.employeeLocalDataSource,
    required this.networkInfo,
  });

  final NetworkInfo networkInfo;
  final AuthenticationRemotelyDataSource authenticationRemotelyDataSource;
  final AuthenticationLocalDataSource authenticationLocalDataSource;
  final EmployeeLocalDataSource employeeLocalDataSource;

  @override
  Future<Either<AppFailure, UserEntity?>> getUserData() async {
    try {
      return Right(await authenticationLocalDataSource.getUserData());
    } on GetUserInfoException {
      return Left(GetUserInfoFailure());
    }
  }

  @override
  Future<Either<AppFailure, UserEntity>> loginByEmail(String email, String password) async {
    if (!await networkInfo.isConnected()) return Left(NoInternetFailure());
    try {
      return Right(await authenticationRemotelyDataSource.loginWithEmailAndPassword(email, password));
    } on ServerException {
      return Left(ServerFailure());
    } on EmailOrPasswordException {
      return Left(EmailPasswordFailure());
    }
  }

  @override
  Future<Either<AppFailure, bool>> saveUserData(UserEntity user) async {
    try {
      final saved = await authenticationLocalDataSource.saveUserData(user);
      await spSetValue(Settings.ACCESS_TOKEN, user.accessToken);
      await spSetValue(Settings.USER_ID, user.sId);
      await spSetValue(Settings.EMPLOYEE_NAME, '${user.nameKanji} ${user.familyNameKanji}'.trim());
      return Right(saved);
    } on SaveUserException {
      return Left(SaveUserFailure());
    }
  }

  @override
  Future<Either<AppFailure, bool>> logOut() async {
    try {
      final deleted = await authenticationLocalDataSource.deleteUserData();
      await employeeLocalDataSource.deleteEmployeeData();
      await employeeLocalDataSource.deleteReceiptsData();
      await spSetValue(Settings.ACCESS_TOKEN, '');
      await spSetValue(Settings.USER_ID, '');
      await spSetValue(Settings.CACHED_MONTH, '');
      return Right(deleted);
    } on DeleteUserException {
      return Left(DeleteUserFailure());
    }
  }
}
