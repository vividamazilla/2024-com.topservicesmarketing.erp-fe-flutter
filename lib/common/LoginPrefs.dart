import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tools.dart';

class LoginPrefs {
  static const String USER_NAME = "USER_NAME"; // 用户名
  static const String TOKEN = "user_token"; // token
  static late SharedPreferences _prefs; // 延迟初始化

  static Future<String> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    _prefs = await SharedPreferences.getInstance();

    // 判断是否已经登录，返回 "ok" 表示已登录
    if (isLoggedIn()) {
      return 'ok';
    }
    return 'not_logged_in'; // 未登录返回其他标识
  }


  static void saveUserName(String userName) {
    _prefs.setString(USER_NAME, userName);
  }

  static String? getUserName() {
    return _prefs.getString(USER_NAME);
  }

  static void saveToken(String token) {
    _prefs.setString(TOKEN, token);
  }

  static String? getToken() {
    return _prefs.getString(TOKEN);
  }

  static void removeUserName() {
    _prefs.remove(USER_NAME);
  }

  static void removeToken() {
    _prefs.remove(TOKEN);
  }

  static void clearLogin() {
    _prefs.clear();
  }

  static bool isLoggedIn() {
    return _prefs.containsKey(TOKEN);
  }
}