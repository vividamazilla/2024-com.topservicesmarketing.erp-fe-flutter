import 'dart:convert';

import 'package:tsm/tools.dart';

import '../../model/product.dart';
import '../../utils/http/base_request.dart';

class GiftInventoryView extends StatefulWidget {
  static const String routeName = "GiftInventoryView";

  const GiftInventoryView({super.key});

  @override
  State<GiftInventoryView> createState() => _GiftInventoryViewState();
}

class _GiftInventoryViewState extends State<GiftInventoryView> {
  List<Product> productList = [];
  List<TextEditingController> countControllers = [];
  List<TextEditingController> totalControllers = [];
  List<TextEditingController> priceControllers = [];
  String saleTotal = '\$0.00';
  String reference = ''; // 参考商品唯一标识

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();

    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone;

    try {
      if (campaignZoneJson != null) {
        campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
        reference =
            '9d0a9c70-ffce-11ee-8873-acde48001122'; // 这里应该是你从 campaignZone 中获取的唯一标识
      } else {
        debugPrint('No campaignZone_data found in SharedPreferences.');
        return;
      }
    } catch (e) {
      debugPrint('Failed to parse campaignZone_data: $e');
      return;
    }

    try {
      final response =
          await BaseRequest().toGet('/campaign/$reference/products');

      if (response != null && response.data is List) {
        productList.clear();
        productList = (response.data as List)
            .map((item) => Product.fromJson(item))
            .toList();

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

        setState(() {});
      } else {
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

  Future<void> submit() async {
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

    final prefs = await SharedPreferences.getInstance();

    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone;

    try {
      if (campaignZoneJson != null) {
        campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
        reference =
            '9d0a9c70-ffce-11ee-8873-acde48001122'; // 这里应该是你从 campaignZone 中获取的唯一标识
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

      if (response != null && response.statusCode == 200) {
        // 提交成功后可以显示提示或者处理逻辑
        debugPrint('提交成功: ${response.data}');
      } else {
        debugPrint('提交失败: ${response?.data}');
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
                          Expanded(
                            child: Image.asset(
                              productList[index].photo,
                              width: 50,
                              height: 50,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(Assets.images404,
                                    width: 88.w, height: 94.w);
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
                                        double price =
                                            productList[index].price; // 使用商品的价格
                                        double totalPrice = quantity * price;
                                        setState(() {
                                          totalControllers[index].text =
                                              totalPrice.toStringAsFixed(2);
                                        });
                                        _updateSaleTotal(); // 更新总价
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
