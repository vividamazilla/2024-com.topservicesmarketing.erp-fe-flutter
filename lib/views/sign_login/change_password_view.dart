import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class ChangePasswordView extends StatefulWidget {
  static const String routeName = "ChangePasswordView";

  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  String _errorMessage = '';

  Map<String, dynamic> _userData = {};

  @override
  void initState() {
    super.initState();
    fetchGetUser();
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;
      setState(() {
        _userData = {
          "activated": data['activated'] ?? false,
          "active": data['active'] ?? false,
          "altText": data['altText'] ?? '',
          "avatar": data['avatar'] ?? '',
          "client": data['client'] != null
              ? {
                  "active": data['client']['active'] ?? false,
                  "contact": data['client']['contact'] ?? '',
                  "contactEmail": data['client']['contactEmail'] ?? '',
                  "contactPerson": data['client']['contactPerson'] ?? '',
                  "id": data['client']['id'] ?? null,
                  "made": data['client']['made'] ?? null,
                  "name": data['client']['name'] ?? '',
                  "profile": data['client']['profile'] ?? '',
                  "purged": data['client']['purged'] ?? null,
                  "reference": data['client']['reference'] ?? '',
                  "revised": data['client']['revised'] ?? null
                }
              : null,
          "contact": data['contact'] ?? '',
          "email": data['email'] ?? '',
          "employedSince": data['employedSince'] ?? null,
          "id": data['id'] ?? null,
          "identifier": data['identifier'] ?? '',
          "identity": data['identity'] ?? '',
          "locale": data['locale'] ?? '',
          "made": data['made'] ?? null,
          "name": data['name'] ?? '',
          "password": data['password'] ?? '',
          "purged": data['purged'] ?? null,
          "reference": data['reference'] ?? '',
          "revised": data['revised'] ?? null
        };
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        _errorMessage = '穫取用户信息失敗，請稍後再試。';
      });
    }
  }

  Future<void> changePassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
        _errorMessage = '';
      });

      final newPassword = _newPasswordController.text;
      _userData['password'] = newPassword;
      // 构建请求体
      final requestBody = {
        ..._userData,
      };

      print(_userData);
      final response = await BaseRequest().toPut('/staff', data: requestBody);

      if (response != null && response.statusCode == 200) {
        // 密码更改成功
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('密碼更改成功！')),
        );
        Navigator.pop(context); // 返回上一页
      } else {
        ToastUtil.showBottomToast("系统错误");
        // 密码更改失败
        setState(() {
          _isSubmitting = false;
          _errorMessage = '密碼更改失敗，請稍後再試。';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '修改密碼',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            // 使用ListView以适应不同屏幕大小
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 5)
                  ],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _newPasswordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: '新密碼',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請輸入新密碼';
                        }
                        if (value.length < 6) {
                          return '密碼至少需要6個字符';
                        }
                        if (value.contains(' ')) {
                          return '密碼不能包含空格';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmNewPasswordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: '確認新密碼',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '請確認新密碼';
                        }
                        if (value != _newPasswordController.text) {
                          return '兩次輸入的密碼不一緻';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    _errorMessage,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSubmitting ? null : changePassword,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
                child: Text(_isSubmitting ? '提交中...' : '提交'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
