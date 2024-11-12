import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class SalesProductListView extends StatefulWidget {
  static const String routeName = "SalesProductListView";

  const SalesProductListView({super.key});

  @override
  State<SalesProductListView> createState() => _SalesProductListViewState();
}

class _SalesProductListViewState extends State<SalesProductListView> {
  List<SaleProductModel> list = [];

  @override
  void initState() {
    super.initState();
    fetchGetSalesProductList();
  }

  Future<void> fetchGetSalesProductList() async {
    final prefs = await SharedPreferences.getInstance();
    String reference = '';

    // 获取存储的 JSON 字符串
    String? campaignZoneJson = prefs.getString('campaignZone_data');

    // 检查并解析 JSON 字符串为 Map
    Map<String, dynamic>? campaignZone = campaignZoneJson != null
        ? jsonDecode(campaignZoneJson) as Map<String, dynamic>
        : null;
    reference = campaignZone?['reference'] ?? '';

    final response = await BaseRequest().toGet('/campaign/${reference}/gifts');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final List<dynamic> data = response.data;

      setState(() {
        // 将返回的数据转换为 SaleProductModel 对象
        list = data.map((item) => SaleProductModel.fromJson(item)).toList();
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        list = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Sales_Product_List,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            onPressed: () => uploadGoods(),
            icon: const Icon(Icons.add_circle_outline),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildCalendarWidget(),
            buildProductListWidget(),
            buildUploadBtn(),
          ],
        ),
      ),
    );
  }

  Widget buildCalendarWidget() {
    return CalendarDatePicker(
      currentDate: DateTime.now(),
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now().add(Duration(days: 30)),
      onDateChanged: (v) {
        debugPrint("v---------------------->${v}");
      },
    );
  }

  Widget buildProductListWidget() {
    return Column(
      children: List.generate(
        list.length,
        (index) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xffF5F5F5),
              borderRadius: BorderRadius.circular(8.w),
            ),
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 16.w,
              bottom: 12.w,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      list[index].img.isNotEmpty
                          ? list[index].img
                          : 'assets/images/404.jpg',
                      width: 87.w,
                      height: 87.w,
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 17.w),
                      constraints: BoxConstraints(maxWidth: 200.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            list[index].name,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: const Color(0xff444650),
                            ),
                          ),
                          SizedBox(height: 10.w),
                          Text(
                            list[index].number,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: const Color(0xff444650),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  margin: EdgeInsets.only(top: 12.w, bottom: 5.w),
                  child: const Divider(color: Color(0xffD9D9D9)),
                ),
                Container(
                  margin: EdgeInsets.only(bottom: 11.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        S.current.Count,
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                      Text(
                        list[index].count.toString(),
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(bottom: 11.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        S.current.Amount,
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                      Text(
                        list[index].amount.toString(),
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(bottom: 11.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        S.current.Salesman,
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                      Text(
                        list[index].salesman,
                        style: const TextStyle(color: Color(0xff444650)),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      S.current.Order_date,
                      style: const TextStyle(color: Color(0xff444650)),
                    ),
                    Text(
                      list[index].orderDate,
                      style: const TextStyle(color: Color(0xff444650)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildUploadBtn() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 21.w),
      child: TextButton(
        onPressed: () {},
        child: Text(S.current.Upload),
      ),
    );
  }

  uploadGoods() {
    Navigator.pushNamed(context, UploadGoodsView.routeName);
  }
}

class SaleProductModel {
  String img;
  String name;
  String number;
  int count;
  double amount;
  String salesman;
  String orderDate;

  SaleProductModel({
    this.img = 'assets/images/404.jpg', // 默认图像
    this.name = "瑞士莲软心白巧克力分享装200g",
    this.amount = 0.0,
    this.number = "000001",
    this.count = 3,
    this.salesman = "Kaz",
    this.orderDate = "2024-03-14 13:00",
  });

  factory SaleProductModel.fromJson(Map<String, dynamic> json) {
    return SaleProductModel(
      img: json['photo'] ?? 'assets/images/404.jpg', // 从 JSON 中获取图像，若为空则使用默认图像
      name: json['name'] ?? '未知產品',
      number: json['number'] ?? '未編號',
      count: json['count'] ?? 0,
      amount: json['amount']?.toDouble() ?? 0.0,
      salesman: json['salesman'] ?? '未知銷售員',
      orderDate: json['orderDate'] ?? '未知日期',
    );
  }
}
