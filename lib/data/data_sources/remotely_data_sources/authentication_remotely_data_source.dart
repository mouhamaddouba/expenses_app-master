import 'dart:convert';

import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/data/api/api_client.dart';
import 'package:expenses_app/data/models/user_model.dart';

abstract class AuthenticationRemotelyDataSource {
  Future<UserModel> loginWithEmailAndPassword(String email, String password);
}

class AuthenticationRemotelyDataSourceImpl extends AuthenticationRemotelyDataSource {
  AuthenticationRemotelyDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<UserModel> loginWithEmailAndPassword(String email, String password) async {
    try {
      final response = await client.login(email, password);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(json.decode(response.body) as Map<String, dynamic>);
      }
      if (response.statusCode == 401) throw EmailOrPasswordException();
      throw ServerException();
    } on EmailOrPasswordException {
      rethrow;
    } catch (_) {
      throw ServerException();
    }
  }
}
