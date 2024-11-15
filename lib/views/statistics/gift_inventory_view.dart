import 'dart:convert';
import 'package:tsm/tools.dart';
import '../../common/public_keys.dart';
import '../../model/gift.dart';
import '../../utils/http/base_request.dart';
import 'package:http/http.dart' as http;

import '../../utils/toast_util.dart';

class GiftInventoryView extends StatefulWidget {
  static const String routeName = "GiftInventoryView";

  const GiftInventoryView({super.key});

  @override
  State<GiftInventoryView> createState() => _GiftInventoryViewState();
}

class _GiftInventoryViewState extends State<GiftInventoryView> {
  List<Gift> productList = [];
  List<TextEditingController> countControllers = [];
  List<TextEditingController> totalControllers = [];
  List<TextEditingController> priceControllers = [];
  String reference = ''; // 参考商品唯一标识

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();

    // 获取存储的 JSON 字符串
    String? campaignJson = prefs.getString('campaign_data');
    Map<String, dynamic>? campaign;

    try {
      if (campaignJson != null) {
        campaign = jsonDecode(campaignJson) as Map<String, dynamic>;
        reference = campaign['reference']; // 这里是硬编码的参考，按需修改
      } else {
        debugPrint('No campaignZone_data found in SharedPreferences.');
        return; // 如果没有找到数据，直接返回
      }
    } catch (e) {
      debugPrint('Failed to parse campaignZone_data: $e');
      return; // 如果解析失败，直接返回
    }

