import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../generated/l10n.dart';
import '../../utils/http/base_request.dart';
import 'clock_in_view.dart';

class PhotosClockInView extends StatefulWidget {
  static const String routeName = "PhotosClockInView";

  const PhotosClockInView({super.key});

  @override
  State<PhotosClockInView> createState() => _PhotosClockInViewState();
}

class _PhotosClockInViewState extends State<PhotosClockInView> {
  XFile? photoFile;
  String? clockType;
  String? staffRosterJson;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeParameters();
  }

  Future<void> _initializeParameters() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    if (args != null) {
      clockType = args['clockType'];
      staffRosterJson = args['staffRosterJson'];
      print(clockType);
    }
  }

  Future<void> submitForm() async {
    if (clockType == null) {
      print('缺少必要的参数');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    String? staffRosterJson = prefs.getString('staffRoster_data');
    if (staffRosterJson != null) {
      var staffRoster = jsonDecode(staffRosterJson);
      reference = staffRoster ?? '';
    }

    if (reference.isEmpty) {
      print('Reference 为空，无法提交');
      return;
    }

    if (photoFile == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('错误'),
            content: Text('请先拍摄或选择一张照片'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('确定'),
              ),
            ],
          );
        },
      );
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('正在提交...'),
              ],
            ),
          ),
        );
      },
    );
    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          photoFile!.path,
          filename: "upload.jpg",
        ),
      });

      var uploadResponse = await BaseRequest().toPost(
        '/misc/extern/asset/retain',
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
          },
        ),
      );

      if (uploadResponse != null && uploadResponse.statusCode == 200) {
        var jsonResponse = uploadResponse.data;

        if (jsonResponse != null && jsonResponse['reference'] != null) {
          String imageReference = jsonResponse['reference'];

          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          double latitude = position.latitude;
          double longitude = position.longitude;

          Map<String, dynamic> requestData = {
            "clockType": clockType,
            "geoLatitude": latitude,
            "geoLongitude": longitude,
            "photo": imageReference,
            "staffRoster": {"reference": reference}
          };

          var formResponse = await BaseRequest().toPost(
            '/staff/attendance',
            data: requestData,
          );

          if (formResponse != null && formResponse.statusCode == 200) {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text('通知'),
                  content: Text('上传成功！'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // 关闭对话框
                        Navigator.of(context).pop(); // 返回上一页
                        Navigator.of(context).pop(true); // 返回上一页并传递 true
                      },
                      child: Text('确定'),
                    ),
                  ],
                );
              },
            );
          } else {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text('通知'),
                  content: Text('上传失败！'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text('确定'),
                    ),
                  ],
                );
              },
            );
          }
        } else {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text('通知'),
                content: Text('图片上传失败！'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('确定'),
                  ),
                ],
              );
            },
          );
        }
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('通知'),
              content: Text('图片上传失败！'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('确定'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      print('请求失败: $e');
    }
  }

  void takePhoto() async {
    final pickedFile =
    await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        photoFile = pickedFile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.current.Take_photos_and_check_in,
          style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: EdgeInsets.all(20.0),
              child: Text(
                S.current.Take_photo_tips,
                style: TextStyle(fontSize: 12.0, color: Color(0xff939393)),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20.0),
              height: 500.0,
              width: 360.0,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: const Color(0xffF0F0F0),
                  borderRadius: BorderRadius.circular(8.0)),
              child: photoFile != null
                  ? Image.file(File(photoFile!.path), fit: BoxFit.fill)
                  : const SizedBox(),
            ),
            GestureDetector(
              onTap: () {
                if (photoFile == null) {
                  takePhoto();
                } else {
                  submitForm();
                }
              },
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 20.0),
                alignment: Alignment.center,
                child: Container(
                  height: 94.0,
                  width: 94.0,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xffD9D9D9)),
                  child: Text(
                    photoFile != null
                        ? S.current.Upload2
                        : S.current.Take_photo,
                    style:
                    TextStyle(fontSize: 20.0, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}