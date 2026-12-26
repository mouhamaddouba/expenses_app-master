import 'package:shared_preferences/shared_preferences.dart';

Future<void> spSetValue(String key, String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(key, value);
}

Future<String?> spGetValue(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final value = prefs.get(key);
  return value?.toString();
}
