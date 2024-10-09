import 'dart:io';
import 'package:tsm/tools.dart';

class AppConfig {
  static initApp() {
    Provider.debugCheckInvalidValueType = null; //Provider state manage async
    WidgetsFlutterBinding.ensureInitialized();
    ScreenUtil.initialize(standardWidth: 375, standardHeight: 812);
    initSp();
    initDeviceOrientation();
    initDevice();
    HttpOverrides.global = HttpOverrides2();
  }

  /// 初始化持久化数据
  static Future<void> initSp() async => await SpUtil.getInstance();

  static void initDeviceOrientation() => SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  static void initDevice() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
    );
  }
}
