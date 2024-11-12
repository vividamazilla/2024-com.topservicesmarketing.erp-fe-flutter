import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart'; // 导入 dio 包
import '../../common/public_keys.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class UploadPhotosRecordView extends StatefulWidget {
  static const String routeName = "UploadPhotosRecordView";

  const UploadPhotosRecordView({super.key});

  @override
  State<UploadPhotosRecordView> createState() => _UploadPhotosRecordViewState();
}

class _UploadPhotosRecordViewState extends State<UploadPhotosRecordView> {
  final ImagePicker _picker = ImagePicker();
  DateTime selectedDate = DateTime.now();

  List<List<File?>> images = [
    List<File?>.filled(9, null), // CLOCK_IN images
    List<File?>.filled(9, null), // LUNCH_BEFORE images
    List<File?>.filled(9, null), // LUNCH_AFTER images
    List<File?>.filled(9, null) // CLOCK_OUT images
  ];

  List<int> currentIndices = [0, 0, 0, 0];
  List<List<Uint8List>> clockPhotos = [[], [], [], []];
  List<List<String>> photosReferences =
      List.generate(4, (_) => []); // 保存 reference 的二维数组
  List<String> ClockRecordReference = List.filled(4, ''); // 保存每个打卡记录的 reference

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchGetClockRecord();
    });
  }

  Future<void> pickImage(int clockIndex) async {
    if (currentIndices[clockIndex] >= images[clockIndex].length) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        images[clockIndex][currentIndices[clockIndex]] = File(image.path);
        currentIndices[clockIndex]++;
      });
      uploadImage(clockIndex, image);
    }
  }

  Future<void> uploadImage(int clockIndex, XFile image) async {
    // 构建图片上传的 FormData
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        image.path,
        filename: "upload.jpg",
      ),
      "clockType": [
        'CLOCK_IN',
        'LUNCH_BEFORE',
        'LUNCH_AFTER',
        'CLOCK_OUT'
      ][clockIndex],
    });

    // 上传图片请求
    try {
      var uploadResponse = await BaseRequest().toPost(
        '/misc/extern/asset/retain',
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data", // 确保这是 multipart 请求
          },
        ),
      );

      if (uploadResponse != null && uploadResponse.statusCode == 200) {
        final responseData = uploadResponse.data;
        final reference = responseData['reference'];

        if (reference != null) {
          setState(() {
            photosReferences[clockIndex].add(reference); // 直接添加字符串
            print("photosReferences::::$photosReferences");
          });
        }
      } else {
        ToastUtil.showBottomToast("系统错误");
      }
    } catch (e) {
      debugPrint('Failed to upload image: $e');
    }
  }

  Future<void> fetchGetClockRecord() async {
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
                Text('正在加载'),
              ],
            ),
          ),
        );
      },
    );
    // 获取选中日期的00:00和24:00的时间戳
    int from_timestamp =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day)
            .millisecondsSinceEpoch;
    int to_timestamp = DateTime(
            selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59)
        .millisecondsSinceEpoch;

    final response = await BaseRequest()
        .toGet('/staff/attendance/from/$from_timestamp/to/$to_timestamp');

    if (response != null &&
        response.statusCode == 200 &&
        response.data is List) {
      final List<dynamic> data = response.data;

      // 按 clockType 分组并获取第一张图片
      for (var item in data) {
        final clockType = item['clockType'];
        final reference1 = item['reference'];

        // 保存每个打卡类型的 reference
        final clockIndex = [
          'CLOCK_IN',
          'LUNCH_BEFORE',
          'LUNCH_AFTER',
          'CLOCK_OUT'
        ].indexOf(clockType);
        if (clockIndex != -1) {
          ClockRecordReference[clockIndex] = reference1;
        }
        // 获取图片
        final response2 =
            await BaseRequest().toGet('/staff/attendance/$reference1/photo');

        if (response2 != null && response2.data is List) {
          for (var data in response2.data) {
            if (data is Map<String, dynamic> &&
                data.containsKey('photo') &&
                data['photo'] is String &&
                data['photo'].isNotEmpty) {
              try {
                // 使用 http 包直接发送请求
                var baseUrl = PublicKeys.baseUrl;
                final response = await http.get(
                  Uri.parse('$baseUrl/misc/extern/asset/${data['photo']}'),
                  headers: {
                    'Accept': 'application/octet-stream',
                  },
                );
                photosReferences[clockIndex].add(data['photo']);
                if (response.statusCode == 200) {
                  // 将二进制数据追加到对应类型的列表中
                  switch (clockType) {
                    case 'CLOCK_IN':
                      clockPhotos[0].add(response.bodyBytes);
                      break;
                    case 'LUNCH_BEFORE':
                      clockPhotos[1].add(response.bodyBytes);
                      break;
                    case 'LUNCH_AFTER':
                      clockPhotos[2].add(response.bodyBytes);
                      break;
                    case 'CLOCK_OUT':
                      clockPhotos[3].add(response.bodyBytes);
                      break;
                  }
                  print(clockPhotos);
                  debugPrint(
                      'Successfully retrieved photo data with length: ${response.bodyBytes.length}');
                } else {
                  debugPrint(
                      'Failed to fetch photo with status: ${response.statusCode}');
                }
              } catch (e) {
                debugPrint('Failed to fetch photo: $e');
              }
            }
          }
        } else {
          debugPrint('Response data is not a list or is null.');
        }
      }

      setState(() {
        // 更新 currentIndices 以反映已有的照片数量
        for (int i = 0; i < 4; i++) {
          currentIndices[i] = clockPhotos[i].length;
        }
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        clockPhotos = [[], [], [], []];
      });
    }
    Navigator.of(context).pop();
  }

  Future<void> submitPhotos() async {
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
                Text('正在提交'),
              ],
            ),
          ),
        );
      },
    );
    // 检查 photosReferences 和 ClockRecordReference 是否为空
    if (photosReferences != null && ClockRecordReference != null) {
      for (int i = 0; i < 4; i++) {
        final List<String> references = photosReferences[i];
        final String clockReference = ClockRecordReference[i];

        if (references.isNotEmpty && clockReference.isNotEmpty) {
          // 构建请求体
          final requestBody =
              references.map((reference) => {"photo": reference}).toList();

          final response = await BaseRequest().toPut(
              '/staff/attendance/$clockReference/photo',
              data: requestBody);
          Navigator.of(context).pop();
          if (response != null && response.statusCode == 200) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('通知'),
                  content: Text('您已成功提交！'),
                  actions: <Widget>[
                    TextButton(
                      child: Text('確定'),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              },
            );
            debugPrint('Photos submitted successfully for clock type $i');
          } else {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('通知'),
                  content: Text('提交失敗！'),
                  actions: <Widget>[
                    TextButton(
                      child: Text('確定'),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              },
            );
            ToastUtil.showBottomToast("系统错误");
            debugPrint(
                'Failed to submit photos for clock type $i with status code: ${response?.statusCode}');
          }
        }
      }
    } else {
      debugPrint('photosReferences or ClockRecordReference is null');
    }
  }

  Widget buildUploadPicWidget(int clockIndex, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
          color: const Color(0xffF7F7F7),
          borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Container(
            margin: const EdgeInsets.only(top: 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: currentIndices[clockIndex] < 9
                  ? currentIndices[clockIndex] + 1
                  : 9,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: index == currentIndices[clockIndex] &&
                          currentIndices[clockIndex] < 9
                      ? () => pickImage(clockIndex)
                      : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: index < clockPhotos[clockIndex].length
                        ? Image.memory(clockPhotos[clockIndex][index],
                            fit: BoxFit.cover)
                        : (images[clockIndex][index] == null
                            ? const Icon(Icons.add, color: Colors.grey)
                            : Image.file(images[clockIndex][index]!,
                                fit: BoxFit.cover)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text("打卡記録附加",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildUploadPicWidget(0, "上班记录附加"),
            buildUploadPicWidget(1, "午休前记录附加"),
            buildUploadPicWidget(2, "午休後記録附加"),
            buildUploadPicWidget(3, "下班記録附加"),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: submitPhotos,
        tooltip: '提交',
        child: const Icon(Icons.done),
      ),
    );
  }
}
