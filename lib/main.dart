import 'package:flutter/material.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';
import 'package:tsm/common/LoginPrefs.dart';
import 'package:tsm/views/statistics/statistics_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';
import 'package:tsm/widgets/bottom_navigation_bar.dart'; // 导入自定义的底部导航栏组件
import 'package:tsm/views/home_view.dart'; // 导入HomeView页面

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // 确保 Flutter 绑定已初始化
  AppConfig.initApp();

  String value = await LoginPrefs.init();

  if ('ok' == value) {
    runApp(const MyApp());
  } else {
    // 处理未登录状态的情况，比如跳转到登录页面
    runApp(const MyApp()); // 这里你可以选择跳转到登录页面
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ScreenUtil.initialize(standardWidth: 375, standardHeight: 812);

    return MaterialApp(
      title: '', // 去掉应用标题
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
      routes: AppRoute.routes, // 使用AppRoute来配置全局路由
      initialRoute: SignLoginView.routeName, // 设置初始页面为登录页面
      theme: ThemeData(
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}

// 创建一个包含底部导航栏的 MyHomePage
class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key}) : super(key: key);

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;

  // 页面列表，对应底部导航栏的各个页面
  final List<Widget> _pages = [
    HomeView(), // 首页视图
    UploadGoodsView(), // 商品目录视图
    StatisticsView(), // 消息通知视图
    TasteCheckView(), // 我的视图
  ];

  // 切换底部导航栏选项时的回调
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index; // 更新当前索引
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex], // 根据当前索引显示页面
      bottomNavigationBar: BottomNavigationBarWidget(
        currentIndex: _currentIndex,
        onTabTapped: _onTabTapped, // 传递回调函数
      ),
    );
  }
}
