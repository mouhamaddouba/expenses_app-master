import 'dart:typed_data';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/app_settings.dart';
import 'domain/entities/employee/employee_entity.dart';
import 'domain/entities/receipt/receipt_entity.dart';
import 'domain/entities/user/user_entity.dart';
import 'injection_container.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await openStorage();
  await di.init();
  await di.sl<AppSettings>().load();
  runApp(const ExpensesApp());
}

/// Opens the local boxes (same names and type ids as the first version).
///
/// [inMemory] keeps everything in memory (tests).
Future<void> openStorage({bool inMemory = false}) async {
  if (!inMemory) await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserEntityAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ReceiptEntityAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(EmployeeEntityAdapter());
  final bytes = inMemory ? Uint8List(0) : null;
  await Hive.openBox<UserEntity>('users', bytes: bytes);
  await Hive.openBox<ReceiptEntity>('receipts', bytes: bytes);
  await Hive.openBox<EmployeeEntity>('employees', bytes: bytes);
}
