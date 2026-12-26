import 'package:hive_ce/hive.dart';

part 'user_entity.g.dart';

@HiveType(typeId: 0)
class UserEntity extends HiveObject {
  @HiveField(0)
  late String accessToken;
  @HiveField(1)
  late String nameKanji;
  @HiveField(2)
  late String familyNameKanji;
  @HiveField(3)
  late String sId;
  @HiveField(4)
  late String email;
  @HiveField(5)
  late bool isActive;

  UserEntity(
      {required this.accessToken,
      required this.nameKanji,
      required this.familyNameKanji,
      required this.sId,
      required this.email,
      required this.isActive});
}
