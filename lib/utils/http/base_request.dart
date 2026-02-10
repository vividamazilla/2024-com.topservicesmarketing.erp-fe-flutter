import 'dart:convert';
import 'package:dio/src/adapter.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/public_keys.dart';
import '../../tools.dart';
import '../toast_util.dart';

class BaseRequest {
  late Dio dio;
  Response? response;
  static final BaseRequest _instance = BaseRequest._internal();
  bool isShowLoading = false;

  factory BaseRequest() => _instance;

  BaseRequest._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: PublicKeys.baseUrl,
        connectTimeout: Duration(seconds: 20),
        receiveTimeout: Duration(seconds: 20),
      ),
    );

    // (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
    //     (client) {
    //   client.badCertificateCallback = (cert, host, port) => true;
    //   return null;
    // };

    interceptor();
  }

  Future<void> updateAuthorizationHeader({String? token}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = token ?? prefs.getString('user_token');

    if (savedToken != null) {
      dio.options.headers['Authorization'] = 'Bearer $savedToken';
    } else {
      String username = '26112adb-de6c-4949-99a2-aba0b3cda040';
      String password = '4edfe0dd-f86d-4e32-a2c7-5b1e6d47547f';
      String basicAuth =
          'Basic ${base64Encode(utf8.encode('$username:$password'))}';
      print("basicAuth $basicAuth");
      dio.options.headers['Authorization'] = basicAuth;
    }
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    await updateAuthorizationHeader();
  }

  void interceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
          await updateAuthorizationHeader();
          logRequest(options);
          handler.next(options);
          if (isShowLoading) {
            ToastUtil.showCustomLoadingToast(seconds: 20, clickClose: false);
          }
        },
        onResponse: (Response response, ResponseInterceptorHandler handler) async {
          logResponse(response);
          handler.next(response);
          ToastUtil.closeLoading();
        },
        onError: (DioError e, ErrorInterceptorHandler handler) async {
          logError(e);

          if (e.response?.statusCode == 401) {
            await updateAuthorizationHeader(token: null);
            final retryResponse = await dio.request(
              e.requestOptions.path,
              options: Options(
                method: e.requestOptions.method,
                headers: dio.options.headers,
              ),
              data: e.requestOptions.data,
            );
            return handler.resolve(retryResponse);
          }

          handler.next(e);
          ToastUtil.closeLoading();
        },
      ),
    );
  }

  void logRequest(RequestOptions options) {
    debugPrint("\n================== 请求数据 ==========================");
    debugPrint("params = ${_prettyJson(options)}");
    debugPrint("url = ${options.uri}");
    debugPrint("headers = ${options.headers}");
    debugPrint("params = ${options.data}");
    debugPrint("method = ${options.method}");
  }

  String _prettyJson(dynamic data) {
    if (data is Map<String, dynamic>) {
      return JsonEncoder.withIndent('  ').convert(data);
    } else {
      return data.toString();
    }
  }

  void logResponse(Response response) {
    debugPrint("\n================== 响应数据 ==========================");
    debugPrint("code = ${response.statusCode}");
    debugPrint("data = ${response.data}");
  }

  void logError(DioError e) {
    debugPrint("\n================== 错误响应数据 ======================");
    debugPrint("type = ${e.type}");
    debugPrint("message = ${e.message}");
    debugPrint("response = ${e.response}");
  }



  Future<Response?> toGet(
    url, {
    Map<String, dynamic>? parameters,
    Options? options,
    bool isShowLoading = false,
  }) async {
    this.isShowLoading = isShowLoading;
    await updateAuthorizationHeader(); // 更新请求头
    try {
      response = await dio.get(
        url,
        queryParameters: parameters,
        options: options,
      );
    } catch (e) {
      debugPrint("=========jsonDecode 错误$e");
      if (e is DioError && e.response != null) {
        response = e.response; // 设置响应对象
      }
    }
    return response;
  }

  Future<Response?> toPost(
      url, {
        data,
        Map<String, dynamic>? parameters,
        Options? options,
        bool isShowLoading = false,
      }) async {
    this.isShowLoading = isShowLoading;
    await updateAuthorizationHeader(); // 更新请求头
    try {
      response = await dio.post(
        url,
        queryParameters: parameters,
        options: options,
        data: data,
      );
    } catch (e) {
      debugPrint("=======post错误========================>$e");
      if (e is DioError && e.response != null) {
        response = e.response; // 设置响应对象
      }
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
    await updateAuthorizationHeader(); // 更新请求头
    try {
      response = await dio.put(
        url,
        queryParameters: parameters,
        options: options,
        data: data,
      );
    } catch (e) {
      debugPrint("=======put =======error================>$e");
      if (e is DioError && e.response != null) {
        response = e.response; // 设置响应对象
      }
    }
    return response;
  }
}
