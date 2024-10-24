import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/product.dart';
import '../../tools.dart';
import '../../utils/http/base_request.dart';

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

  // 打印购物车内容（可选）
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
  List<String> categories1 = ['综合推荐', '全部库存', '供应商', '上新'];
  List<String> categories2 = ['全部商品', '瑞士卷', '丹麦曲奇'];
  List<Product> productList = []; // 商品列表
  Cart cart = Cart(); // 创建购物车实例
  Map<String, TextEditingController> controllers = {}; // 输入框控制器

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

        // 为每个产品创建一个对应的 TextEditingController
        for (var product in productList) {
          controllers[product.reference] = TextEditingController();
        }

        // 更新 UI 状态
        setState(() {}); // 更新 UI 以反映新的产品列表
      } else {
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

  Future<void> _handleCheckout() async {
    // 检查购物车是否为空
    if (cart.itemCount == 0) {
      // 如果购物车为空，显示一个警告对话框
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('购物车为空'),
            content: Text('您的购物车当前没有任何商品，请添加商品后再尝试提交。'),
            actions: <Widget>[
              TextButton(
                child: Text('确定'),
                onPressed: () {
                  Navigator.of(context).pop(); // 关闭对话框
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
        barrierDismissible: false, // 防止用户点击背景关闭对话框
        builder: (BuildContext context) {
          return WillPopScope(
            onWillPop: () async => false, // 防止用户通过返回键关闭对话框
            child: AlertDialog(
              content: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Text('正在提交订单...'),
                ],
              ),
            ),
          );
        },
      );

      final prefs = await SharedPreferences.getInstance();
      String reference = '';

      // 获取存储的 JSON 字符串
      String? campaignZoneJson = prefs.getString('campaignZone_data');
      Map<String, dynamic>? campaignZone;

      try {
        if (campaignZoneJson != null) {
          campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
          reference = '9d0a9c70-ffce-11ee-8873-acde48001122'; // 这里是硬编码的参考，按需修改
        } else {
          debugPrint('No campaignZone_data found in SharedPreferences.');
          Navigator.of(context).pop(); // 关闭加载指示器
          return; // 如果没有找到数据，直接返回
        }
      } catch (e) {
        debugPrint('Failed to parse campaignZone_data: $e');
        Navigator.of(context).pop(); // 关闭加载指示器
        return; // 如果解析失败，直接返回
      }

      // 构建请求体
      List<Map<String, dynamic>> items = cart.items.map((product) {
        int quantity = cart.getQuantity(product);
        return {
          'product': {'reference': product.reference},
          'quantity': quantity,
        };
      }).toList();

      final requestBody = items;

      try {
        // 发起 PUT 请求
        final response = await BaseRequest().toPut(
          '/campaign/zone/$reference/shipment/plan',
          data: jsonEncode(requestBody), // 将请求体转换为 JSON 字符串
          isShowLoading: true, // 可选：如果需要在请求期间显示加载指示器
        );

        // 处理响应
        if (response != null && response.statusCode == 200) {
          // 成功处理后的逻辑
          // 例如，跳转到结算页面
          Navigator.of(context).pop(); // 关闭加载指示器
        } else {
          // 处理错误情况
          debugPrint(
              'Failed to submit order: ${response?.statusCode} - ${response?.data}');
          Navigator.of(context).pop(); // 关闭加载指示器
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('提交失败'),
                content: Text('无法提交订单，请稍后再试。'),
                actions: <Widget>[
                  TextButton(
                    child: Text('确定'),
                    onPressed: () {
                      Navigator.of(context).pop(); // 关闭对话框
                    },
                  ),
                ],
              );
            },
          );
        }
      } catch (e) {
        debugPrint('Failed to fetch products: $e');
        Navigator.of(context).pop(); // 关闭加载指示器
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('网络错误'),
              content: Text('提交订单时发生网络错误，请检查您的连接并重试。'),
              actions: <Widget>[
                TextButton(
                  child: Text('确定'),
                  onPressed: () {
                    Navigator.of(context).pop(); // 关闭对话框
                  },
                ),
              ],
            );
          },
        );
      }
    }
  }

  Future<void> searchProduct(String query) async {
    try {
      // 根据是否有查询参数决定是否传递参数
      final parameters = query.isNotEmpty ? {'q': query} : null;

      // 调用toGet方法获取商品数据
      final response = await BaseRequest()
          .toGet('/misc/type/product', parameters: parameters);

      if (response != null && response.data is List) {
        // 清空之前的产品列表以避免重复数据
        productList.clear();

        // 从API响应中解析产品列表
        productList = (response.data as List)
            .map((item) => Product.fromJson(item)) // 确保你实现了 fromJson 方法
            .toList();

        // 为每个产品创建一个对应的 TextEditingController
        for (var product in productList) {
          controllers[product.reference] = TextEditingController();
        }

        // 更新UI状态
        setState(() {}); // 更新UI以反映新的产品列表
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
                                          Image.network(
                                            product.photo,
                                            width: 50,
                                            height: 50,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Image.asset(
                                                'assets/images/404.jpg',
                                                width: 50,
                                                height: 50,
                                              );
                                            },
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
                  hintText: '输入商品ID/品牌/名称',
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                ),
                onChanged: (value) {
                  searchProduct(value); // 当文本改变时调用searchProduct方法
                },
              )),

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
                      int quantity = cart.getQuantity(product); // 获取当前商品的数量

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
                                    // 下层：价格和数量控制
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
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (quantity > 0) ...[
                                              // 减少按钮
                                              IconButton(
                                                icon: Icon(Icons.remove,
                                                    color: Colors.grey),
                                                padding: EdgeInsets.all(
                                                    0), // 去除内边距，按钮无间隙
                                                onPressed: () {
                                                  updateCartQuantity(product,
                                                      quantity - 1); // 更新数量
                                                },
                                              ),
                                              // 动态宽度输入框
                                              IntrinsicWidth(
                                                child: TextField(
                                                  controller: controllers[
                                                      product.reference],
                                                  maxLength:
                                                      5, // 限制最大字符长度为4（最大值9999）
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly, // 只允许输入数字
                                                  ],
                                                  decoration:
                                                      const InputDecoration(
                                                    border:
                                                        InputBorder.none, // 无边框
                                                    counterText: "", // 隐藏字符计数器
                                                    isDense: true, // 使输入框高度更小
                                                    contentPadding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 5,
                                                            horizontal:
                                                                0), // 无横向边距
                                                  ),
                                                  textAlign:
                                                      TextAlign.center, // 中心对齐
                                                  keyboardType: TextInputType
                                                      .number, // 数字输入
                                                  onChanged: (value) {
                                                    // 实时限制输入值为 0 到 9999
                                                    int quantity =
                                                        int.tryParse(value) ??
                                                            0;
                                                    if (quantity > 9999) {
                                                      quantity = 9999;
                                                      controllers[product
                                                                  .reference]
                                                              ?.text =
                                                          quantity
                                                              .toString(); // 强制更新为9999
                                                    }
                                                    updateCartQuantity(product,
                                                        quantity); // 实时更新购物车数量
                                                  },
                                                ),
                                              ),
                                            ],
                                            // 增加按钮
                                            IconButton(
                                              icon: Icon(Icons.add_circle_sharp,
                                                  color: Colors.grey),
                                              padding: EdgeInsets.all(
                                                  0), // 去除内边距，按钮无间隙
                                              onPressed: () {
                                                updateCartQuantity(product,
                                                    quantity + 1); // 更新数量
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
