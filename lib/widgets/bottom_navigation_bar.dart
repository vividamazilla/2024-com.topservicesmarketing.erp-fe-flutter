import 'package:flutter/material.dart';
import 'package:tsm/app_route.dart'; // 确保 routes 已配置
import 'package:tsm/views/home_view.dart'; // 导入你的页面
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import 'package:tsm/views/statistics/statistics_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabTapped;

  const BottomNavigationBarWidget({
    Key? key,
    required this.currentIndex,
    required this.onTabTapped,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTabTapped, // 切换页面的逻辑
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.black54,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: '首页',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.category),
          label: '商品目录',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications),
          label: '统计',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: '口味检查',
        ),
      ],
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _currentIndex = 0;

  // 页面列表，直接传入页面实例，而不是 Navigator
  final List<Widget> _pages = [
    HomeView(), // 首页
    UploadGoodsView(), // 商品目录
    StatisticsView(), // 统计
    TasteCheckView(), // 口味检查
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index; // 更新当前索引
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ), // 使用 IndexedStack 保留页面状态
      bottomNavigationBar: BottomNavigationBarWidget(
        currentIndex: _currentIndex,
        onTabTapped: _onTabTapped,
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: const MyApp(),
    routes: AppRoute.routes, // 确保使用正确的路由配置
  ));
}
