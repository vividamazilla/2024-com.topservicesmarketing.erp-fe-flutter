import 'package:tsm/common/public_keys.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/utils/http/base_request.dart';
import 'package:tsm/utils/toast_util.dart';
import 'package:dio/dio.dart';

class OauthTokenRequest {
  static Future<OauthTokenModel?> oauthToken(
      String username,
      String password,
      bool jumpHomePage, {
        bool isShowLoading = false,
      }) async {
    try {
      var res = await BaseRequest().toPost(
        "/oauth/token",
        data: {
          "grant_type": "password",
          "username": username,
          "password": password,
        },
        options: Options(
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
        isShowLoading: isShowLoading,
      );

      print('statusCode: ${res?.statusCode}');

      if (res != null) {
        if (res.statusCode == 200) {
          OauthTokenModel otm = OauthTokenModel.fromJson(res.data);
          Map<String, String> currLoginUser = {
            "username": username,
            "password": password,
          };
          bool? spRes = await SpUtil.putObject(PublicKeys.currLoginUser, currLoginUser);
          debugPrint("spRes-------------------->$spRes");

          // AppUtils.getContext().read<NavViewModel>().userLogin(otm, jumpHomePage: jumpHomePage);
          // ToastUtil.showBottomToast("Login Success");
          return otm;
        } else if (res.statusCode == 400) {
          ToastUtil.showBottomToast(res.data["error"] == "invalid_grant"
              ? "用戶ID或密碼不正確"
              : res.data["error"]);
        } else {
          // 处理其他状态码
          ToastUtil.showBottomToast("登錄失敗，狀態碼: ${res.statusCode}");
        }
      } else {
        // 处理 res 为 null 的情况
        ToastUtil.showBottomToast("登錄失敗，未收到響應");
      }
    } catch (e) {
      debugPrint("Error in oauthToken: $e");
      ToastUtil.showBottomToast("登錄失敗，請稍後再試");
    }
    return null;
  }

  static Future<bool?> codeLoginStep1(String dialCode, String phone) async {
    try {
      var res = await BaseRequest().toPost(
        "/user/extern/verification/tnp/$dialCode/identifier/$phone",
        isShowLoading: true,
      );

      if (res?.statusCode == 200) {
        return true;
      }
    } catch (e) {
      debugPrint("Error in codeLoginStep1: $e");
      ToastUtil.showBottomToast("驗證碼發送失敗，請稍後再試");
    }
    return null;
  }

  static Future<OauthTokenModel?> userLoginByCode(
      String dialCode,
      String phone,
      String code,
      ) async {
    try {
      debugPrint("dialCode-------------------->$dialCode");
      debugPrint("phone-------------------->$phone");
      debugPrint("code-------------------->$code");

      Response? res = await BaseRequest().toPost(
        "/oauth/token",
        data: {
          "grant_type": "password",
          "username": "$dialCode$phone",
          "password": code,
        },
        options: Options(
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "Sms-Authorization": code,
          },
        ),
        isShowLoading: true,
      );

      if (res?.statusCode == 200) {
        OauthTokenModel otm = OauthTokenModel.fromJson(res?.data);
        // AppUtils.getContext().read<NavViewModel>().userLogin(otm, jumpHomePage: true);
        return otm;
      } else if (res?.statusCode == 400) {
        ToastUtil.showBottomToast(res?.data["error"] == "invalid_grant"
            ? "用戶ID或密碼不正確"
            : res?.data["error"]);
      }
    } catch (e) {
      debugPrint("Error in userLoginByCode: $e");
      ToastUtil.showBottomToast("登錄失敗，請稍後再試");
    }
    return null;
  }
}

class OauthTokenModel {
  String? accessToken;
  String? tokenType;
  String? refreshToken;
  num? expiresIn;
  String? scope;

  OauthTokenModel({
    this.accessToken,
    this.tokenType,
    this.refreshToken,
    this.expiresIn,
    this.scope,
  });

  OauthTokenModel.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    tokenType = json['token_type'];
    refreshToken = json['refresh_token'];
    expiresIn = json['expires_in'];
    scope = json['scope'];
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['access_token'] = accessToken;
    map['token_type'] = tokenType;
    map['refresh_token'] = refreshToken;
    map['expires_in'] = expiresIn;
    map['scope'] = scope;
    return map;
  }

  OauthTokenModel copyWith({
    String? accessToken,
    String? tokenType,
    String? refreshToken,
    num? expiresIn,
    String? scope,
  }) {
    return OauthTokenModel(
      accessToken: accessToken ?? this.accessToken,
      tokenType: tokenType ?? this.tokenType,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresIn: expiresIn ?? this.expiresIn,
      scope: scope ?? this.scope,
    );
  }
}