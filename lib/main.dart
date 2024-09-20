import 'package:tsm/tools.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';

import 'common/LoginPrefs.dart';

void main() async{
  AppConfig.initApp();
  String value= await LoginPrefs.init();// await 关键字必须用在异步方法中 await等待异步方法执行完毕 异步方法必须用变量接收
  if('ok'==value){
    runApp(MyApp());
  }
  Future.delayed(const Duration(milliseconds: 200), () {
    runApp(
      MultiProvider(providers: ProviderCtrl.providers, child: const MyApp()),
    );
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.initialize(standardWidth: 375, standardHeight: 812);

    return MaterialApp(
      title: 'Flutter',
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
      theme: ThemeData(
          visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}
