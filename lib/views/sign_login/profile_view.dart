import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import 'package:http/http.dart' as http;
import '../../model/product.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class ProfileView extends StatefulWidget {
  static const String routeName = "ProfileView";

  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String address = "山姆超市 B区";
  String salesman = "KazKaz";
  String userName = '加载中...';
  String userIdentifier = '加载中...';
  String userEmail = '加载中...';
  String userContact = '加载中...';
  String userEmployedSince = '加载中...';
  String userLocale = '加载中...';
  String userAvatar = '加载中...';
  bool userActivated = false;
  bool userActive = false;
  int userMade = 0;
  int userRevised = 0;

  Duration selectedDuration = const Duration(); // 用于存储选择的时间
  String giftQuantity = '';
  String? Giveaway;

  File? selectedImage;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchGetUser();
    fetchStoredAddresses();
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;

      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '未知編號';
        userEmail = data['email'] ?? '无';
        userContact = data['contact'] ?? '无';
        userEmployedSince = data['employedSince'] != null
            ? formatDateTime(data['employedSince'])
            : '未知';
        userLocale = data['locale'] ?? '无';
        userAvatar = data['avatar'] ?? '无';
        userActivated = data['activated'] == 1;
        userActive = data['active'] == 1;
        userMade = data['made'] ?? 0;
        userRevised = data['revised'] ?? 0;
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        userName = '穫取失敗';
        userIdentifier = '穫取失敗';
        userEmail = '穫取失敗';
        userContact = '穫取失敗';
        userEmployedSince = '穫取失敗';
        userLocale = '穫取失敗';
        userAvatar = '穫取失敗';
        userActivated = false;
        userActive = false;
        userMade = 0;
        userRevised = 0;
      });
    }
  }

  Future<void> fetchStoredAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      String? campaignJson = prefs.getString('campaign_data');
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;
      address = campaign?['name'] ?? "默認地址1";
    });
  }

  String formatDateTime(int timestamp) {
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          '編輯個人資料',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.location_on,
                          color: Theme.of(context).primaryColor),
                      title:
                          Text('地址: $address', style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.person,
                          color: Theme.of(context).primaryColor),
                      title: Text('銷售員: $salesman',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.email,
                          color: Theme.of(context).primaryColor),
                      title: Text('郵箱: $userEmail',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.phone,
                          color: Theme.of(context).primaryColor),
                      title: Text('聯繫方式: $userContact',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.calendar_today,
                          color: Theme.of(context).primaryColor),
                      title: Text('入職日期: $userEmployedSince',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.language,
                          color: Theme.of(context).primaryColor),
                      title: Text('地區: $userLocale',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.check_circle,
                          color: Theme.of(context).primaryColor),
                      title: Text('已激活: ${userActivated ? '是' : '否'}',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.toggle_on,
                          color: Theme.of(context).primaryColor),
                      title: Text('活躍: ${userActive ? '是' : '否'}',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.date_range,
                          color: Theme.of(context).primaryColor),
                      title: Text('創建時間: ${formatDateTime(userMade)}',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.update,
                          color: Theme.of(context).primaryColor),
                      title: Text('最後修改時間: ${formatDateTime(userRevised)}',
                          style: TextStyle(fontSize: 16)),
                    ),
                    Divider(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
