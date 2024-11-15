import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/home_view.dart';
import 'package:dio/dio.dart';
import 'dart:async';
import '../../common/LoginPrefs.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';
import '../../view_models/sign_login/oauth_token_model.dart';

class SignLoginView extends StatefulWidget {
  static const String routeName = "SignLoginView";

  const SignLoginView({super.key});

  @override
  State<SignLoginView> createState() => _SignLoginViewState();
}

class _SignLoginViewState extends State<SignLoginView> {
  TextEditingController accountC = TextEditingController();
  TextEditingController passwordC = TextEditingController();
  String dialCode = "852";

  @override
  void initState() {
    super.initState();
    // 设置初始值（可选）
    accountC.text = "93418749";
    passwordC.text = "123456";
  }

  @override
  void dispose() {
    // 清理控制器
    accountC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.only(left: 39.w, right: 39.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 53.w),
                    alignment: Alignment.center,
                    child: Image.asset(Assets.imagesLogo,
                        width: 121.w, height: 66.w),
                  ),
                  Container(
                    alignment: Alignment.center,
                    margin: EdgeInsets.only(top: 25.w),
                    child: Text(
                      S.current.Login,
                      style: TextStyle(
                          fontSize: 24.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(
                        left: 14.w, top: 21.w + 33.w, bottom: 9.w),
                    child: Text(S.current.Email,
                        style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: accountC,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 14.w, top: 21.w, bottom: 9.w),
                    child: Text(S.current.Password,
                        style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: passwordC,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerRight,
                    margin: EdgeInsets.only(right: 7.w, top: 7.w),
                    child: Text(S.current.Forgot_your_password,
                        style: const TextStyle(color: Color(0xffA4A4A4))),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 34.w),
                    width: MediaQuery.of(context).size.width,
                    child: TextButton(
                      style: TextButton.styleFrom(),
                      onPressed: checkValueNotNull() ? () => login() : null,
                      child: Text(S.current.Login,
                          style: TextStyle(fontSize: 16.sp)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool checkValueNotNull() =>
      accountC.text.isNotEmpty && passwordC.text.isNotEmpty;

  login() async {
    if (checkValueNotNull()) {
      final prefs = await SharedPreferences.getInstance();

      // 清除上次登录的 savedToken
      await prefs.remove('user_token');
      debugPrint('Removed Token: ${prefs.getString('user_token')}');

      // 调用OauthTokenRequest的oauthToken方法进行登录
      OauthTokenModel? res = await OauthTokenRequest.oauthToken(
        accountC.text.trim(),
        passwordC.text.trim(),
        true,
        isShowLoading: true,
      );

      if (res != null) {
        await prefs.setString('user_token', res.accessToken ?? '');
        await prefs.setString('user_username', accountC.text.trim());
        await prefs.setString('user_password', passwordC.text.trim());

        String savedToken = prefs.getString('user_token') ?? 'No token found';
        debugPrint('Saved Token: $savedToken');

        try {
          final response = await BaseRequest().toGet('/staff/roster');
          debugPrint('Roster Response: ${response?.data}');

          Map<String, dynamic>? responseData =
              response?.data as Map<String, dynamic>?;
          if (responseData != null && responseData.containsKey('campaign')) {
            await saveCampaignData(responseData, prefs); // 封装存储逻辑
            debugPrint('Saved campaign data: ${responseData['campaign']}');
          } else {
            debugPrint('Response does not contain campaign');
          }

          Navigator.of(context).pop();
          Navigator.pushNamed(context, HomeView.routeName);
        } catch (e) {
          if (e is DioError) {
            debugPrint('Roster Request failed: ${e.message}');
            ToastUtil.showBottomToast("获取排班信息失败，请重试");
          } else {
            debugPrint('Unexpected error: $e');
            ToastUtil.showBottomToast("发生未知错误，请重试");
          }
        }
      } else {
        // 登录失败，显示错误信息
        debugPrint('Login failed, res is null');
        ToastUtil.showBottomToast("登録失敗，請檢查用户名和密碼");
      }
    } else {
      // 输入为空，显示提示信息
      debugPrint('Input fields are empty');
      ToastUtil.showBottomToast("請輸入用户名和密碼");
    }

    setState(() {});
  }

  Future<void> saveCampaignData(
      Map<String, dynamic> responseData, SharedPreferences prefs) async {
    String campaignJson = jsonEncode(responseData['campaign']);
    await prefs.setString('campaign_data', campaignJson);

    if (responseData['campaign'].containsKey('merchant')) {
      String merchantJson = jsonEncode(responseData['campaign']['merchant']);
      await prefs.setString('merchant_data', merchantJson);
    }

    String campaignZoneJson = jsonEncode(responseData['campaignZone']);
    await prefs.setString('campaignZone_data', campaignZoneJson);

    String staffRosterJson = jsonEncode(responseData['reference']);
    await prefs.setString('staffRoster_data', staffRosterJson);

    if (responseData['campaignZone'].containsKey('store')) {
      String storeJson = jsonEncode(responseData['campaignZone']['store']);
      await prefs.setString('store_data', storeJson);
    }

    if (responseData['campaignZone'].containsKey('storeZone')) {
      String storeZoneJson =
          jsonEncode(responseData['campaignZone']['storeZone']);
      await prefs.setString('storeZone_data', storeZoneJson);
    }
  }
}
