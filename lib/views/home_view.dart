import 'dart:convert';

import 'package:card_swiper/card_swiper.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/clock_in/clock_in_view.dart';
import 'package:tsm/views/sales_product/product_catalog_view.dart';
import 'package:tsm/views/sales_product/sales_product_list_view.dart';
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import 'package:tsm/views/sign_login/my_page_view.dart';
import 'package:tsm/views/statistics/messages_view.dart';
import 'package:tsm/views/statistics/statistics_view.dart';
import 'package:tsm/views/statistics/take_stock_view.dart';
import 'package:http/http.dart' as http;
import '../common/public_keys.dart';
import '../model/product.dart';
import '../utils/http/base_request.dart';
import '../utils/toast_util.dart';
import '../widgets/bottom_navigation_bar.dart';

class HomeView extends StatefulWidget {
  static const String routeName = "HomeView";

  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String address1 = "";
  String address2 = "";
  List swiperList = [];
  List<Product> productList = [];
  SwiperController sc = SwiperController();
  Position? _currentPosition;
  LatLng? _mapCenter;
  MapController _mapController = MapController(); // 添加 MapController
  double _zoomLevel = 16.0; // 添加缩放级别
  List<Product> giftList = [];

  List<FunctionalItem> functionalAreaList = [
    FunctionalItem(
        image: Assets.iconsLocationFilled, label: S.current.Clock_in),
    FunctionalItem(
        image: Assets.iconsArrowBigUpLinesFilled, label: S.current.Upload),
    FunctionalItem(
        image: Assets.iconsCalculatorFilled, label: S.current.Statistics),
  ];
  List<TableItem> tableList = [
    TableItem(label: S.current.New_product_launch, isSelected: true),
    TableItem(label: S.current.Best_selling_products),
    TableItem(label: S.current.Recommended_products),
  ];
  int currSwiperIndex = 0;
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index; // 更新当前索引
    });
  }

  @override
  void initState() {
    super.initState();
    fetchStoredAddresses(); // 初始化时获取数据
    //fetchCampaignPhotos();
    fetchProducts();
    _getCurrentLocation();
    _initializeLocation();
    _loadLocalImages();
  }

  Future<void> _loadLocalImages() async {
    // 定义本地图片资源路径
    List<String> localImagePaths = [
      'assets/images/image_1.jpg',
      'assets/images/image_2.jpg',
      'assets/images/image_3.jpg',
      'assets/images/image_4.jpg',
    ];

    for (var imagePath in localImagePaths) {
      try {
        final ByteData? data = await rootBundle.load(imagePath);
        if (data != null) {
          final Uint8List bytes = data.buffer.asUint8List();
          swiperList.add(bytes);
        } else {
          print('Failed to load image: $imagePath');
        }
      } catch (e) {
        print('Error loading image: $imagePath - $e');
      }
    }

    setState(() {});
  }

  Future<void> _getCurrentLocation() async {
    final prefs = await SharedPreferences.getInstance();

    // 检查存储的数据
    String? campaignZoneJson = prefs.getString('campaignZone_data');
    print("Stored campaignZone_data: $campaignZoneJson");

    setState(() {
      // 检查并解析 JSON 字符串为 Map
      Map<String, dynamic>? campaignZone = campaignZoneJson != null
          ? jsonDecode(campaignZoneJson) as Map<String, dynamic>
          : null;

      if (campaignZone == null) {
        print("Campaign zone data is null");
        return; // 数据为空，直接返回
      }

      // 从解析后的对象中提取 store 的数据
      Map<String, dynamic>? store =
          campaignZone['store'] as Map<String, dynamic>?;
      if (store == null) {
        print("Store data is null");
        return; // store 数据为空，直接返回
      }

      // 提取 geoLatitude 和 geoLongitude
      var latitude = store['geoLatitude'] ?? 0.0; // 确保有默认值
      var longitude = store['geoLongitude'] ?? 0.0; // 确保有默认值

      // 将经纬度转换为 LatLng 对象
      _mapCenter = LatLng(latitude, longitude);
      print("Current location: Latitude: $latitude, Longitude: $longitude");
      print("Map Center: $_mapCenter");
    });
  }

  Future<void> _initializeLocation() async {
    await _getCurrentLocation(); // 获取当前位置
    setState(() {
      if (_mapCenter != null) {
        _mapController.move(_mapCenter!, _zoomLevel); // 设置地图中心为当前位置
      }
    });
  }

  Future<void> fetchStoredAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // 获取存储的 JSON 字符串
      String? campaignJson =
          prefs.getString('campaign_data'); // 获取 campaign 的数据
      String? storeJson = prefs.getString('store_data'); // 获取 store 的数据

      // 检查并解析 JSON 字符串为 Map
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;
      Map<String, dynamic>? store = storeJson != null
          ? jsonDecode(storeJson) as Map<String, dynamic>
          : null;

      // 从解析后的对象中提取数据
      address1 = campaign?['name'] ?? "默認地址1"; // 提取 campaign 的 name
      address2 = store?['addressLine'] ?? "默認地址2"; // 提取 store 的 addressLine
    });
  }

  Future<void> fetchCampaignPhotos() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    // 获取存储的 JSON 字符串
    String? campaignZoneJson = prefs.getString('campaignZone_data');
    Map<String, dynamic>? campaignZone;

    try {
      if (campaignZoneJson != null) {
        campaignZone = jsonDecode(campaignZoneJson) as Map<String, dynamic>;
        print(campaignZone);
        reference = campaignZone['reference'] ?? ''; // 提取 store 的 reference
      } else {
        debugPrint('No campaign_data found in SharedPreferences.');
        return; // 如果没有找到数据，直接返回
      }
    } catch (e) {
      debugPrint('Failed to parse campaign_data: $e');
      return; // 如果解析失败，直接返回
    }

    try {
      // 第一次请求获取照片列表
      final response1 =
          await BaseRequest().toGet('/campaign/zone/$reference/photos');

      if (response1 != null &&
          response1.data is List &&
          response1.statusCode == 200) {
        // 清空 swiperList 以避免重复数据
        swiperList.clear();

        // 从第一个请求中提取 reference 列表，并转换为 List<String>
        List<dynamic> photoReferences = response1.data as List<dynamic>;

        // 打印第一次请求的 DTO
        print('First Request DTO: $photoReferences');

        // 从第一个请求中提取 reference 列表，并转换为 List<String>
        List<String> referenceList = (response1.data as List<dynamic>)
            .map((item) => item['photo'] as String)
            .toList();
        // 组合 reference 列表并进行第二次请求
        for (String photoReference in referenceList) {
          print("发起请求");
          final response2 =
              await BaseRequest().toGet('/misc/extern/asset/$photoReference');

          if (response2 != null && response2.data is Uint8List) {
            setState(() {
              swiperList.add(response2.data); // 将图片数据流添加到 swiperList 中
            });
          } else {
            final defaultImage =
                await _loadDefaultImage('assets/images/404.jpg');
            setState(() {
              swiperList.add(defaultImage);
            });
          }
        }
      } else {
        ToastUtil.showBottomToast("系统错误");
        debugPrint('Response1 does not contain a valid list of photos.');
      }
    } catch (e) {
      debugPrint('Failed to fetch campaign photos: $e');
    }
  }

  Future<Uint8List> _loadDefaultImage(String imagePath) async {
    final ByteData bytes = await DefaultAssetBundle.of(context).load(imagePath);
    return bytes.buffer.asUint8List();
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
        reference = campaign['reference'] ?? '';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex, // 使用 IndexedStack 以保持子组件状态
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // 使子组件左对齐
              children: [
                buildHeaderBackgroundWidget(),
                buildFunctionalAreaWidget(),
                buildMapWidget(),
                buildProductTable(),
              ],
            ),
          ),
          ProductCatalogView(),
          MessagesView(),
          MyPageView(),
          // 根据你的实际需求添加更多页面
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }

  Widget buildHeaderBackgroundWidget() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xffFFEA7D),
            const Color(0xffFFEA7D).withAlpha(0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              child: ListTile(
                leading: const Icon(Icons.location_on_sharp,
                    color: Color(0xffE12323)),
                title: Text(address1, style: TextStyle(fontSize: 18.sp)),
                subtitle: Text(address2,
                    style: const TextStyle(color: Color(0xff252525))),
                onTap: () {},
              ),
            ),
            // Container(
            //   height: 127.w,
            //   margin: EdgeInsets.only(top: 10.w),
            //   alignment: Alignment.center,
            //   clipBehavior: Clip.antiAlias,
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(8.w),
            //     color: Colors.white,
            //   ),
              // child: Stack(
              //   alignment: Alignment.center,
              //   children: [
              //     Positioned.fill(
              //       child: Swiper.children(
              //         controller: sc,
              //         autoplay: true,
              //         onIndexChanged: (i) =>
              //             setState(() => currSwiperIndex = i),
              //         children: swiperList.map((imageData) {
              //           // 根据类型判断并选择适合的加载方式
              //           return imageData is Uint8List
              //               ? Image.memory(
              //                   imageData,
              //                   fit: BoxFit.cover,
              //                   width: double.infinity,
              //                   height: 127.w,
              //                   errorBuilder: (context, error, stackTrace) {
              //                     return Image.asset(
              //                       'assets/images/404.jpg',
              //                       fit: BoxFit.cover,
              //                       width: double.infinity,
              //                       height: 127.w,
              //                     );
              //                   },
              //                 )
              //               : FadeInImage.assetNetwork(
              //                   placeholder: 'assets/images/404.jpg',
              //                   image: imageData,
              //                   fit: BoxFit.cover,
              //                   width: double.infinity,
              //                   height: 127.w,
              //                   imageErrorBuilder:
              //                       (context, error, stackTrace) {
              //                     return Image.asset(
              //                       'assets/images/404.jpg',
              //                       fit: BoxFit.cover,
              //                       width: double.infinity,
              //                       height: 127.w,
              //                     );
              //                   },
              //                 );
              //         }).toList(),
              //       ),
              //     ),
              //     Positioned(
              //       bottom: 12.w,
              //       left: 0,
              //       right: 0,
              //       child: Row(
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: List.generate(swiperList.length, (index) {
              //           return Container(
              //             margin: EdgeInsets.symmetric(horizontal: 3.w),
              //             width: index == currSwiperIndex ? 16.w : 6.w,
              //             height: 4.w,
              //             decoration: BoxDecoration(
              //               color: index == currSwiperIndex
              //                   ? Colors.black
              //                   : const Color(0xff808080),
              //               borderRadius: BorderRadius.circular(13.w),
              //             ),
              //           );
              //         }),
              //       ),
              //     ),
              //   ],
              // ),
            // ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.w),
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 9.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.w),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications, color: Color(0xffFFE351)),
                  Container(
                      margin: EdgeInsets.only(left: 9.w),
                      child: Text(S.current.Clock_in_tips_no)),
                  const Spacer(),
                  Text(S.current.More_notifications,
                      style: const TextStyle(color: Color(0xff8E919F))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFunctionalAreaWidget() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.only(top: 16.w, bottom: 11.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6.w),
      ),
      child: Row(
        children: functionalAreaList.asMap().entries.map((i) {
          return Expanded(
            child: GestureDetector(
              onTap: () => functionalAreaOnTap(i),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    color: const Color(0xffFFFCEC),
                    child:
                        Image.asset(i.value.image, width: 55.w, height: 55.w),
                  ),
                  Text(i.value.label),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildMapWidget() {
    return Container(
      margin: EdgeInsets.only(top: 12.w, left: 16.w, right: 16.w),
      height: 139.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.w),
        color: Colors.white,
      ),
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _mapCenter ?? LatLng(0, 0), // 初始值可能为 (0,0)
              initialZoom: _zoomLevel,
            ),
            mapController: _mapController,
            children: [
              TileLayer(
                urlTemplate: "https://mt3.google.com/vt/v=w2.97&z={z}&x={x}&y={y}", // "https://tile.openstreetmap.org/hot/{z}/{x}/{y}.png",
                userAgentPackageName: "com.topservicesmarketing.erp",
                // subdomains: ['a', 'b', 'c'],
              ),
              if (_mapCenter != null) CircleLayer(
                circles: [
                  CircleMarker(
                    point: _mapCenter!,
                    color: Colors.red,
                    radius: 6,
                    useRadiusInMeter: false,
                    borderStrokeWidth: 0,
                    borderColor: Colors.red,
                  ),
                  // Marker(
                  //   point: _mapCenter!,
                  //   width: 30,
                  //   height: 30,
                  //   child: (context) => const Icon(
                  //     Icons.location_pin,
                  //     size: 30,
                  //     color: Colors.red,
                  //   ),
                  // ),
                ],
              ),
              // RichAttributionWidget( // Include a stylish prebuilt attribution widget that meets all requirments
              //   attributions: [
              //     TextSourceAttribution(
              //       'OpenStreetMap contributors',
              //       onTap: () => launchUrl(Uri.parse('https://openstreetmap.org/copyright')),
              //     ),
              //   ],
              // ),
            ],
          ),
          // 放大、缩小、回到当前位置的按钮
          Positioned(
            right: 10.w,
            bottom: 10.w,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: () {
                    setState(() {
                      _zoomLevel += 1;
                      _mapController.move(_mapCenter!, _zoomLevel);
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: () {
                    setState(() {
                      _zoomLevel -= 1;
                      _mapController.move(_mapCenter!, _zoomLevel);
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.my_location),
                  onPressed: () async {
                    await _getCurrentLocation();
                    if (_mapCenter != null) {
                      setState(() {
                        _mapController.move(_mapCenter!, _zoomLevel);
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProductTable() {
    return Container(
      color: Colors.white,
      padding:
          EdgeInsets.only(left: 15.w, right: 15.w, top: 24.w, bottom: 20.w),
      margin: EdgeInsets.only(top: 16.w),
      child: Column(
        children: [
          Row(
            children: List.generate(
              tableList.length,
              (index) {
                return GestureDetector(
                  onTap: () => selectProductTab(index),
                  child: Container(
                    width: 80.w,
                    height: 25.w,
                    // color: Colors.red,
                    margin: EdgeInsets.only(right: 10.w),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (tableList[index].isSelected)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 8.w,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xffFFE351),
                                    const Color(0xffFFE351).withAlpha(0),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(50.w),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: Center(
                            child: Text(
                              tableList[index].label,
                              style: TextStyle(
                                fontSize:
                                    tableList[index].isSelected ? 18.sp : 16.sp,
                                fontWeight: FontWeight.bold,
                                color: tableList[index].isSelected
                                    ? Colors.black
                                    : const Color(0xff8E919F),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          buildProductListWidget(),
        ],
      ),
    );
  }

  Widget buildProductListWidget() {
    return Container(
      margin: EdgeInsets.only(top: 20.w),
      child: Column(
        children: List.generate(productList.length, (index) {
          final product = productList[index]; // 获取当前产品
          return GestureDetector(
            onTap: () => (), // 点击时查看产品详细信息
            child: Container(
              margin: EdgeInsets.only(bottom: 12.w),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xffFAFAFA),
                borderRadius: BorderRadius.circular(6.w),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(right: 12.w),
                    child: product.photoData != null
                        ? Image.memory(
                            product.photoData!,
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
                            '/misc/extern/asset/${product.photo}', // 使用网络图片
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name, // 动态显示产品名称
                          style: const TextStyle(color: Color(0xff444650)),
                        ),
                        SizedBox(height: 28.w),
                        Row(
                          children: [
                            Text(
                              "\$${product.price.toStringAsFixed(2)}", // 动态显示价格
                              style: TextStyle(
                                color: const Color(0xff444650),
                                fontWeight: FontWeight.w500,
                                fontSize: 14.sp,
                              ),
                            ),
                            const Spacer(),
                            /*const Icon(Icons.add_circle_sharp,
                              color: Color(0xffFFE351)),*/
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  selectProductTab(int index) {
    for (var i in tableList) {
      i.isSelected = false;
    }
    tableList[index].isSelected = true;

    //todo selectProductTab
    setState(() {});
  }

  functionalAreaOnTap(MapEntry<int, FunctionalItem> i) {
    if (i.key == 0) {
      Navigator.pushNamed(context, ClockInView.routeName);
    } else if (i.key == 1) {
      //Navigator.pushNamed(context, SalesProductListView.routeName);
      Navigator.pushNamed(context, UploadGoodsView.routeName);
    } else if (i.key == 2) {
      Navigator.pushNamed(context, TakeStockView.routeName);
    }
  }

  product(int index) {
    Navigator.pushNamed(context, SalesProductListView.routeName);
  }
}

class FunctionalItem {
  String image;
  String label;

  FunctionalItem({this.image = "", this.label = ""});
}

class TableItem {
  String label;
  bool isSelected;

  TableItem({this.label = "", this.isSelected = false});
}
