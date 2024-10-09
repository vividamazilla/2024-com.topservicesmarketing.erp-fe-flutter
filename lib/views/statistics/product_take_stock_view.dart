import 'package:tsm/tools.dart';

class ProductTakeStockView extends StatefulWidget {
  static const String routeName = "ProductTakeStockView";

  const ProductTakeStockView({super.key});

  @override
  State<ProductTakeStockView> createState() => _ProductTakeStockViewState();
}

class _ProductTakeStockViewState extends State<ProductTakeStockView> {
  List<ProductTakeStockModel> list = [
    ProductTakeStockModel(),
    ProductTakeStockModel(),
    ProductTakeStockModel(),
    ProductTakeStockModel(),
  ];
  String saleTotal = '\$998.00';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Product_Take_stock,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                TextEditingController tc1 = TextEditingController();
                TextEditingController tc2 = TextEditingController();
                TextEditingController tc3 = TextEditingController();
                tc1.text = list[index].price.toString();
                tc2.text = list[index].count.toString();
                tc3.text = list[index].total.toString();
                return Container(
                  margin: EdgeInsets.only(
                      left: 16.w, top: 16.w, bottom: 12.w, right: 16.w),
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                      color: const Color(0xffF5F5F5),
                      borderRadius: BorderRadius.circular(8.w)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Image.asset(list[index].img,
                              width: 66.w, height: 66.w),
                          Container(
                            margin: EdgeInsets.only(left: 16.w),
                            constraints: BoxConstraints(maxWidth: 220.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  list[index].name,
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: const Color(0xff444650)),
                                ),
                                SizedBox(height: 9.w),
                                Text(
                                  list[index].number,
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: const Color(0xff444650)),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 22.w),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(S.current.Selling_price),
                                  Container(
                                    margin: EdgeInsets.only(top: 6.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4.w),
                                    ),
                                    child: TextField(
                                      textAlign: TextAlign.center,
                                      controller: tc1,
                                      decoration: InputDecoration(
                                          border: InputBorder.none),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp("[0-9.]")), //数字包括小数
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 20.w),
                                child: Column(
                                  children: [
                                    Text(S.current.Selling_price),
                                    Container(
                                      margin: EdgeInsets.only(top: 6.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(4.w),
                                      ),
                                      child: TextField(
                                        controller: tc2,
                                        textAlign: TextAlign.center,
                                        decoration: InputDecoration(
                                            border: InputBorder.none),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                              RegExp("[0-9.]")), //数字包括小数
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(S.current.Selling_price),
                                  Container(
                                    margin: EdgeInsets.only(top: 6.w),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4.w),
                                    ),
                                    child: TextField(
                                      textAlign: TextAlign.center,
                                      controller: tc3,
                                      decoration: const InputDecoration(
                                          border: InputBorder.none),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp("[0-9.]")), //数字包括小数
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.only(
                left: 36.w, right: 29.w, top: 19.w, bottom: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.current.SaleTotal,
                  style: TextStyle(
                      fontSize: 18.sp, color: const Color(0xff5E5E5E)),
                ),
                Text(
                  saleTotal,
                  style:
                      TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            width: MediaQuery.of(context).size.width,
            child: TextButton(
              onPressed: () => submit(),
              child: Text(S.current.Submit),
            ),
          ),
        ],
      ),
    );
  }

  submit() {}
}

class ProductTakeStockModel {
  String name;
  String img;
  String number;
  double price;
  int count;
  double total;

  ProductTakeStockModel({
    this.name = "瑞士莲软心白巧克力分享装200g",
    this.img = Assets.images404,
    this.number = "447127",
    this.count = 2,
    this.price = 78.00,
    this.total = 156.00,
  });
}