    try {
      final response = await BaseRequest().toGet('/campaign/$reference/gifts');

      if (response != null &&
          response.data is List &&
          response.statusCode == 200) {
        var dataList = response.data as List;
        productList.clear(); // 清空之前的产品列表以避免重复数据

        // 将每个 item 转换为 CampaignProduct 实例并保存
        productList = dataList.map((item) {
          return Gift.fromJson(item);
        }).toList();
        // 对每个产品的 photo 字段重新请求图片的数据流
        for (var Gift in productList) {
          if (Gift.photo != null && Gift.photo!.isNotEmpty) {
            try {
              // 使用 http 包直接发送请求
              var baseUrl = PublicKeys.baseUrl;

              final response = await http.get(
                Uri.parse('$baseUrl/misc/extern/asset/${Gift.photo}'),
                headers: {
                  'Accept': 'application/octet-stream',
                },
              );

              if (response.statusCode == 200) {
                // 直接使用二进制数据
                Gift.photoData = response.bodyBytes;
                debugPrint(
                    'Successfully retrieved photo data with length: ${Gift.photoData!.length}');
              } else {
                debugPrint(
                    'Failed to fetch photo with status: ${response.statusCode}');
              }
            } catch (e) {
              debugPrint('Failed to fetch product photo: $e');
            }
          }
        }
        // 初始化每个商品的 TextEditingController
        countControllers = List.generate(
            productList.length, (_) => TextEditingController(text: '0'));
        totalControllers = List.generate(
            productList.length, (_) => TextEditingController(text: '0'));
        priceControllers = List.generate(
          productList.length,
          (index) => TextEditingController(
            text: productList[index].stockQuantity.toStringAsFixed(0), // 初始化价格
          ),
        );

        setState(() {});
      } else {
        ToastUtil.showBottomToast("系统错误");
        debugPrint('Unexpected response structure: ${response?.data}');
      }
    } catch (e) {
      debugPrint('Failed to fetch products: $e');
    }
  }

  @override
  void dispose() {
    // 确保在页面销毁时清理控制器
    for (var controller in countControllers) {
      controller.dispose();
    }
    for (var controller in totalControllers) {
      controller.dispose();
    }
    for (var controller in priceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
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

    List<Map<String, dynamic>> productData = [];

    for (int i = 0; i < productList.length; i++) {
      int quantity = int.tryParse(countControllers[i].text) ?? 0;
      if (quantity > 0) {
        productData.add({
          "product": {"reference": productList[i].reference},
          "quantity": quantity,
        });
      }
    }

    if (productData.isEmpty) {
      Navigator.of(context).pop(); // 关闭加载对话框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('通知'),
            content: Text('沒有商品數量大於 0，無法提交訂單！'),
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

    final prefs = await SharedPreferences.getInstance();

    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone;

    try {
      if (campaignZoneJson != null) {
        campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
        reference =
            campaignZone['reference'] ?? ''; // 这里应该是你从 campaignZone 中获取的唯一标识
      } else {
        debugPrint('No campaignZone_data found in SharedPreferences.');
        return;
      }
    } catch (e) {
      debugPrint('Failed to parse campaignZone_data: $e');
      return;
    }

    try {
      final response = await BaseRequest()
          .toPost('/campaign/zone/$reference/gifts', data: productData);
      Navigator.of(context).pop();
      if (response != null && response.statusCode == 200) {
        // 提交成功后可以显示提示或者处理逻辑
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('通知'),
              content: Text('贈品盤點清單上傳成功！'),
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
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('通知'),
              content: Text('贈品盤點清單上傳失敗！'),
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
      }
    } catch (e) {
      debugPrint('提交失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Gift_inventory,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: productList.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            margin: EdgeInsets.only(right: 12.w),
                            child: productList[index].photoData != null
                                ? Image.memory(
                                    productList[index].photoData!,
                                    width: 88.w,
                                    height: 94.w,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        Assets.images404,
                                        width: 88.w,
                                        height: 94.w,
                                      ); // 如果加载失败，显示默认图片
                                    },
                                  )
                                : Image.network(
                                    '/misc/extern/asset/${productList[index].photo}', // 使用网络图片
                                    width: 88.w,
                                    height: 94.w,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        Assets.images404,
                                        width: 88.w,
                                        height: 94.w,
                                      ); // 如果加载失败，显示默认图片
                                    },
                                  ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  productList[index].name,
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: const Color(0xff444650)),
                                ),
                                SizedBox(height: 9),
                                Text(
                                  productList[index].stockQuantity.toString(),
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: const Color(0xff444650)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(S.current.Opening_number),
                                  SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller:
                                                  priceControllers[index],
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                border: InputBorder.none,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: 10),
                                              ),
                                              readOnly: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          Expanded(
                            child: Center(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(S.current.Number_of_pieces2),
                                  SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: TextField(
                                      controller: countControllers[index],
                                      textAlign: TextAlign.center,
                                      decoration: InputDecoration(
                                          border: InputBorder.none),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onChanged: (value) {
                                        int quantity = int.tryParse(value) ?? 0;
                                        int stockQuantity = productList[index]
                                            .stockQuantity; // 使用商品的库存数量
                                        if (quantity > stockQuantity) {
                                          // 超出库存数量，显示提示
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text('通知'),
                                                content:
                                                    Text('輸入的數量超過庫存數量，請重新輸入！'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                      // 将输入框重置为库存数量
                                                      countControllers[index]
                                                              .text =
                                                          stockQuantity
                                                              .toString();
                                                    },
                                                    child: Text('確定'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                          return;
                                        }
                                        double totalPrice = stockQuantity
                                                .toDouble() -
                                            quantity
                                                .toDouble(); // 将 int 转换为 double

                                        if (totalPrice < 0) {
                                          // 如果总价小于0，恢复之前的数量，并弹出提示框
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text('輸入的數量超過庫存數量')),
                                          );
                                          setState(() {
                                            countControllers[index]
                                                .text = (int.tryParse(
                                                        countControllers[index]
                                                            .text) ??
                                                    0)
                                                .toString();
                                          });
                                        } else {
                                          // 否则，更新总价
                                          setState(() {
                                            totalControllers[index].text =
                                                totalPrice.toStringAsFixed(0);
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          Expanded(
                            child: Center(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(S.current.Remainder),
                                  SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller:
                                                  totalControllers[index],
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                border: InputBorder.none,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: 10),
                                              ),
                                              readOnly: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 16, horizontal: 10), // 垂直方向16px，水平方向10px
            child: ElevatedButton(
              onPressed: submit,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey[200], // 文字颜色
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  side: BorderSide.none, // 无边框线
                ),
                padding: EdgeInsets.zero, // 移除默认内边距
              ),
              child: Container(
                width: double.infinity - 20, // 减去两边各10px
                height: 50, // 设置按钮高度
                alignment: Alignment.center, // 居中文本
                child: Text(
                  S.current.Submit,
                  style: TextStyle(fontSize: 18), // 可以根据需要调整字体大小
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
