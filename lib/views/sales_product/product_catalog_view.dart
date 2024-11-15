import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/public_keys.dart';
import '../../model/product.dart';
import '../../model/typeCategories.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';
import 'package:http/http.dart' as http;

import '../../utils/toast_util.dart';

class Cart {
  Map<String, int> _itemQuantities = {}; // 存储每个产品的数量
  Map<String, Product> products = {}; // 存储产品引用到产品实例的映射

  // 添加商品
  void add(Product product) {
    final reference = product.reference;
    if (products.containsKey(reference)) {
      _itemQuantities.update(reference, (value) => value + 1);
      print(
          'Updated quantity for ${product.name}: Old Quantity: ${_itemQuantities[reference]! - 1}, New Quantity: ${_itemQuantities[reference]}');
    } else {
      products[reference] = product;
      _itemQuantities[reference] = 1;
      print('Added new product: ${product.name} with quantity: 1');
    }
  }

  // 更新商品数量
  void updateQuantity(Product product, int quantity) {
    final reference = product.reference;
    if (quantity <= 0) {
      _itemQuantities.remove(reference);
      products.remove(reference);
      print('Removed product: ${product.name}');
    } else {
      if (_itemQuantities.containsKey(reference)) {
        print(
            'Updating quantity for ${product.name}: Old Quantity: ${_itemQuantities[reference]}, New Quantity: $quantity');
      } else {
        print('Adding new product: ${product.name} with quantity: $quantity');
        products[reference] = product; // 只有当商品不存在时才添加新的商品实例
      }
      _itemQuantities[reference] = quantity;
    }
  }

  // 获取总价
  double get totalPrice {
    return _itemQuantities.entries.fold(0.0, (sum, entry) {
      return sum + (entry.value * products[entry.key]!.price);
    });
  }

  // 获取总商品数
  int get itemCount {
    return _itemQuantities.values.fold(0, (sum, count) => sum + count);
  }

  // 获取某个商品的数量
  int getQuantity(Product product) {
    return _itemQuantities[product.reference] ?? 0;
  }

  // 获取购物车中的所有商品
  List<Product> get items {
    return _itemQuantities.entries
        .map((entry) => products[entry.key]!)
        .toList();
  }

  //清空购物车
  void clearCart() {
    _itemQuantities.clear();
    products.clear();
  }

  // 打印购物车内容
  void printCartItems() {
    _itemQuantities.forEach((reference, quantity) {
      final product = products[reference];
      if (product != null) {
        print(
            'Product: ${product.name}, Quantity: $quantity, Price: \$${product.price.toStringAsFixed(2)}');
      }
    });
  }
}

class ProductCatalogView extends StatefulWidget {
  static const String routeName = "ProductCatalogView";

  const ProductCatalogView({super.key});

  @override
  _ProductCatalogViewState createState() => _ProductCatalogViewState();
}

class CustomDrawer extends StatelessWidget {
  final double drawerWidth; // 自定义侧边栏的宽度
  final Widget child; // 侧边栏的内容

  CustomDrawer({required this.drawerWidth, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: drawerWidth,
      child: child,
    );
  }
}

class _ProductCatalogViewState extends State<ProductCatalogView> {
  List<List<String>> categories = [
    ['綜合推薦'],
    ['全部庫存', '庫存充足', '庫存不足'],
    ['供應商'],
    ['上新', '倒叙', '順序']
  ];
  List<TypeCategories> typeCategories = [];
  List<Product> productList = []; // 商品列表
  List<Product> giftList = [];
  List<Product> filteredProducts = [];
  Cart cart = Cart(); // 创建购物车实例
  Map<String, TextEditingController> controllers = {}; // 输入框控制器
  int selectedIndex = 0;
  int selectedIndex2 = 0;
  String selectedReferences = "";
  bool isAscending = false;
  List<int> selectedSubIndex = [0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    fetchProducts(); // 获取商品数据
    fetchProductsType();
  }

  Future<void> fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    // 获取存储的 JSON 字符串
    String? campaignJson = prefs.getString('campaign_data');
    Map<String, dynamic>? campaign;

