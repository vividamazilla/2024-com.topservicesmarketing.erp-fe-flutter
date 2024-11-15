import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import '../../common/public_keys.dart';
import '../../model/product.dart';
import '../../utils/http/base_request.dart';
import 'package:http/http.dart' as http;

import '../../utils/toast_util.dart';

class ProductTakeStockView extends StatefulWidget {
  static const String routeName = "ProductTakeStockView";

  const ProductTakeStockView({super.key});

  @override
  State<ProductTakeStockView> createState() => _ProductTakeStockViewState();
}

class _ProductTakeStockViewState extends State<ProductTakeStockView> {
  List<Product> productList = [];
  List<TextEditingController> countControllers = [];
  List<TextEditingController> totalControllers = [];
  List<TextEditingController> priceControllers = [];
  String saleTotal = '\$0.00';
  String reference = ''; // 参考商品唯一标识
  List<Product> giftList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchProducts();
    });
  }

  Future<void> fetchProducts() async {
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
                Text('正在加载中...'),
              ],
            ),
          ),
        );
      },
    );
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
      final response =
          await BaseRequest().toGet('/campaign/$reference/products');
      Navigator.of(context).pop(); // 关闭加载对话框
      if (response != null &&
          response.data is List &&
          response.statusCode == 200) {
        productList.clear();
        productList = (response.data as List)
            .map((item) => Product.fromJson(item))
            .toList();

        try {
          final response =
              await BaseRequest().toGet('/campaign/$reference/gifts');

          if (response != null &&
              response.data is List &&
              response.statusCode == 200) {
            var dataList = response.data as List;

            // 将每个 item 转换为 Product 实例并保存
            giftList = dataList.map((item) {
              final giftData = item['gift'] ?? {};
              return Product.fromJson(giftData);
            }).toList();
          } else {
            ToastUtil.showBottomToast("系统错误");
            debugPrint('Unexpected response structure: ${response?.data}');
          }
        } catch (e) {
          debugPrint('Failed to fetch gifts: $e');
        }

        // 剔除 giftList 中的产品
        productList = productList.where((product) {
          return !giftList.any((gift) => gift.reference == product.reference);
        }).toList();

        // 对每个产品的 photo 字段重新请求图片的数据流
        for (var product in productList) {
          if (product.photo != null && product.photo!.isNotEmpty) {
            try {
              // 使用 http 包直接发送请求
              var baseUrl = PublicKeys.baseUrl;
              final response = await http.get(
                Uri.parse('$baseUrl/misc/extern/asset/${product.photo}'),
                headers: {
                  'Accept': 'application/octet-stream',
                },
              );

              if (response.statusCode == 200) {
                // 直接使用二进制数据
                product.photoData = response.bodyBytes;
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
            productList.length, (_) => TextEditingController(text: '0.00'));
        priceControllers = List.generate(
          productList.length,
          (index) => TextEditingController(
            text: productList[index].price.toStringAsFixed(2), // 初始化价格
          ),
        );

        setState(() {
          // 数据加载完成后再加载保存的数量信息
          loadProductQuantities();
        });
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

  void _updateSaleTotal() {
    double total = 0.0;
    for (var totalController in totalControllers) {
      total += double.tryParse(totalController.text) ?? 0.0;
    }
    setState(() {
      saleTotal = '\$${total.toStringAsFixed(2)}';
    });
  }

  Future<void> saveProductQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> productData = {};

    double totalSale = 0.0; // 初始化总销售额

    for (int i = 0; i < productList.length; i++) {
      int quantity = int.tryParse(countControllers[i].text) ?? 0;
      double totalPrice = quantity * productList[i].price; // 计算总价

      if (quantity > 0) {
        productData[productList[i].reference] = {
          'quantity': quantity,
          'totalPrice': totalPrice.toStringAsFixed(2), // 保存总价
        };
        totalSale += totalPrice; // 累加总销售额
      }
    }

    // 保存数量和总销售额数据
    prefs.setString('product_data', jsonEncode(productData));
    prefs.setString('sale_total', totalSale.toStringAsFixed(2)); // 保存总销售额
    debugPrint('Product data saved: ${jsonEncode(productData)}');
    debugPrint('Sale total saved: \$${totalSale.toStringAsFixed(2)}');
  }

  Future<void> loadProductQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    String? productDataJson = prefs.getString('product_data');
    String? saleTotalJson = prefs.getString('sale_total'); // 加载总销售额

    debugPrint('Loaded product data JSON: $productDataJson'); // 调试信息

    if (productDataJson != null) {
      try {
        Map<String, dynamic> productData = jsonDecode(productDataJson);

        for (int i = 0; i < productList.length; i++) {
          String reference = productList[i].reference;
          if (productData.containsKey(reference)) {
            var data = productData[reference];
            int quantity = data['quantity'];
            double totalPrice = double.parse(data['totalPrice']);
            countControllers[i].text = quantity.toString();
            totalControllers[i].text = totalPrice.toStringAsFixed(2);

            debugPrint(
                'Loaded data for $reference: Quantity - $quantity, Total Price - $totalPrice'); // 调试信息
          }
        }
      } catch (e) {
        debugPrint('Failed to parse product quantities: $e'); // 捕获 JSON 解析错误
      }
    } else {
      debugPrint('No product data found in SharedPreferences.');
    }

    // 加载总销售额
    if (saleTotalJson != null) {
      saleTotal = '\$${saleTotalJson}'; // 更新总销售额的显示
      debugPrint('Loaded sale total: $saleTotal'); // 调试信息
    } else {
      debugPrint('No sale total found in SharedPreferences.');
    }
  }

  Future<void> clearSavedQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('product_quantities');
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
        reference = campaignZone['reference'] ?? '';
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
          .toPost('/campaign/zone/$reference/products', data: productData);
      Navigator.of(context).pop();
      if (response != null && response.statusCode == 200) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('通知'),
              content: Text('商品盤點清單上傳成功！'),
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
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('通知'),
              content: Text('商品盤點清單上傳失敗！'),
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
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('通知'),
            content: Text('商品盤點清單上傳失敗！'),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Product_Take_stock,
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
                                  Text(S.current.Selling_price),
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
                                          Text('\$',
                                              style: TextStyle(fontSize: 16)),
                                          SizedBox(width: 4),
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
                                  Text(S.current.Count),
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
                                        border: InputBorder.none,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onChanged: (value) {
                                        int quantity = int.tryParse(value) ?? 0;
                                        int stockQuantity =
                                            productList[index].stockQuantity;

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

                                        double price =
                                            productList[index].price; // 使用商品的价格
                                        double totalPrice = quantity * price;
                                        setState(() {
                                          totalControllers[index].text =
                                              totalPrice.toStringAsFixed(2);
                                        });
                                        _updateSaleTotal(); // 更新总价
                                        saveProductQuantities();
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
                                  Text(S.current.Total_price2),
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
                                          Text('\$',
                                              style: TextStyle(fontSize: 16)),
                                          SizedBox(width: 4),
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
          Container(
            padding: EdgeInsets.only(left: 36.w, right: 29.w, top: 10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.current.SaleTotal,
                  style: TextStyle(
                      fontSize: 18.sp, color: const Color(0xff5E5E5E)),
                ),
                Text(
                  saleTotal,
                  style:
                      TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w500),
                ),
              ],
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
