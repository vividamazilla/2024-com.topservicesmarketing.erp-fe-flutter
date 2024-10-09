import 'package:tsm/tools.dart';
import 'package:tsm/views/statistics/gift_inventory_view.dart';
import 'package:tsm/views/statistics/product_take_stock_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';

class TakeStockView extends StatefulWidget {
  static const String routeName = "TakeStockView";

  const TakeStockView({super.key});

  @override
  State<TakeStockView> createState() => _TakeStockViewState();
}

class _TakeStockViewState extends State<TakeStockView> {
  String address = '山姆超市 B區';
  String salesman = 'KazKaz';
  String date = '2024-03-14';
  String saleTotal = '\$998.0';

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
    return Container(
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
    );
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
    );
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
