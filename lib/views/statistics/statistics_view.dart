import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/statistics/product_take_stock_view.dart';
import 'package:tsm/views/statistics/take_stock_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';

import 'gift_inventory_view.dart';

class StatisticsView extends StatefulWidget {
  static const String routeName = "StatisticsView";

  const StatisticsView({super.key});

  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<StatisticsView>
    with WidgetsBindingObserver {
  bool todayNoStatistics = true;
  String address = '山姆超市 B區';
  String salesman = 'KazKaz';
  String date = '2024-03-14';
  String saleTotal = '\$998.0';

  @override
  void initState() {
    super.initState();
    loadProductQuantities(); // 初始加载数据
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 确保每次返回到该页面时刷新数据
      loadProductQuantities();
    }
  }

  Future<void> loadProductQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    String? productDataJson = prefs.getString('product_data');
    String? saleTotalJson = prefs.getString('sale_total'); // 加载总销售额

    debugPrint('Loaded product data JSON: $productDataJson'); // 调试信息

    // 加载总销售额
    if (saleTotalJson != null) {
      saleTotal = '\$${saleTotalJson}'; // 更新总销售额的显示
      debugPrint('Loaded sale total: $saleTotal'); // 调试信息
    } else {
      debugPrint('No sale total found in SharedPreferences.');
    }

    setState(() {}); // 刷新界面
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await loadProductQuantities(); // 每次返回时刷新数据
        return true;
      },
      child: Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: Column(
            children: [
              buildCalendarWidget(),
              todayNoStatistics ? buildNoStatistics() : buildStatistics(),
            ],
          ),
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

  Widget buildNoStatistics() {
    return Container(
      child: Column(
        children: [
          Text(
            S.current.TodayNoStatistics,
            style: const TextStyle(color: Color(0xff7F7F7F)),
          ),
          Container(
            margin: EdgeInsets.only(top: 7.w),
            child: TextButton(
              style: TextButton.styleFrom(
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(vertical: 14.w, horizontal: 47.w),
                backgroundColor: const Color(0xffD9D9D9),
              ),
              onPressed: () => takeStock(),
              child:
                  Text(S.current.Take_stock, style: TextStyle(fontSize: 18.sp)),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatistics() {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 30.w),
          child: Column(
            children: [
              ListTile(
                leading: Text(S.current.Address),
                trailing: Text(address),
              ),
              ListTile(
                leading: Text(S.current.Salesman),
                trailing: Text(salesman),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          child: Theme(
            data: ThemeData(
              listTileTheme: ListTileThemeData(
                titleTextStyle: TextStyle(fontSize: 18.sp, color: Colors.black),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.w),
                leadingAndTrailingTextStyle:
                    TextStyle(fontSize: 16.sp, color: const Color(0xff7A7A7A)),
              ),
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: const Color(0xffF7F7F7),
                      borderRadius: BorderRadius.circular(8.w)),
                  child: ListTile(
                    onTap: () => productTakeStock(),
                    title: Text(S.current.Product_Take_stock),
                    subtitle: Text("${S.current.SaleTotal}:$saleTotal"),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 12.w),
                  decoration: BoxDecoration(
                      color: const Color(0xffF7F7F7),
                      borderRadius: BorderRadius.circular(8.w)),
                  child: ListTile(
                    onTap: () => giveaway(),
                    title: Text(S.current.Giveaway2),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                      color: const Color(0xffF7F7F7),
                      borderRadius: BorderRadius.circular(8.w)),
                  child: ListTile(
                    onTap: () => tasteCheck(),
                    title: Text(S.current.Taste_test),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  takeStock() {
    Navigator.pushNamed(context, TakeStockView.routeName).then((_) {
      // 当返回到当前页面时刷新数据
      _refreshData();
    });
    ;
  }

  productTakeStock() {
    Navigator.pushNamed(context, ProductTakeStockView.routeName).then((_) {
      // 当返回到当前页面时刷新数据
      _refreshData();
    });
    ;
  }

  giveaway() {
    Navigator.pushNamed(context, GiftInventoryView.routeName)
        .then((_) => loadProductQuantities());
  }

  tasteCheck() {
    Navigator.pushNamed(context, TasteCheckView.routeName)
        .then((_) => loadProductQuantities());
  }

  void _refreshData() {
    loadProductQuantities();
  }
}
