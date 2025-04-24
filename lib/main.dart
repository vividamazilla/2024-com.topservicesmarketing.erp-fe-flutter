import 'package:flutter/material.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/home_view.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';
import 'package:tsm/common/LoginPrefs.dart';
import 'package:tsm/utils/auth_service.dart';
import 'package:tsm/widgets/refresh/refresh_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 确保 Flutter 绑定已初始化
  AppConfig.initApp();

  String value = await LoginPrefs.init();
  String initialRoute = 'ok' == value ? HomeView.routeName : SignLoginView.routeName; // 默认未登录路由

  Future.delayed(Duration(milliseconds: 200), () {
    runApp(
      MultiProvider(providers: ProviderCtrl.providers, child: MyApp(initialRoute: initialRoute)),
    );
  });
  runApp(MyApp(initialRoute: initialRoute)); // 传递路由名称
}


class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({Key? key, required this.initialRoute}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ScreenUtil.initialize(standardWidth: 375, standardHeight: 812);
    return RefresherWidget(
      child:  MaterialApp(
        initialRoute: initialRoute, // 使用传递的路由名称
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
        debugShowCheckedModeBanner: false, // 手动关闭调试标识
        theme: ThemeData(
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
      )
    );
  }
}
