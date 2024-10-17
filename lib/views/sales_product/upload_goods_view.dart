import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import 'package:http/http.dart' as http;
import '../../model/product.dart';
import '../../utils/http/base_request.dart';

class UploadGoodsView extends StatefulWidget {
  static const String routeName = "UploadGoodsView";

  const UploadGoodsView({super.key});

  @override
  State<UploadGoodsView> createState() => _UploadGoodsViewState();
}

class _UploadGoodsViewState extends State<UploadGoodsView> {
  String address = "山姆超市 B區";
  String salesman = "KazKaz";
  String userName = '加载中...';
  String userIdentifier = '加载中...';
  List<Product> productList = [];

  Duration selectedDuration = const Duration(); // 用于存储选择的时间
  String giftQuantity = '';
  String? Giveaway;

  File? selectedImage;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchGetUser();
    fetchStoredAddresses();
    fetchProducts();
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;

      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '未知编号';
      });
    } else {
      setState(() {
        userName = '获取失败';
        userIdentifier = '获取失败';
      });
    }
  }

  Future<void> fetchStoredAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      String? campaignJson = prefs.getString('campaign_data');
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;
      address = campaign?['name'] ?? "默认地址1";
    });
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    // 获取存储的 JSON 字符串
    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone;

    try {
      if (campaignZoneJson != null) {
        campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
        //reference = campaignZone['reference'] ?? ''; // 提取 store 的 reference
        reference = '9d0a9c70-ffce-11ee-8873-acde48001122'; // 这里是硬编码的参考，按需修改
      } else {
        debugPrint('No campaignZone_data found in SharedPreferences.');
        return; // 如果没有找到数据，直接返回
      }
    } catch (e) {
      debugPrint('Failed to parse campaignZone_data: $e');
      return; // 如果解析失败，直接返回
    }

    try {
      // 第一次请求获取商品列表
      final response =
          await BaseRequest().toGet('/campaign/$reference/products');

      if (response != null && response.data is List) {
        // 清空之前的产品列表以避免重复数据
        productList.clear(); // 确保你已经在类中定义了 productList

        // 从 API 响应中解析产品列表
        productList = (response.data as List)
            .map((item) => Product.fromJson(item)) // 确保你实现了 fromJson 方法
            .toList();

        // 更新 UI 状态
        setState(() {}); // 更新 UI 以反映新的产品列表
      } else {
        debugPrint('Unexpected response structure: ${response?.data}');
      }
    } catch (e) {
      debugPrint('Failed to fetch products: $e');
    }
  }

  Future<void> submitForm() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone = campaignZoneJson != null
        ? jsonDecode(campaignZoneJson) as Map<String, dynamic>
        : null;
    reference = campaignZone?['reference'] ?? '';

    if (reference.isEmpty) {
      print('Reference 为空，无法提交');
      return;
    }

    if (selectedDuration.inSeconds == 0 ||
        giftQuantity.isEmpty ||
        Giveaway == null ||
        selectedImage == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('错误'),
            content: Text('请确保所有字段均已填写并选择图片'),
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

    try {
      // 构建图片上传的 FormData
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          selectedImage!.path,
          filename: "upload.jpg",
        ),
      });

      // 确保发送的请求是 multipart/form-data 类型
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
        var jsonResponse = uploadResponse.data;

        if (jsonResponse != null && jsonResponse['reference'] != null) {
          String imageReference = jsonResponse['reference'];

          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);
          double latitude = position.latitude;
          double longitude = position.longitude;

          int currentTimestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

          // 构建表单数据
          Map<String, dynamic> requestData = {
            "campaignGift": {
              "reference": reference,
            },
            "geoLatitude": latitude,
            "geoLongitude": longitude,
            "geoSystem": "GOOGLE",
            "giftProof": imageReference,
            "giftDatetime": currentTimestamp,
            "giftQuantity": giftQuantity,
          };

          // 发送表单请求
          var formResponse = await BaseRequest().toPost(
            '/campaign/zone/$reference/gifts',
            data: requestData,
          );

          if (formResponse != null && formResponse.statusCode == 200) {
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text('成功'),
                  content: Text('表单提交成功！'),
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
          } else {
            print('表单提交失败：${formResponse?.statusCode}');
          }
        } else {
          print('上传响应数据格式不正确或 reference 缺失');
        }
      } else {
        print('图片上传失败：${uploadResponse?.statusCode}');
      }
    } catch (e) {
      print('请求失败: $e');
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
          S.current.Upload_goods_for_sale,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(),
            buildProductDetail(),
            buildUploadPicWidget(),
            buildSubmitBtn(),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: 30.w, right: 34.w, bottom: 21.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.current.Address),
              Text(address),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.only(left: 30.w, right: 34.w, bottom: 21.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.current.Salesman),
              Text(userName),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildProductDetail() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding:
          EdgeInsets.only(left: 14.w, right: 16.w, top: 19.w, bottom: 21.w),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.current.Product_detail,
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff3F3F3F))),
          SizedBox(height: 16.w),
          // 销售时间选择器
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.current.Sale_time),
              GestureDetector(
                onTap: () {
                  showCupertinoModalPopup(
                    context: context,
                    builder: (context) {
                      return Container(
                        height: 250.w,
                        color: Colors.white,
                        child: CupertinoTimerPicker(
                          mode: CupertinoTimerPickerMode.hm,
                          initialTimerDuration: selectedDuration,
                          onTimerDurationChanged: (Duration newDuration) {
                            setState(() {
                              selectedDuration = newDuration;
                            });
                          },
                        ),
                      );
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedDuration.inSeconds > 0
                          ? '${selectedDuration.inHours}时${selectedDuration.inMinutes % 60}分'
                          : S.current.Please_select, // 使用相同的提示文本
                      style: TextStyle(
                        color: Colors.grey, // 颜色一致
                        fontSize: 16.sp, // 字体大小一致
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.grey), // 保持箭头一致
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.w),
          buildTextField(S.current.Number_of_pieces, (value) {
            giftQuantity = value;
          }),
          buildDropdown(S.current.Giveaway, productList, Giveaway, (value) {
            setState(() {
              Giveaway = value;
            });
          }),
        ],
      ),
    );
  }

  Widget buildDropdown(String label, List<Product> productList,
      String? selectedValue, ValueChanged<String?> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 16.sp, color: const Color(0xff3F3F3F)), // 设置大小和颜色
          overflow: TextOverflow.ellipsis, // 避免文字超出
        ),
        DropdownButton<String>(
          value: selectedValue,
          hint: Text(
            S.current.Please_select,
            style:
                TextStyle(fontSize: 16.sp, color: Colors.grey), // 设置提示文本的大小和颜色
            overflow: TextOverflow.ellipsis, // 避免文字超出
          ),
          iconEnabledColor: Colors.grey, // 设置箭头颜色
          onChanged: onChanged,
          items: productList.map<DropdownMenuItem<String>>((Product product) {
            return DropdownMenuItem<String>(
              value: product.reference,
              child: Container(
                constraints: BoxConstraints(maxWidth: 150.w), // 设置最大宽度
                child: Text(
                  product.name,
                  style: TextStyle(
                      fontSize: 16.sp, color: Colors.grey), // 设置选项文本的大小和颜色
                  overflow: TextOverflow.ellipsis, // 避免文字超出
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget buildTextField(String label, ValueChanged<String> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        SizedBox(
          width: 100.w,
          child: TextField(
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Colors.grey, // 设置输入文字的颜色
              fontSize: 16.sp, // 可以根据需要设置字体大小
            ),
            decoration: InputDecoration(
              hintText: S.current.Please_fill_in,
              border: InputBorder.none,
              hintStyle: TextStyle(
                color: Colors.grey, // 提示文本的颜色
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget buildUploadPicWidget() {
    return Container(
      padding:
          EdgeInsets.only(left: 14.w, top: 23.w, right: 14.w, bottom: 18.w),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${S.current.Upload_pictures}${S.current.Upload_pic_tips}"),
          Container(
            margin: EdgeInsets.only(top: 14.w),
            child: Wrap(
              children: [
                GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    width: 92.w,
                    height: 92.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: selectedImage == null
                        ? const Icon(Icons.add)
                        : Image.file(selectedImage!, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSubmitBtn() {
    return Column(
      children: [
        SizedBox(height: 20.w), // 在按钮上方添加间隙
        ElevatedButton(
          onPressed: submitForm,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(150, 50), // 设置按钮的最小宽度和高度
            textStyle: TextStyle(fontSize: 18.sp), // 设置按钮文本的大小
          ),
          child: Text(S.current.Submit),
        ),
      ],
    );
  }
}
