import 'package:tsm/common/public_keys.dart';
import 'package:tsm/tools.dart';
//import 'package:tsm/view_models/nav_view_model.dart';

import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class OauthTokenRequest {
  static Future<OauthTokenModel?> oauthToken(
    String username,
    String password,
    bool jumpHomePage, {
    bool isShowLoading = false,
  }) async {
    var res = await BaseRequest().toPost(
      "/oauth/token",
      data: {
        "grant_type": "password",
        "username": "$username",
        "password": password,
      },
      options: Options(
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      ),
      isShowLoading: isShowLoading,
    );
    if (res?.statusCode == 200) {
      OauthTokenModel otm = OauthTokenModel.fromJson(res?.data);
      Map<String, String> currLoginUser = {
        "username": username,
        "password": password,
      };
      var spRes = SpUtil.putObject(PublicKeys.currLoginUser, currLoginUser);
      debugPrint("spRes-------------------->${spRes}");
      //AppUtils.getContext().read<NavViewModel>().userLogin(otm, jumpHomePage: jumpHomePage);
      // SpUtil.putObject(PublicKeys.currLoginUser, currLoginUser);
      // ToastUtil.showBottomToast("Login Success");
      return otm;
    } else if (res?.statusCode == 400) {
      ToastUtil.showBottomToast(res?.data["error"] == "invalid_grant"
          ? "用戶ID或密碼不正確"
          : res?.data["error"]);
      return null;
    }
    return null;
  }

  static Future<bool?> codeLoginStep1(String dialCode, String phone) async {
    var res = await BaseRequest().toPost(
      "/user/extern/verification/tnp/$dialCode/identifier/$phone",
      isShowLoading: true,
    );
    if (res?.statusCode == 200) {
      return true;
    }
    return null;
  }

  static Future<OauthTokenModel?> userLoginByCode(
      String dialCode, String phone, String code) async {
    debugPrint("dialCode-------------------->${dialCode}");
    debugPrint("phone-------------------->${phone}");
    debugPrint("code-------------------->${code}");
    Response? res = await BaseRequest().toPost(
      "/oauth/token",
      data: {
        "grant_type": "password",
        "username": "$dialCode$phone",
        "password": code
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
      //AppUtils.getContext().read<NavViewModel>().userLogin(otm, jumpHomePage: true);
      return otm;
    } else {
      ToastUtil.showBottomToast(res?.data["error"]);
    }
    return null;
  }
}

/// access_token : "a544ce59-93fd-430f-8d3e-4fcf17401b56"
/// token_type : "bearer"
/// refresh_token : "b65b4bd1-356c-4cf7-89e1-c3e8512333ad"
/// expires_in : 5175937
/// scope : "EC_MATCH_INTEGRATION"

class OauthTokenModel {
  OauthTokenModel({
    String? accessToken,
    String? tokenType,
    String? refreshToken,
    num? expiresIn,
    String? scope,
  }) {
    _accessToken = accessToken;
    _tokenType = tokenType;
    _refreshToken = refreshToken;
    _expiresIn = expiresIn;
    _scope = scope;
  }

  OauthTokenModel.fromJson(dynamic json) {
    _accessToken = json['access_token'];
    _tokenType = json['token_type'];
    _refreshToken = json['refresh_token'];
    _expiresIn = json['expires_in'];
    _scope = json['scope'];
  }

  String? _accessToken;
  String? _tokenType;
  String? _refreshToken;
  num? _expiresIn;
  String? _scope;

  OauthTokenModel copyWith({
    String? accessToken,
    String? tokenType,
    String? refreshToken,
    num? expiresIn,
    String? scope,
  }) =>
      OauthTokenModel(
        accessToken: accessToken ?? _accessToken,
        tokenType: tokenType ?? _tokenType,
        refreshToken: refreshToken ?? _refreshToken,
        expiresIn: expiresIn ?? _expiresIn,
        scope: scope ?? _scope,
      );

  String? get accessToken => _accessToken;

  String? get tokenType => _tokenType;

  String? get refreshToken => _refreshToken;

  num? get expiresIn => _expiresIn;

  String? get scope => _scope;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['access_token'] = _accessToken;
    map['token_type'] = _tokenType;
    map['refresh_token'] = _refreshToken;
    map['expires_in'] = _expiresIn;
    map['scope'] = _scope;
    return map;
  }
}
