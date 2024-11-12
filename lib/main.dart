import 'package:flutter/material.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';
import 'package:tsm/common/LoginPrefs.dart';
import 'package:tsm/widgets/bottom_navigation_bar.dart'; // 确保你的导航栏小部件正确导入

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 确保 Flutter 绑定已初始化
  AppConfig.initApp();

  String value = await LoginPrefs.init();

  if ('ok' == value) {
    runApp(const MyApp());
  } else {
    // 处理未登录状态的情况，比如跳转到登录页面
    runApp(const MyApp()); // 可以根据需要选择是否跳转
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    //ScreenUtil.initialize(standardWidth: 375, standardHeight: 812);

    return MaterialApp(
      builder: BotToastInit(),
      navigatorObservers: [
        BotToastNavigatorObserver(),
        AppRoute(),
      ],
      locale: const Locale("zh", "HK"),
      supportedLocales: const [
        Locale("zh", "HK"),
        Locale('en'),
      ],
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      navigatorKey: AppUtils.navigatorKey,
      routes: AppRoute.routes,
      initialRoute: SignLoginView.routeName,
      debugShowCheckedModeBanner: false, // 手动关闭调试标识
      theme: ThemeData(
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}
