import 'package:tsm/tools.dart';
import 'package:tsm/views/home_view.dart';
import 'package:dio/dio.dart';
import 'dart:async';

import '../../common/LoginPrefs.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';
import '../../view_models/sign_login/oauth_token_model.dart';
import 'package:http/http.dart' as http;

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

    // 监听输入框内容的变化
    accountC.addListener(() {
      debugPrint("Account input changed: ${accountC.text}");
    });
    passwordC.addListener(() {
      debugPrint("Password input changed: ${passwordC.text}");
    });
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
        // appBar: AppBar(),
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
                    child: Image.asset(
                        Assets.imagesLogo, width: 121.w, height: 66.w),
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
                    child: Text(
                        S.current.Email, style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: accountC,
                      onChanged: (v) => setState(() {}),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                        /*icon: CountryCodePicker(
                          flagWidth: 16.w,
                          padding: EdgeInsets.zero,
                          onChanged: (CountryCode countryCode) {
                            if (countryCode.dialCode != null) {
                              dialCode = countryCode.dialCode!.replaceAll("+", "");
                            }
                          },
                          initialSelection: 'HK',
                          favorite: const ['HK', "CN"],
                        ),*/
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 14.w, top: 21.w, bottom: 9.w),
                    child: Text(
                        S.current.Password, style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: passwordC,
                      onChanged: (v) => setState(() {}),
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
                    width: MediaQuery
                        .of(context)
                        .size
                        .width,
                    child: TextButton(
                      style: TextButton.styleFrom(),
                      onPressed: checkValueNotNull() ? () => login() : null,
                      child: Text(S.current.Login, style: TextStyle(fontSize: 16
                          .sp)),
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
    //todo login
    if (checkValueNotNull()) {
      final prefs = await SharedPreferences.getInstance();

      // 清除上次登录的 savedToken
      debugPrint('2222222');
      await prefs.remove('user_token');
      String? removedToken = prefs.getString('user_token');
      debugPrint('Removed Token: $removedToken');
      debugPrint('44444');
          // 调用OauthTokenRequest的oauthToken方法进行登录
          OauthTokenModel? res = await OauthTokenRequest.oauthToken(
                accountC.text.trim(),
          passwordC.text.trim(),
          true,
          isShowLoading: true
        );

        if (res != null) {
         // 获取SharedPreferences实例
          final prefs = await SharedPreferences.getInstance();

          // 保存token
          await prefs.setString('user_token', res.accessToken ?? '');

         // 保存其他用户信息
          await prefs.setString('user_username', accountC.text.trim());
          await prefs.setString('user_password', passwordC.text.trim());

          String savedToken = prefs.getString('user_token') ?? 'No token found';
          debugPrint('Saved Token: $savedToken');

    // 登录成功后请求 /staff/roster 接口
    try {
    final response = await BaseRequest().toGet('/staff/roster');
    debugPrint('Roster Response: ${response?.data}');

    // 假设响应是一个Map
    Map<String, dynamic>? responseData = response?.data as Map<String, dynamic>?;
    if (responseData != null && responseData.containsKey('campaign') && responseData.containsKey('campaign_zone')) {
    // 保存campaign和campaign_zone
    await prefs.setString('campaign', responseData['campaign']);
    await prefs.setString('campaign_zone', responseData['campaign_zone']);
    await prefs.setString('merchant', responseData['merchant']);
    await prefs.setString('store', responseData['store']);
    await prefs.setString('store_zone', responseData['store_zone']);

    debugPrint(' ${responseData}');
    debugPrint('Saved campaign: ${responseData['campaign']}');
    debugPrint('Saved campaign_zone: ${responseData['campaign_zone']}');
    } else {
    debugPrint('Response does not contain campaign or campaign_zone');
    }
    } catch (e) {
    if (e is DioError) {
    debugPrint('Roster Request failed: ${e.message}');
    } else {
    debugPrint('Unexpected error: $e');
    }
    }

    // 登录成功后跳转到首页
          Navigator.of(context).pop(); // 关闭当前登录页面
          Navigator.pushNamed(context, HomeView.routeName); // 跳转至首页
        } else {
          // 登录失败，显示错误信息
          //ToastUtil.showBottomToast("登录失败，请检查用户名和密码");
       }
      } else {
        // 输入为空，显示提示信息
        //ToastUtil.showBottomToast("请输入用户名和密码");
      }
  }
/*Future<void> fetchData() async {
    final url = Uri.parse('https://tsm-dev.vividamazilla.com/995f08d1-b91c-4eb2-8d34-517c828ae9b1/oauth/token');
    final response = await http.post(url);

    // 打印请求信息
    debugPrint('请求URL: $url');
    debugPrint('请求方法: GET');
    debugPrint('请求头: ${response.request?.headers}');

    // 打印响应信息
    debugPrint('响应状态码: ${response.statusCode}');
    debugPrint('响应内容: ${response.body}');
  }*/
}