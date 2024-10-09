import 'dart:convert';

import 'package:flutter/material.dart';

import '../../model/product.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';

class ProductCatalogView extends StatefulWidget {
  static const String routeName = "ProductCatalogView";

  const ProductCatalogView({super.key});
  @override
  _ProductCatalogViewState createState() => _ProductCatalogViewState();
}

class _ProductCatalogViewState extends State<ProductCatalogView> {
  List<String> categories1 = ['综合推荐', '全部库存', '供应商', '上新'];
  List<String> categories2 = ['全部商品', '瑞士卷', '丹麦曲奇'];
  List<Product> productList = []; // 商品列表

  @override
  void initState() {
    super.initState();
    fetchProducts(); // 获取商品数据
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Product_Catalog,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 8.0, horizontal: 8.0), // 缩小上下内边距
            child: TextField(
              decoration: InputDecoration(
                hintText: '輸入商品ID/品牌/名稱',
                hintStyle: TextStyle(color: Colors.grey), // 设置提示文字为淡灰色
                prefixIcon:
                    Icon(Icons.search, color: Colors.grey), // 设置搜索图标为淡灰色
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
              ),
            ),
          ),

          // 横向分类列表
          Container(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories2.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: ElevatedButton(
                    onPressed: () {
                      // 点击分类时的操作
                    },
                    child: Text(categories2[index]),
                  ),
                );
              },
            ),
          ),
          // 分类和商品列表的布局
          Expanded(
            child: Row(
              children: [
                // 纵向分类列表
                Container(
                  width: 120,
                  child: ListView.builder(
                    itemCount: categories1.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(categories1[index]),
                        onTap: () {
                          // 点击分类时的操作
                        },
                      );
                    },
                  ),
                ),
                // 商品列表
                Expanded(
                  child: ListView.builder(
                    itemCount: productList.length,
                    itemBuilder: (context, index) {
                      final product = productList[index];
                      return Card(
                        margin: const EdgeInsets.all(8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              // 商品图片
                              Image.network(
                                product.photo,
                                width: 50,
                                height: 50,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(Assets.images404,
                                      width: 50, height: 50); // 确保图片大小一致
                                },
                              ),
                              const SizedBox(width: 8.0), // 间隔
                              // 文本部分
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 上层：商品名称
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500),
                                      maxLines: 2, // 限制为两行
                                      overflow:
                                          TextOverflow.ellipsis, // 溢出时显示省略号
                                    ),
                                    // 下层：价格和添加图标
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "\$${product.price.toStringAsFixed(2)}", // 动态显示价格
                                          style: const TextStyle(
                                            color: Color(0xff444650),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Icon(Icons.add_circle_sharp,
                                            color: Color(0xffFFE351)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
