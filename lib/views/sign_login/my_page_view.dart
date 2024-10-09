import 'dart:convert';
import 'package:flutter/material.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';

class MyPageView extends StatefulWidget {
  static const String routeName = "MyPageView";

  const MyPageView({super.key});

  @override
  _MyPageViewState createState() => _MyPageViewState();
}

class _MyPageViewState extends State<MyPageView> {
  String userName = '加载中...';
  String userIdentifier = '加载中...';

  @override
  void initState() {
    super.initState();
    fetchGetUser(); // 初始化时获取数据
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    // 假设返回的 response 包含 data 属性
    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final data =
          json.decode(response.data); // 使用 response.data 而不是 response.body
      setState(() {
        userName = data['name'] ?? '未知姓名'; // 防止 name 为 null
        userIdentifier = data['identifier'] ?? '未知编号'; // 防止 identifier 为 null
      });
    } else {
      // 处理错误情况，例如显示错误消息
      setState(() {
        userName = '获取失败';
        userIdentifier = '获取失败';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的页面'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 头像 + 姓名 + 编号的行布局
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  // backgroundImage: NetworkImage('你的头像URL'), // 替换为真实头像URL
                ),
                const SizedBox(width: 16),
                // 姓名和员工编号
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '姓名: $userName',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('员工编号: $userIdentifier'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 图标 + 文字 + 右侧箭头的行布局
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12), // 设置圆角
              ),
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: const [
                      Icon(Icons.assignment_turned_in, size: 40),
                      SizedBox(height: 8),
                      Text('补卡申请'),
                    ],
                  ),
                  Column(
                    children: const [
                      Icon(Icons.access_time, size: 40),
                      SizedBox(height: 8),
                      Text('打卡记录'),
                    ],
                  ),
                  Column(
                    children: const [
                      Icon(Icons.campaign, size: 40),
                      SizedBox(height: 8),
                      Text('参与行销'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 个人资料
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12), // 设置圆角
              ),
              child: ListTile(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('个人资料'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () {
                  // 处理个人资料点击事件
                },
              ),
            ),
            const SizedBox(height: 8),
            // 修改密码
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12), // 设置圆角
              ),
              child: ListTile(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('修改密码'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () {
                  // 处理修改密码点击事件
                },
              ),
            ),
            const SizedBox(height: 8),
            // 退出登录
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12), // 设置圆角
              ),
              child: ListTile(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('退出登录'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () {
                  // 处理退出登录点击事件
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
