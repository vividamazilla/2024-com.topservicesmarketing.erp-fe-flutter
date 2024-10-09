import 'dart:convert';

import 'package:tsm/tools.dart';

class SpUtil {
  static SpUtil? _singleton;
  static SharedPreferences? _prefs;
  static final Lock _lock = Lock();

  static Future<SpUtil> getInstance() async {
    if (_singleton == null) {
      await _lock.synchronized(() async {
        if (_singleton == null) {
          var singleton =
              SpUtil._(); //Keep the local instance until fully initialized.
          await singleton._init();
          _singleton = singleton;
        }
      });
    }
    return _singleton!;
  }

  SpUtil._();

  Future _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// save String
  static Future<bool>? setString(String key, String? value) {
    if (_prefs == null) return null;
    return _prefs!.setString(key, value ?? "");
  }

  /// save Int
  static Future<bool>? setInt(String key, int? value) {
    if (_prefs == null) return null;
    return _prefs!.setInt(key, value!);
  }

  ///save StringList
  static Future<bool>? setStringList(String key, List<String> value) {
    if (_prefs == null) return null;
    return _prefs?.setStringList(key, value);
  }

  ///  according key save Object type
  static Future<bool>? putObject(String key, Object? value) {
    if (_prefs == null) return null;
    return _prefs?.setString(key, json.encode(value));
  }

  /// according key get Map type
  static dynamic getObj(String key) {
    String? data = _prefs?.getString(key);

    return data != null ? json.decode(data) : null;
  }

  ///get String
  static String? getString(String key) {
    if (_prefs == null) return null;
    String? status = _prefs?.getString(key);
    if (status == null) return null;
    return status;
  }

  ///get Int
  static int? getInt(String key) {
    if (_prefs == null) return null;
    int? status = _prefs?.getInt(key);
    if (status == null) return null;
    return status;
  }

  ///get String
  static List<String>? getStringList(String key) {
    debugPrint("_prefs-------------------->${_prefs}");
    // SpUtil.getInstance();
    if (_prefs == null) return null;
    List<String>? status = _prefs?.getStringList(key);
    // if (status == null) return null;
    return status;
  }

  ///get bool
  static bool? getBool(String key) {
    if (_prefs == null) return null;
    return _prefs?.getBool(key);
  }

  ///  key -> bool
  static Future<bool>? setBool(String key, bool value) {
    if (_prefs == null) return null;
    return _prefs?.setBool(key, value);
  }

  ///get value
  static dynamic getValue(String key) {
    debugPrint("取值${_prefs?.getStringList(key)}");

    if (_prefs == null) return null;
    return _prefs?.get(key);
  }

  ///get all key
  static Set<String>? getKeys() {
    if (_prefs == null) return null;
    return _prefs?.getKeys();
  }

  /// delete key
  static Future<bool>? remove(String key) {
    if (_prefs == null) return null;
    return _prefs?.remove(key);
  }
}
