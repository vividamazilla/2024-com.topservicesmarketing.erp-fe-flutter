import 'package:card_swiper/card_swiper.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/clock_in/clock_in_view.dart';
import 'package:tsm/views/sales_product/sales_product_list_view.dart';
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import 'package:tsm/views/statistics/statistics_view.dart';

import '../utils/http/base_request.dart';

class HomeView extends StatefulWidget {
  static const String routeName = "HomeView";

  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String address1 = "山姆超市 B區";
  String address2 = "广州市黄埔大道东美林Live天地";
  List swiperList = [];
  SwiperController sc = SwiperController();
  List<FunctionalItem> functionalAreaList = [
    FunctionalItem(image: Assets.iconsLocationFilled, label: S.current.Clock_in),
    FunctionalItem(image: Assets.iconsArrowBigUpLinesFilled, label: S.current.Upload),
    FunctionalItem(image: Assets.iconsCalculatorFilled, label: S.current.Statistics),
  ];
  List<TableItem> tableList = [
    TableItem(label: S.current.New_product_launch, isSelected: true),
    TableItem(label: S.current.Best_selling_products),
    TableItem(label: S.current.Recommended_products),
  ];
  int currSwiperIndex = 0;
  @override
  void initState() {
    super.initState();
    fetchCampaignPhotos(); // 初始化时获取图片
  }

  Future<void> fetchCampaignPhotos() async {
    try {
      final response = await BaseRequest().toGet('/campaign/zone/{reference}/photos');
      if (response != null && response.data is List) {
        setState(() {
          swiperList = (response.data as List).map((item) => item['url']).toList(); // 假设每个图片项都有一个 'url' 字段
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch campaign photos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeaderBackgroundWidget(),
            buildFunctionalAreaWidget(),
            buildMapWidget(),
            buildProductTable(),
          ],
        ),
      ),
    );
  }

  Widget buildHeaderBackgroundWidget() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      alignment: Alignment.centerLeft,
      // height: 330.w,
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
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              child: ListTile(
                leading: const Icon(Icons.location_on_sharp, color: Color(0xffE12323)),
                title: Text(address1, style: TextStyle(fontSize: 18.sp)),
                subtitle: Text(address2, style: const TextStyle(color: Color(0xff252525))),
                onTap: () {},
              ),
            ),
            Container(
              height: 127.w,
              margin: EdgeInsets.only(top: 10.w),
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.w),
                color: Colors.white,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Swiper.children(
                      controller: sc,
                      autoplay: true,
                      onIndexChanged: (i) => setState(() => sc.index = i),
                      children: swiperList.map((url) {
                        return Image.network(
                          url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 127.w,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(child: CircularProgressIndicator());
                          },
                          errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
                        );
                      }).toList(),
                    ),
                  ),
                  Positioned(
                    bottom: 12.w,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(swiperList.length, (index) {
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 3.w),
                          width: index == currSwiperIndex ? 16.w : 6.w,
                          height: 4.w,
                          decoration: BoxDecoration(
                            color: index == currSwiperIndex ? Colors.black : const Color(0xff808080),
                            borderRadius: BorderRadius.circular(13.w),
                          ),
                        );
                      }),
                    ),
                  )
                ],
              ),
            ),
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
                  Container(margin: EdgeInsets.only(left: 9.w), child: Text(S.current.Clock_in_tips_no)),
                  const Spacer(),
                  Text(S.current.More_notifications, style: const TextStyle(color: Color(0xff8E919F)))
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
                    child: Image.asset(i.value.image, width: 55.w, height: 55.w),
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
    );
  }

  Widget buildProductTable() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 24.w, bottom: 20.w),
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
                                fontSize: tableList[index].isSelected ? 18.sp : 16.sp,
                                fontWeight: FontWeight.bold,
                                color: tableList[index].isSelected ? Colors.black : const Color(0xff8E919F),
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
        children: List.generate(50, (index) {
          //todo product detail
          return GestureDetector(
            onTap: () => product(index),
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
                    child: Image.asset(Assets.images404, width: 88.w, height: 94.w),
                  ),
                  Expanded(
                    child: Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "瑞士莲软心白巧克力分享装分享装200g",
                            style: const TextStyle(color: Color(0xff444650)),
                          ),
                          SizedBox(height: 28.w),
                          Row(
                            children: [
                              Text(
                                "\$$index",
                                style: TextStyle(
                                    color: const Color(0xff444650), fontWeight: FontWeight.w500, fontSize: 14.sp),
                              ),
                              const Spacer(),
                              const Icon(Icons.add_circle_sharp, color: Color(0xffFFE351))
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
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
      Navigator.pushNamed(context, UploadGoodsView.routeName);
    } else if (i.key == 2) {
      Navigator.pushNamed(context, StatisticsView.routeName);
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
