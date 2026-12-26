import 'package:expenses_app/core/config/app_config.dart';

class ApiConstants {
  static String get authBaseUrl => AppConfig.authBaseUrl;
  static String get apiBaseUrl => AppConfig.apiBaseUrl;

  static const String login = '/auth/login';
  static const String receiptsList = '/api/get_employee_receipts_list';
  static const String deleteReceipt = '/api/delete_receipt';
  static const String addReceipt = '/api/add_receipt';
}
