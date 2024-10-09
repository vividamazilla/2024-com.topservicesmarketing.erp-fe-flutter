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

class _StatisticsViewState extends State<StatisticsView> {
  bool todayNoStatistics = true;
  String address = '山姆超市 B區';
  String salesman = 'KazKaz';
  String date = '2024-03-14';
  String saleTotal = '\$998.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildCalendarWidget(),
            todayNoStatistics ? buildNoStatistics() : buildStatistics(),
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
    Navigator.pushNamed(context, TakeStockView.routeName);
  }

  productTakeStock() {
    Navigator.pushNamed(context, ProductTakeStockView.routeName);
  }

  giveaway() {
    Navigator.pushNamed(context, GiftInventoryView.routeName);
  }

  tasteCheck() {
    Navigator.pushNamed(context, TasteCheckView.routeName);
  }
}
