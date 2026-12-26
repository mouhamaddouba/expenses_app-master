import 'package:shared_preferences/shared_preferences.dart';

spSetValue(String key, dynamic value) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString(key, value);
  print("*** save $key in shared preferences ");
}

Future<dynamic> spGetValue(String key) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  dynamic value = prefs.get(key);
  return value;
}
