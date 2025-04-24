import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tsm/views/sign_login/profile_view.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';
import '../../common/public_keys.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';
import '../clock_in/clock_record_view.dart';
import 'change_password_view.dart';
import 'package:http/http.dart' as http;

class MyPageView extends StatefulWidget {
  static const String routeName = "MyPageView";

  const MyPageView({super.key});

  @override
  _MyPageViewState createState() => _MyPageViewState();
}

class _MyPageViewState extends State<MyPageView> {
  String userName = '加載中...';
  String userIdentifier = '加載中...';
  Uint8List? avatar;

  List<FunctionalItem> functionalAreaList = [
    //FunctionalItem(image: Assets.iconsArrowBigUpLinesFilled, label: S.current.Clock_in_apply),
    FunctionalItem(
        image: Assets.iconsLocationFilled, label: S.current.Clock_record),
    //FunctionalItem(image: Assets.iconsCalculatorFilled, label: S.current.Sales_campaign),
  ];

  @override
  void initState() {
    super.initState();
    fetchGetUser(); // 初始化时获取数据
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;

      try {
        // 使用 http 包直接发送请求
        var baseUrl = PublicKeys.baseUrl; // 替换为实际的基地址
        final photoResponse = await http.get(
          Uri.parse('$baseUrl/misc/extern/asset/${data['photo']}'),
          headers: {
            'Accept': 'application/octet-stream',
          },
        );

        if (photoResponse.statusCode == 200) {
          setState(() {
            avatar = photoResponse.bodyBytes; // 使用二进制数据作为头像
          });
        }
      } catch (e) {
        debugPrint('Failed to fetch photo: $e');
      }
      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '未知編號';
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        userName = '穫取失敗';
        userIdentifier = '穫取失敗';
      });
    }
  }

  Future<void> fetchExit() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // 清空所有缓存
    /*final headers = {
      'Content-Type': 'application/json; charset=utf-8',
    };*/ /*
    final response = await BaseRequest().toPost('/oauth/revoke');*/
    Navigator.pushReplacementNamed(context, SignLoginView.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.My_page,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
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
                      '$userName',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('員工編號: $userIdentifier'),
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
                children: functionalAreaList.asMap().entries.map((entry) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => functionalAreaOnTap(entry),
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: const Color(0xffFFFCEC),
                              borderRadius: BorderRadius.circular(80), // 设置圆角
                            ),
                            child: Image.asset(
                              entry.value.image,
                              width: 55.0,
                              height: 55.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Text(entry.value.label),
                        ],
                      ),
                    ),
                  );
                }).toList(),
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
                title: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('個人資料'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () {
                  Navigator.pushNamed(context, ProfileView.routeName);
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
                title: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('修改密碼'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () {
                  Navigator.pushNamed(context, ChangePasswordView.routeName);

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
                title: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('退出登録'),
                    Icon(Icons.arrow_forward_ios, size: 16), // 右箭头图标
                  ],
                ),
                onTap: () => fetchExit(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  functionalAreaOnTap(MapEntry<int, FunctionalItem> i) {
    if (i.key == 0) {
      // 跳转到打卡记录页面
      Navigator.pushNamed(context, ClockRecordView.routeName);
    }
    /*if (i.key == 0) {
      // 跳转到打卡记录页面
      Navigator.pushNamed(context, ClockRecordView.routeName);
    } else if (i.key == 1) {
      // 跳转到补卡申请页面
      Navigator.pushNamed(context, ClockRecordView.routeName);
    } else if (i.key == 2) {
      // 跳转到参与行销页面
      Navigator.pushNamed(context, ClockRecordView.routeName);
    }*/
  }
}

class FunctionalItem {
  String image;
  String label;

  FunctionalItem({this.image = "", this.label = ""});
}
