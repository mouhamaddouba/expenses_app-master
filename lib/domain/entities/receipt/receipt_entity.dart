import 'package:hive_ce/hive.dart';

part 'receipt_entity.g.dart';

@HiveType(typeId: 1)
class ReceiptEntity extends HiveObject {
  @HiveField(0)
  String sId;
  @HiveField(1)
  int amount;
  @HiveField(2)
  String date;
  @HiveField(3)
  String status;
  @HiveField(4)
  String img;
  @HiveField(5)
  String userId;
  @HiveField(6)
  String shopName;
  @HiveField(7)
  String type;
  @HiveField(8)
  String time;

  ReceiptEntity({
    required this.sId,
    required this.amount,
    required this.status,
    required this.date,
    required this.img,
    required this.userId,
    this.shopName = '',
    this.type = '',
    this.time = '',
  });

  /// Parses [date] (and [time]) when the server sends something readable.
  DateTime? get dateTime {
    final d = DateTime.tryParse(date.trim().replaceAll('/', '-'));
    if (d == null) return null;
    final parts = time.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) return DateTime(d.year, d.month, d.day, h, m);
    }
    return d;
  }
}