    try {
      if (campaignJson != null) {
        campaign = jsonDecode(campaignJson) as Map<String, dynamic>;
        reference = campaign['reference']; // 这里是硬编码的参考，按需修改
      } else {
        debugPrint('No campaign_data found in SharedPreferences.');
        return; // 如果没有找到数据，直接返回
      }
    } catch (e) {
      debugPrint('Failed to parse campaign_data: $e');
      return; // 如果解析失败，直接返回
    }

    try {
      // 第一次请求获取商品列表
      final response =
          await BaseRequest().toGet('/campaign/$reference/products');

      if (response != null &&
          response.data is List &&
          response.statusCode == 200) {
        // 清空之前的产品列表以避免重复数据
        productList.clear();

        // 从 API 响应中解析产品列表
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

        for (var product in productList) {
          controllers[product.reference] = TextEditingController();
        }

        // 对每个产品的 photo 字段重新请求图片的数据流
        for (var product in productList) {
          if (product.photo.isNotEmpty) {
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

        updateProductList("");
        // 更新 UI 状态
        setState(() {}); // 更新 UI 以反映新的产品列表和图片
      } else {
        ToastUtil.showBottomToast("系统错误");
        debugPrint('Unexpected response structure: ${response?.data}');
      }
    } catch (e) {
      debugPrint('Failed to fetch products: $e');
    }
  }

  Future<void> fetchProductsType() async {
    try {
      // 第一次请求获取商品列表
      final response = await BaseRequest().toGet('/misc/type/product');

      if (response != null &&
          response.data is List &&
          response.statusCode == 200) {
        // 清空之前的产品列表以避免重复数据
        typeCategories.clear();

        // 从 API 响应中解析产品列表
        typeCategories = (response.data as List)
            .map((item) => TypeCategories.fromJson(item))
            .toList();

        // 在列表开头插入一个 "全部商品" 对象
        typeCategories.insert(
            0,
            TypeCategories(
              id: 0, // 可以选择一个特殊的 ID，例如 0
              reference: "",
              name: "全部商品",
              active: 1, // 假设 "全部商品" 是活跃的
              made: 0, // 可以选择一个空字符串或当前时间戳
              revised: null,
              purged: null,
            ));

        // 更新 UI 状态
        setState(() {}); // 更新 UI 以反映新的产品列表和图片
      } else {
        ToastUtil.showBottomToast("系统错误");
        debugPrint('Unexpected response structure: ${response?.data}');
      }
    } catch (e) {
      debugPrint('Failed to fetch products: $e');
    }
  }

  void updateCartQuantity(Product product, int quantity) {
    setState(() {
      cart.updateQuantity(product, quantity); // 更新购物车中商品的数量

      // 确保对应的输入框更新
      if (controllers.containsKey(product.reference)) {
        controllers[product.reference]?.text = quantity.toString(); // 更新输入框
        print('Updated input field for ${product.name} to quantity: $quantity');
      } else {
        print('No controller found for ${product.name}');
      }

      printCartItems();
    });
  }

  void printCartItems() {
    for (var product in cart.items) {
      debugPrint(
          'Product: ${product.name}, Quantity: ${cart.getQuantity(product)}, Price: \$${product.price.toStringAsFixed(2)}');
    }
  }

  void updateProductList(String selectedReferences) {
    if (selectedReferences.isEmpty) {
      // 如果选中的是 "全部商品"，则显示所有产品
      filteredProducts = productList;
    } else {
      // 根据 selectedReference 过滤产品列表
      filteredProducts = productList.where((product) {
        return product.productType.reference == selectedReferences;
      }).toList();
    }

    // 更新 UI 状态
    setState(() {});
  }

  Future<void> _handleCheckout() async {
    if (cart.itemCount == 0) {
      // 显示购物车为空的警告
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('購物車爲空'),
            content: Text('您的購物車當前沒有任何商品，請添加商品後再嘗試提交。'),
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
    } else {
      // 显示加载指示器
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

      // 获取缓存的 campaignZone 数据
      final prefs = await SharedPreferences.getInstance();
      String reference = '';

      try {
        String? campaignZoneJson = prefs.getString('campaignZone_data');
        if (campaignZoneJson != null) {
          var campaignZone =
              jsonDecode(campaignZoneJson) as Map<String, dynamic>;
          reference = campaignZone['reference'];
        } else {
          debugPrint('No campaignZone_data found in SharedPreferences.');
          Navigator.of(context).pop();
          return;
        }
      } catch (e) {
        debugPrint('Failed to parse campaignZone_data: $e');
        Navigator.of(context).pop();
        return;
      }

      // 构建请求体
      List<Map<String, dynamic>> items = cart.items.map((product) {
        int quantity = cart.getQuantity(product);
        return {
          'product': {'reference': product.reference},
          'quantity': quantity,
        };
      }).toList();

      try {
        // 发起 PUT 请求
        final response = await BaseRequest().toPut(
          '/campaign/zone/$reference/shipment/plan',
          data: jsonEncode(items),
          isShowLoading: false, // 禁用内部加载指示器
        );

        Navigator.of(context).pop(); // 关闭加载指示器
        if (response != null && response.statusCode == 200) {
          // 显示提交成功对话框
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('通知'),
                content: Text('您的訂單已成功提交！'),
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
          setState(() {
            cart.clearCart();
          });
        } else {
          ToastUtil.showBottomToast("系统错误");
          debugPrint(
              'Failed to submit order: ${response?.statusCode} - ${response?.data}');
          _showErrorDialog('提交失敗', '無法提交訂單，請稍後再試。');
        }
      } catch (e) {
        debugPrint('Network error: $e');
        Navigator.of(context).pop();
        _showErrorDialog('網絡錯誤', '提交訂單時發生網絡錯誤，請檢查您的連接并重試。');
      }
    }
  }

// 显示错误对话框
  void _showErrorDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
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
  }

