import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  BottomNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      onTap: onTap,
      currentIndex: currentIndex,
      backgroundColor: Colors.grey[200], // 设置底部导航栏背景颜色为灰色
      selectedItemColor: Colors.black, // 设置选中的项目字体颜色为黑色
      unselectedItemColor: Colors.black54, // 设置未选中的项目字体颜色为稍微淡一点的黑色
      showSelectedLabels: true, // 始终显示选中项文字
      showUnselectedLabels: true, // 始终显示未选中项文字
      type: BottomNavigationBarType.fixed, // 去除动画效果
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard), // 首页图标
          label: "首頁",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt), // 分类图标
          label: "商品目録",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications), // 消息通知图标
          label: "消息通知",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_circle), // 我的图标
          label: "我的",
        ),
      ],
    );
  }
}
