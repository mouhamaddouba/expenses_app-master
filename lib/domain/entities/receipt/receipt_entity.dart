import 'package:hive/hive.dart';

part 'receipt_entity.g.dart';

@HiveType(typeId: 1)
class ReceiptEntity extends HiveObject {
  @HiveField(0)
  String sId;
  @HiveField(1)
  int amount;
  //  @HiveField(2)
  // String shopName;
  //  @HiveField(2)
  // String type;
  //  @HiveField(4)
  // String description;
  @HiveField(2)
  String date;
  @HiveField(3)
  String status;
  @HiveField(4)
  String img;
  @HiveField(5)
  String userId;
  //  @HiveField(9)
  // String editBy;

  ReceiptEntity({
    required this.sId,
    required this.amount,
    required this.status,
    required this.date,
    required this.img,
    required this.userId,
  });
}