  Future<void> searchProduct(String query) async {
    if (query != null && query.isNotEmpty) {
      filteredProducts = productList.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    // 更新 UI 状态
    setState(() {});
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
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.shopping_cart_outlined),
              onPressed: () {
                Scaffold.of(context).openDrawer(); // 左侧点击打开购物车
              },
            );
          },
        ),
      ),
      drawer: CustomDrawer(
        drawerWidth: 350.0,
        child: Drawer(
          child: SafeArea(
            // 添加 SafeArea 来避免状态栏覆盖内容
            child: Column(
              children: [
                // 在购物车 Drawer 中
                Expanded(
                  child: cart.itemCount == 0
                      ? const Center(child: Text('购物车是空的'))
                      : ListView.builder(
                          itemCount: cart.items.length,
                          itemBuilder: (context, index) {
                            final product =
                                cart.items[index]; // 从 cart.items 获取商品
                            int quantity = cart.getQuantity(product);

                            return quantity > 0
                                ? Card(
                                    margin: const EdgeInsets.all(8.0),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        children: [
                                          Container(
                                            margin:
                                                EdgeInsets.only(right: 12.w),
                                            child: product.photoData != null
                                                ? Image.memory(
                                                    product.photoData!,
                                                    width: 50.w,
                                                    height: 50.w,
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Image.asset(
                                                        Assets.images404,
                                                        width: 50.w,
                                                        height: 50.w,
                                                      ); // 如果加载失败，显示默认图片
                                                    },
                                                  )
                                                : Image.network(
                                                    '/misc/extern/asset/${product.photo}', // 使用网络图片
                                                    width: 50.w,
                                                    height: 50.w,
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Image.asset(
                                                        Assets.images404,
                                                        width: 50.w,
                                                        height: 50.w,
                                                      ); // 如果加载失败，显示默认图片
                                                    },
                                                  ),
                                          ),
                                          const SizedBox(width: 8.0),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  product.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 4.0),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "\$${product.price.toStringAsFixed(2)}",
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xff444650),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        IconButton(
                                                          icon: Icon(
                                                              Icons.remove,
                                                              color:
                                                                  Colors.grey),
                                                          onPressed: () =>
                                                              updateCartQuantity(
                                                                  product,
                                                                  quantity -
                                                                      1), // 如果数量为1，禁用减少按钮
                                                        ),
                                                        IntrinsicWidth(
                                                          child: TextField(
                                                            controller:
                                                                controllers[product
                                                                    .reference],
                                                            maxLength:
                                                                5, // 限制最大字符长度为4（最大值9999）
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .digitsOnly, // 只允许输入数字
                                                            ],
                                                            decoration:
                                                                const InputDecoration(
                                                              border: InputBorder
                                                                  .none, // 无边框
                                                              counterText:
                                                                  "", // 隐藏字符计数器
                                                              isDense:
                                                                  true, // 使输入框高度更小
                                                              contentPadding:
                                                                  EdgeInsets.symmetric(
                                                                      vertical:
                                                                          5,
                                                                      horizontal:
                                                                          0), // 无横向边距
                                                            ),
                                                            textAlign: TextAlign
                                                                .center, // 中心对齐
                                                            keyboardType:
                                                                TextInputType
                                                                    .number, // 数字输入
                                                            onChanged: (value) {
                                                              int newQuantity =
                                                                  int.tryParse(
                                                                          value) ??
                                                                      0;
                                                              // 实时限制输入值为 0 到 9999
                                                              if (newQuantity >
                                                                  9999) {
                                                                newQuantity =
                                                                    9999;
                                                                controllers[product
                                                                            .reference]
                                                                        ?.text =
                                                                    newQuantity
                                                                        .toString(); // 强制更新为9999
                                                              }
                                                              updateCartQuantity(
                                                                  product,
                                                                  newQuantity); // 实时更新购物车数量
                                                            },
                                                          ),
                                                        ),
                                                        IconButton(
                                                          icon: Icon(
                                                              Icons
                                                                  .add_circle_sharp,
                                                              color:
                                                                  Colors.grey),
                                                          onPressed: () =>
                                                              updateCartQuantity(
                                                                  product,
                                                                  quantity + 1),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Container();
                          },
                        ),
                ),
                // 总价与去结算按钮
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "总价: \$${cart.totalPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8.0), // 总价与按钮间距
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleCheckout,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            backgroundColor: Colors.blueAccent,
                          ),
                          child: const Text(
                            '提交',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                ),
                onChanged: (value) {
                  searchProduct(value); // 当文本改变时调用searchProduct方法
                },
              )),
          Container(
            height: 40, // 调整高度
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly, // 均匀分布
              children: List.generate(categories.length, (index) {
                return Expanded(
                  child: DropdownButton<int>(
                    value: selectedSubIndex[index],
                    onChanged: (value) {
                      setState(() {
                        selectedSubIndex[index] = value!;
                        selectedIndex = index; // 更新选中的按钮索引
                        if (index == 3) {
                          // 按时间排序
                          if (selectedSubIndex[index] == 1) {
                            filteredProducts
                                .sort((a, b) => b.made.compareTo(a.made));
                            print("倒叙");
                            isAscending = false;
                          } else if (selectedSubIndex[index] == 2) {
                            filteredProducts
                                .sort((a, b) => a.made.compareTo(b.made));
                            print("順序");
                            isAscending = true;
                          }
                        } else {
                          // 根据类别筛选产品
                          filteredProducts = productList.where((product) {
                            if (index == 0) {
                              return true; // 综合推荐
                            } else if (index == 1) {
                              switch (selectedSubIndex[index]) {
                                case 1:
                                  return product.stockQuantity > 50; // 库存充足
                                case 2:
                                  return product.stockQuantity == 0; // 库存不足
                                default:
                                  return true; // 全部库存
                              }
                            } else if (index == 2) {
                              return true; // 供应商
                            }
                            return false;
                          }).toList();
                          isAscending = true; // 重置排序方向
                        }
                      });
                    },
                    items: categories[index]
                        .map<DropdownMenuItem<int>>((String value) {
                      return DropdownMenuItem<int>(
                        value: categories[index].indexOf(value),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(left: 4.0), // 调整文字和图标的间距
                          child: Container(
                            alignment: AlignmentDirectional.center, // 文字居中
                            child: Text(
                              value,
                              style: TextStyle(
                                color: selectedIndex == index
                                    ? Colors.black
                                    : Colors.grey, // 选中的文字变黑色，未选中的为灰色
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),

                    icon: Icon(
                      index == 3
                          ? (isAscending
                              ? Icons.arrow_upward
                              : Icons.arrow_downward)
                          : Icons.keyboard_arrow_down,
                      color: selectedIndex == index
                          ? Colors.black
                          : Colors.grey, // 选中的箭头变黑色，未选中的为灰色
                      size: 16, // 图标大小
                    ),
                    dropdownColor: Colors.white, // 下拉菜单背景色
                    underline: Container(), // 去掉下划线
                    style: TextStyle(
                      color: selectedIndex == index
                          ? Colors.black
                          : Colors.grey, // 选中的文字变黑色，未选中的为灰色
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                // 纵向分类列表
                Container(
                  width: 120,
                  child: ListView.builder(
                    itemCount: typeCategories.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(
                          typeCategories[index].name,
                          style: TextStyle(
                            color: selectedIndex2 == index
                                ? Colors.black
                                : Colors.grey, // 选中的文字变黑色，未选中的为灰色
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            selectedIndex2 = index; // 更新选中的列表项索引
                            selectedReferences =
                                typeCategories[index].reference;
                            updateProductList(selectedReferences);
                          });
                        },
                      );
                    },
                  ),
                ),
                // 商品列表
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      int quantity = cart.getQuantity(product); // 获取当前商品的数量

                      return Card(
                        margin: const EdgeInsets.all(8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 商品图片
                              Container(
                                margin: EdgeInsets.only(right: 12),
                                child: product.photoData != null
                                    ? Image.memory(
                                        product.photoData!,
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Image.asset(
                                            Assets.images404,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      )
                                    : Image.network(
                                        '/misc/extern/asset/${product.photo}',
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Image.asset(
                                            Assets.images404,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      ),
                              ),
                              const SizedBox(width: 8.0),
                              // 文本部分
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 商品名称
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4.0),
                                    // 价格和数量控制
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // 显示价格
                                        Text(
                                          "\$${product.price.toStringAsFixed(2)}",
                                          style: const TextStyle(
                                            color: Color(0xff444650),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        // 数量控制区域
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (quantity > 0) ...[
                                              // 减少按钮
                                              IconButton(
                                                icon: Icon(Icons.remove,
                                                    color: Colors.grey),
                                                padding: EdgeInsets.zero,
                                                onPressed: () {
                                                  updateCartQuantity(
                                                      product, quantity - 1);
                                                },
                                              ),
                                              // 动态输入框
                                              Flexible(
                                                child: ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                      maxWidth: 40), // 限制最大宽度
                                                  child: TextField(
                                                    controller: controllers[
                                                        product.reference],
                                                    maxLength: 5,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      LengthLimitingTextInputFormatter(
                                                          5),
                                                    ],
                                                    decoration:
                                                        const InputDecoration(
                                                      border: InputBorder.none,
                                                      counterText: "",
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 0,
                                                      ),
                                                    ),
                                                    textAlign: TextAlign.center,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    onChanged: (value) {
                                                      int quantity =
                                                          int.tryParse(value) ??
                                                              0;
                                                      if (quantity > 9999) {
                                                        quantity = 9999;
                                                        controllers[product
                                                                    .reference]
                                                                ?.text =
                                                            quantity.toString();
                                                      } else if (value.length >
                                                          2) {
                                                        controllers[product
                                                                    .reference]
                                                                ?.text =
                                                            value.substring(
                                                                0, 2);
                                                        controllers[product
                                                                    .reference]
                                                                ?.selection =
                                                            TextSelection
                                                                .fromPosition(
                                                          TextPosition(
                                                              offset: 2),
                                                        );
                                                      }
                                                      updateCartQuantity(
                                                          product, quantity);
                                                    },
                                                  ),
                                                ),
                                              )
                                            ],
                                            // 增加按钮
                                            IconButton(
                                              icon: Icon(Icons.add_circle_sharp,
                                                  color: Colors.grey),
                                              padding: EdgeInsets.zero,
                                              onPressed: () {
                                                updateCartQuantity(
                                                    product, quantity + 1);
                                                debugPrint(product.reference);
                                              },
                                            ),
                                          ],
                                        ),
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
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
