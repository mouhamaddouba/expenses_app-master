import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';

import 'json_read.dart';

class ReceiptModel extends ReceiptEntity {
  ReceiptModel({
    required super.sId,
    required super.amount,
    required super.date,
    required super.status,
    required super.img,
    required super.userId,
    super.shopName,
    super.type,
    super.time,
  });

  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReceiptModel(
      sId: readString(json['_id'] ?? json['id']),
      amount: readInt(json['amount']),
      date: readString(json['date']),
      status: readString(json['status']),
      img: readString(json['img']),
      userId: readString(json['userId']),
      shopName: readString(json['shopName']).trim(),
      type: readString(json['type']),
      time: readString(json['time']),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': sId,
        'amount': amount,
        'date': date,
        'status': status,
        'img': img,
        'userId': userId,
        'shopName': shopName,
        'type': type,
        'time': time,
      };
}
