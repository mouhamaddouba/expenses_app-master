import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:hive_ce/hive.dart';

abstract class AuthenticationLocalDataSource {
  Future<UserEntity?> getUserData();
  Future<bool> saveUserData(UserEntity user);
  Future<bool> deleteUserData();
}

class AuthenticationLocalDataSourceImpl extends AuthenticationLocalDataSource {
  Box<UserEntity> get _box => Hive.box<UserEntity>('users');

  @override
  Future<bool> deleteUserData() async {
    try {
      if (_box.isEmpty) return false;
      await _box.clear();
      return true;
    } catch (_) {
      throw DeleteUserException();
    }
  }

  @override
  Future<UserEntity?> getUserData() async {
    try {
      return _box.isEmpty ? null : _box.values.first;
    } catch (_) {
      throw GetUserInfoException();
    }
  }

  @override
  Future<bool> saveUserData(UserEntity user) async {
    try {
      await _box.clear();
      await _box.add(user);
      return true;
    } catch (_) {
      throw SaveUserException();
    }
  }
}
