import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/statistics/gift_inventory_view.dart';
import 'package:tsm/views/statistics/product_take_stock_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';

import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class TakeStockView extends StatefulWidget {
  static const String routeName = "TakeStockView";

  const TakeStockView({super.key});

  @override
  State<TakeStockView> createState() => _TakeStockViewState();
}

class _TakeStockViewState extends State<TakeStockView>
    with WidgetsBindingObserver {
  String address = '';
  String salesman = '';
  String date = '';
  String saleTotal = '\$998.0';

  @override
  void initState() {
    super.initState();
    fetchStoredAddresses();
    fetchGetUser();
    setDate();
    loadProductQuantities();
  }

  void setDate() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd'); // 选择你想要的日期格式
    setState(() {
      date = formatter.format(now);
    });
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data; // 直接使用 data，而不是解码 JSON

      setState(() {
        salesman = data['name'] ?? '未知姓名';
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        salesman = '穫取失敗';
      });
    }
  }

  Future<void> fetchStoredAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // 获取存储的 JSON 字符串
      String? campaignJson =
          prefs.getString('campaign_data'); // 获取 campaign 的数据

      // 检查并解析 JSON 字符串为 Map
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;

      // 从解析后的对象中提取数据
      address = campaign?['name'] ?? "默認地址1"; // 提取 campaign 的 name
    });
  }

  Future<void> loadProductQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    String? saleTotalJson = prefs.getString('sale_total'); // 加载总销售额

    // 加载总销售额
    if (saleTotalJson != null) {
      saleTotal = '\$${saleTotalJson}'; // 更新总销售额的显示
      debugPrint('Loaded sale total: $saleTotal'); // 调试信息
    } else {
      debugPrint('No sale total found in SharedPreferences.');
      saleTotal = '\$0.00'; // 如果没有找到，设置为 0.00
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.current.Take_stock2,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeaderWidget(),
            buildOptionWidget(),
          ],
        ),
      ),
    );
  }

  Widget buildHeaderWidget() {
    return WillPopScope(
        onWillPop: () async {
          await loadProductQuantities(); // 每次返回时刷新数据
          return true;
        },
        child: Container(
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
              ListTile(
                leading: Text(S.current.Date),
                trailing: Text(date),
              ),
            ],
          ),
        ));
  }

  Widget buildOptionWidget() {
    return Container(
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
          ],
        ),
      ),
    );
  }

  productTakeStock() {
    Navigator.pushNamed(context, ProductTakeStockView.routeName).then((_) {
      // 当返回到当前页面时刷新数据
      _refreshData();
    });
  }

  giveaway() {
    Navigator.pushNamed(context, GiftInventoryView.routeName).then((_) {
      // 当返回到当前页面时刷新数据
      _refreshData();
    });
  }

  void _refreshData() {
    loadProductQuantities();
  }
}
