import 'package:expenses_app/domain/entities/user/user_entity.dart';

import 'json_read.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.accessToken,
    required super.nameKanji,
    required super.familyNameKanji,
    required super.sId,
    required super.email,
    required super.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final user = readMap(json['user']);
    final name = readMap(user['nameDetails']);
    return UserModel(
      accessToken: readString(json['access_token']),
      sId: readString(user['_id']),
      email: readString(user['email']),
      isActive: user['isActive'] == true,
      nameKanji: readString(name['nameKanji']),
      familyNameKanji: readString(name['familyNameKanji']),
    );
  }

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'user': {
          '_id': sId,
          'email': email,
          'isActive': isActive,
          'nameDetails': {'nameKanji': nameKanji, 'familyNameKanji': familyNameKanji},
        },
      };
}
