import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../utils/http/base_request.dart';

class UploadPhotosRecordView extends StatefulWidget {
  static const String routeName = "UploadPhotosRecordView";

  const UploadPhotosRecordView({super.key});

  @override
  State<UploadPhotosRecordView> createState() => _UploadPhotosRecordViewState();
}

class _UploadPhotosRecordViewState extends State<UploadPhotosRecordView> {
  final ImagePicker _picker = ImagePicker();
  List<File?> images1 = List<File?>.filled(9, null); // 上班记录图片列表
  List<File?> images2 = List<File?>.filled(9, null); // 下班记录图片列表
  List<File?> images3 = List<File?>.filled(9, null); // 上班记录图片列表
  List<File?> images4 = List<File?>.filled(9, null); // 下班记录图片列表
  int currentIndex1 = 0; // 上班记录当前上传的位置
  int currentIndex2 = 0; // 下班记录当前上传的位置
  int currentIndex3 = 0; // 上班记录当前上传的位置
  int currentIndex4 = 0; // 下班记录当前上传的位置
  DateTime selectedDate = DateTime.now();

  void initState() {
    super.initState();
    fetchGetClockRecord(); // 获取商品数据
  }

  // 处理上班记录图片选择
  Future<void> pickImage1() async {
    if (currentIndex1 >= images1.length) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        images1[currentIndex1] = File(image.path);
        currentIndex1++;
      });
    }
  }
  Future<void> pickImage2() async {
    if (currentIndex2 >= images2.length) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        images2[currentIndex2] = File(image.path);
        currentIndex2++;
      });
    }
  }
  Future<void> pickImage3() async {
    if (currentIndex3 >= images3.length) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        images3[currentIndex3] = File(image.path);
        currentIndex3++;
      });
    }
  }
  Future<void> pickImage4() async {
    if (currentIndex4 >= images4.length) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        images4[currentIndex4] = File(image.path);
        currentIndex4++;
      });
    }
  }

  Future<void> fetchGetClockRecord() async {
    int from_timestamp = DateTime(selectedDate.year, selectedDate.month, selectedDate.day).millisecondsSinceEpoch;
    int to_timestamp = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59).millisecondsSinceEpoch;

    final response = await BaseRequest().toGet('/staff/attendance/from/$from_timestamp/to/$to_timestamp');

    if (response != null && response.statusCode == 200 && response.data is List) {
      final List<dynamic> data = response.data;

      setState(() {
        images1 = List<File?>.filled(9, null);
        images2 = List<File?>.filled(9, null);
        images3 = List<File?>.filled(9, null);
        images4 = List<File?>.filled(9, null);
        currentIndex1 = 0;
        currentIndex2 = 0;
        currentIndex3 = 0;
        currentIndex4 = 0;
      });

      for (var item in data) {
        if (item['reference'] != null && item['reference'].isNotEmpty) {
          var reference = item['reference'];
          try {
            final photoResponse = await BaseRequest().toGet('/staff/attendance/$reference/photo');
            if (photoResponse?.statusCode == 200 && photoResponse?.data is List<int>) {
              final photoData = photoResponse?.data as List<int>;
              final tempFile = await File('${DateTime.now().millisecondsSinceEpoch}.jpg').writeAsBytes(photoData);

              if (item['clockType'] == 'CLOCK_IN') {
                if (currentIndex1 < 9) {
                  setState(() {
                    images1[currentIndex1] = tempFile;
                    currentIndex1++;
                  });
                }
              } else if (item['clockType'] == 'LUNCH_BEFORE' && currentIndex2 < 9) {
                setState(() {
                  images2[currentIndex2] = tempFile;
                  currentIndex2++;
                });
              }else if (item['clockType'] == 'LUNCH_AFTER') {
                if (currentIndex1 < 9) {
                  setState(() {
                    images1[currentIndex1] = tempFile;
                    currentIndex1++;
                  });
                }
              } else if (item['clockType'] == 'CLOCK_OUT' && currentIndex2 < 9) {
                setState(() {
                  images2[currentIndex2] = tempFile;
                  currentIndex2++;
                });
              }
            } else {
              debugPrint('Failed to fetch photo with status: ${photoResponse?.statusCode}');
            }
          } catch (e) {
            debugPrint('Failed to fetch photo: $e');
          }
        }
      }
    } else {
      debugPrint('Failed to fetch clock records: ${response?.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          "打卡记录附加",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildUploadPicWidget1(),
            buildUploadPicWidget2(),
            buildUploadPicWidget3(),
            buildUploadPicWidget4(),
          ],
        ),
      ),
    );
  }

  // 上班记录图片上传部件
  Widget buildUploadPicWidget1() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("上班记录附加",style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Container(
            margin: const EdgeInsets.only(top: 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: currentIndex1 < 9 ? currentIndex1 + 1 : 9,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: index == currentIndex1 && currentIndex1 < 9 ? pickImage1 : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: images1[index] == null
                        ? const Icon(Icons.add, color: Colors.grey)
                        : Image.file(images1[index]!, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 下班记录图片上传部件
  Widget buildUploadPicWidget2() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("下班记录附加",style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Container(
            margin: const EdgeInsets.only(top: 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: currentIndex2 < 9 ? currentIndex2 + 1 : 9,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: index == currentIndex2 && currentIndex2 < 9 ? pickImage2 : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: images2[index] == null
                        ? const Icon(Icons.add, color: Colors.grey)
                        : Image.file(images2[index]!, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 下班记录图片上传部件
  Widget buildUploadPicWidget3() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("下班记录附加",style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Container(
            margin: const EdgeInsets.only(top: 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: currentIndex2 < 9 ? currentIndex2 + 1 : 9,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: index == currentIndex2 && currentIndex2 < 9 ? pickImage2 : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: images2[index] == null
                        ? const Icon(Icons.add, color: Colors.grey)
                        : Image.file(images2[index]!, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  // 下班记录图片上传部件
  Widget buildUploadPicWidget4() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("下班记录附加",style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Container(
            margin: const EdgeInsets.only(top: 14),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.0,
              ),
              itemCount: currentIndex2 < 9 ? currentIndex2 + 1 : 9,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: index == currentIndex2 && currentIndex2 < 9 ? pickImage2 : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: images2[index] == null
                        ? const Icon(Icons.add, color: Colors.grey)
                        : Image.file(images2[index]!, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
