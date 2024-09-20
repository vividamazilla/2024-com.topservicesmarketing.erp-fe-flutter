import 'dart:convert';
import 'package:tsm/common/public_keys.dart';
import 'package:tsm/tools.dart';
import 'package:dio/adapter.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../toast_util.dart';

class BaseRequest {
  late Dio dio;
  Response? response;

  static final BaseRequest _instance = BaseRequest._internal();
  bool isShowLoading = false;

  factory BaseRequest() => _instance;

  BaseRequest._internal() {
    // 初始化时不设置 Authorization 头
    dio = Dio(
      BaseOptions(
        baseUrl: PublicKeys.baseUrl,
        connectTimeout: 20000,
        receiveTimeout: 20000,
      ),
    );

    /// 强制认证
    (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate = (client) {
      client.badCertificateCallback = (cert, host, port) => true; // 返回true强制通过
      return null;
    };
    interceptor();
  }

  /// 更新 Authorization 头
  Future<void> updateAuthorizationHeader({String? token}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = token ?? prefs.getString('user_token');

    if (savedToken != null) {
      debugPrint('111111');
      // 使用 Token 进行认证
      dio.options.headers['Authorization'] = '$savedToken';
    } else {
      // 使用 Basic Auth
      debugPrint('3333333');
      String username = '26112adb-de6c-4949-99a2-aba0b3cda040';
      String password = '4edfe0dd-f86d-4e32-a2c7-5b1e6d47547f';
      String basicAuth = 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
      dio.options.headers['Authorization'] = basicAuth;
      debugPrint("headers = ${dio.options.headers['Authorization']}");
    }
  }

  /// interceptor
  void interceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
          await updateAuthorizationHeader(); // 在每个请求前更新 Authorization 头

          debugPrint("\n================== 请求数据 ==========================");
          debugPrint("url = ${options.uri.toString()}");
          debugPrint("headers = ${options.headers}");
          debugPrint("params = ${options.data}");
          debugPrint("method = ${options.method}");

          handler.next(options);
          if (isShowLoading) {
            ToastUtil.showCustomLoadingToast(seconds: 20, clickClose: false);
          }
        },
        onResponse: (Response response, ResponseInterceptorHandler handler) async {
          debugPrint("\n================== 响应数据 ==========================");
          debugPrint("code = ${response.statusCode}");
          debugPrint("data = ${response.data}");
          debugPrint("\n");
          handler.next(response);
          ToastUtil.closeLoading();
        },
        onError: (DioError e, ErrorInterceptorHandler handler) async {
          debugPrint("\n================== 错误响应数据 ======================");
          debugPrint("type = ${e.type}");
          debugPrint("message = ${e.message}");
          debugPrint("response = ${e.response}");
          debugPrint("\n");

          if (e.response?.statusCode == 401) {
            ToastUtil.showBottomToast("身份已过期，请重新登录");
            // AppUtils.getContext().read<NavViewModel>().logout();
          }

          handler.resolve(e.response!);
          ToastUtil.closeLoading();
        },
      ),
    );
  }

  /// get
  Future<Response?> toGet(
      url, {
        Map<String, dynamic>? parameters,
        Options? options,
        bool isShowLoading = false,
      }) async {
    this.isShowLoading = isShowLoading;

    try {
      response = await dio.get(
        url,
        queryParameters: parameters,
        options: options,
      );
    } catch (e) {
      debugPrint("=========jsonDecode 错误$e");
    }
    return response;
  }

  /// post
  Future<Response?> toPost(
      url, {
        data,
        Map<String, dynamic>? parameters,
        Options? options,
        bool isShowLoading = false,
      }) async {
    this.isShowLoading = isShowLoading;

    try {
      response = await dio.post(
        url,
        queryParameters: parameters,
        options: options,
        data: data,
      );
    } catch (e) {
      debugPrint("=======post错误========================>$e");
    }

    return response;
  }

  Future<Response?> toPut(
      url, {
        data,
        Map<String, dynamic>? parameters,
        Options? options,
        bool isShowLoading = false,
      }) async {
    this.isShowLoading = isShowLoading;

    try {
      response = await dio.put(
        url,
        queryParameters: parameters,
        options: options,
        data: data,
      );
    } catch (e) {
      debugPrint("=======put =======error================>$e");
    }

    return response;
  }

  static showToast(int? code) {
    switch (code) {
      case 413:
        ToastUtil.showBottomToast("资源太大");
        break;
      case 8001:
        ToastUtil.showBottomToast("用户权限无法读取");
        break;
      case 8002:
        ToastUtil.showBottomToast("部分资料未填写");
        break;
      case 8004:
        ToastUtil.showBottomToast("资料未正确输入");
        break;
      case 8006:
        ToastUtil.showBottomToast("未能成功处理图像");
        break;
      case 8011:
        ToastUtil.showBottomToast("用户已经存在");
        break;
      case 8012:
        ToastUtil.showBottomToast("用户已激活");
        break;
      case 8013:
        ToastUtil.showBottomToast("用户ID不正确");
        break;
      case 8014:
        ToastUtil.showBottomToast("账户未激活");
        break;
      case 8016:
        ToastUtil.showBottomToast("电邮地址格式不正确");
        break;
      case 8019:
        ToastUtil.showBottomToast("未能成功请求验证码");
        break;
      case 8020:
        ToastUtil.showBottomToast("验证码已过期或输入不正确");
        break;
      case 8021:
        ToastUtil.showBottomToast("工作单已不存在");
        break;
      case 8022:
        ToastUtil.showBottomToast("工作单已被确认");
        break;
      case 8023:
        ToastUtil.showBottomToast("工作单未确认");
        break;
      default:
        break;
    }
  }
}