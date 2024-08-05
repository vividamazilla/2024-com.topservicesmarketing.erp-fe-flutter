import 'package:tsm/tools.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';

void main() {
  AppConfig.initApp();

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
      theme: ThemeUtil.themeData(),
    );
  }
}
