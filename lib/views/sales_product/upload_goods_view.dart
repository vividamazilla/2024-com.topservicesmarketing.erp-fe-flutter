import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import 'package:http/http.dart' as http;
import '../../model/campaignGift.dart';
import '../../model/product.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class UploadGoodsView extends StatefulWidget {
  static const String routeName = "UploadGoodsView";

  const UploadGoodsView({super.key});

  @override
  State<UploadGoodsView> createState() => _UploadGoodsViewState();
}

class _UploadGoodsViewState extends State<UploadGoodsView> {
  String address = "山姆超市 B區";
  String salesman = "KazKaz";
  String userName = '加載中...';
  String userIdentifier = '加載中...';
  List<CampaignGift> productList = [];
  String? selectedValue;
  TextEditingController giftQuantityController = TextEditingController();
  Duration selectedDuration = const Duration(); // 用于存储选择的时间
  String giftQuantity = '';
  String? Giveaway;

  File? selectedImage;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    giftQuantityController.addListener(() {
      setState(() {
        giftQuantity = giftQuantityController.text;
      });
    });
    fetchGetUser();
    fetchStoredAddresses();
    fetchProducts();
  }

  @override
  void dispose() {
    giftQuantityController.dispose();
    super.dispose();
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;

      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '未知編號';
      });
    } else {
      setState(() {
        ToastUtil.showBottomToast("系统错误");
        userName = '穫取失敗';
        userIdentifier = '穫取失敗';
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
      address = campaign?['name'] ?? "默認地址1";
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

    String? campaignJson = prefs.getString('campaign_data');
    Map<String, dynamic>? campaign;

    try {
      if (campaignJson != null) {
        campaign = jsonDecode(campaignJson) as Map<String, dynamic>;
        reference = campaign['reference'];
      } else {
        debugPrint('No campaignZone_data found in SharedPreferences.');
        return;
      }
    } catch (e) {
      debugPrint('Failed to parse campaignZone_data: $e');
      return;
    }

    try {
      final response = await BaseRequest().toGet('/campaign/$reference/gifts');

      if (response != null && response.data != null) {
        var dataList = response.data as List;
        productList.clear(); // 清空之前的产品列表以避免重复数据

        // 将每个 item 转换为 CampaignProduct 实例并保存
        productList = dataList.map((item) {
          return CampaignGift.fromJson(item);
        }).toList();

        setState(() {}); // 更新 UI 以反映新的产品列表
      } else if (response?.statusCode != 200) {
        ToastUtil.showBottomToast("系统错误");
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('提示'),
              content: Text('今日無贈品數據'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('確定'),
                ),
              ],
            );
          },
        );
        debugPrint('Unexpected response structure: ${response?.data}');
      }
    } catch (e) {
      debugPrint('Failed to fetch products: $e');
    }
  }

  Future<void> submitForm() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    // 获取 `campaignZone_data` 信息
    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone = campaignZoneJson != null
        ? jsonDecode(campaignZoneJson) as Map<String, dynamic>
        : null;
    reference = campaignZone?['reference'] ?? '';

    if (reference.isEmpty) {
      print('Reference 爲空，無法提交');
      return;
    }

    // 校验必填字段
    if (selectedDuration.inSeconds == 0 ||
        giftQuantity.isEmpty ||
        selectedValue == null || // 确保 selectedValue 不为 null
        selectedImage == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('錯誤'),
            content: Text('請確保所有字段均已填寫并選擇圖片'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('確定'),
              ),
            ],
          );
        },
      );
      return;
    }

    if (giftQuantity == '0') {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('提示'),
            content: Text('提交数量不能为0'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('確定'),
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
                Text('正在提交訂單...'),
              ],
            ),
          ),
        );
      },
    );

    try {
      // 构建图片上传的 FormData
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          selectedImage!.path,
          filename: "upload.jpg",
        ),
      });

      // 上传图片请求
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

          // 构建表单数据，确保 `giftGiftDtoList` 为数组
          final requestData = [
            {
              "campaignGift": {
                "reference": selectedValue, // 确保使用 selectedValue
              },
              "geoLatitude": latitude,
              "geoLongitude": longitude,
              "geoSystem": "GOOGLE",
              "giftProof": imageReference,
              "giftDatetime": currentTimestamp,
              "giftQuantity": int.parse(giftQuantity) // 确保 giftQuantity 为整数
            }
          ];

          // 发送表单请求
          var formResponse = await BaseRequest().toPost(
            '/campaign/zone/$reference/gifts',
            data: requestData,
            options: Options(
              headers: {
                "Content-Type": "application/json; charset=utf-8",
              },
            ),
          );

          if (formResponse != null && formResponse.statusCode == 200) {
            Navigator.of(context).pop();
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text('成功'),
                  content: Text('保存贈品記録成功！'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        clearFormData();
                      },
                      child: Text('確定'),
                    ),
                  ],
                );
              },
            );

          } else {
            ToastUtil.showBottomToast("系统错误");
            print('表单提交失败：${formResponse?.statusCode}');
          }
        } else {
          print('上传响应数据格式不正确或 reference 缺失');
        }
      } else {
        ToastUtil.showBottomToast("系统错误");
        print('图片上传失败：${uploadResponse?.statusCode}');
      }
    } catch (e) {
      print('请求失败: $e');
    }
  }

  void clearFormData() {
    setState(() {
      selectedImage = null;
      selectedDuration = Duration.zero;
      giftQuantityController.text = '';
      selectedValue = null;
    });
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
          }, giftQuantityController),
          buildDropdown(S.current.Giveaway, productList, selectedValue,
              (value) {
            setState(() {
              selectedValue = value;
            });
          }),
        ],
      ),
    );
  }

  Widget buildDropdown(
    String label,
    List<CampaignGift> productList,
    String? selectedValue,
    ValueChanged<String?> onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 6,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16.sp,
              color: const Color(0xff3F3F3F),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 2,
          child: DropdownButton<String>(
            value: selectedValue,
            hint: Text(
              S.current.Please_select,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            iconEnabledColor: Colors.grey,
            onChanged: (String? newValue) {
              setState(() {
                selectedValue = newValue; // 更新 selectedValue 的值
                onChanged(newValue); // 调用传入的 onChanged 函数
                print(selectedValue);
              });
            },
            isExpanded: true,
            items: productList
                .map<DropdownMenuItem<String>>((CampaignGift CampaignGift) {
              return DropdownMenuItem<String>(
                value: CampaignGift.reference,
                child: Container(
                  constraints: BoxConstraints(maxWidth: 150.w),
                  child: Text(
                    CampaignGift.name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildTextField(String label, ValueChanged<String> onChanged, TextEditingController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        SizedBox(
          width: 100, // 假设 100 是屏幕宽度的百分比
          child: TextField(
            controller: controller,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Colors.grey, // 设置输入文字的颜色
              fontSize: 16, // 可以根据需要设置字体大小
            ),
            decoration: InputDecoration(
              hintText: '请输入',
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
