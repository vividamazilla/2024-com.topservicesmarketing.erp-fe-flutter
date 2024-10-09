import 'package:tsm/tools.dart';

class UploadGoodsView extends StatefulWidget {
  static const String routeName = "UploadGoodsView";

  const UploadGoodsView({super.key});

  @override
  State<UploadGoodsView> createState() => _UploadGoodsViewState();
}

class _UploadGoodsViewState extends State<UploadGoodsView> {
  String address = "山姆超市 B區";
  String salesman = "KazKaz";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          S.current.Upload_goods_for_sale,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(),
            buildProductDetail(),
            buildUploadPicWidget(),
            buildSubmitBtn(),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: 30.w, right: 34.w, bottom: 21.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.current.Address),
              Text(address),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.only(left: 30.w, right: 34.w, bottom: 21.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.current.Salesman),
              Text(salesman),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildProductDetail() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding:
          EdgeInsets.only(left: 14.w, right: 16.w, top: 19.w, bottom: 21.w),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: DefaultTextStyle(
        style: TextStyle(fontSize: 14.sp, color: const Color(0xff3F3F3F)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: EdgeInsets.only(bottom: 12.w),
              child: Text(
                S.current.Product_detail,
                style: TextStyle(
                    color: const Color(0xff3F3F3F),
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Sale_time),
                  Row(
                    children: [
                      Text(S.current.Please_select),
                      const Icon(Icons.keyboard_arrow_down)
                    ],
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Sale_product),
                  Row(
                    children: [
                      Text(S.current.Please_select),
                      const Icon(Icons.keyboard_arrow_down)
                    ],
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Retail_price),
                  Text(S.current.Please_fill_in),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Number_of_pieces),
                  Text(S.current.Please_fill_in),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Total_price),
                  Text(S.current.Please_fill_in),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Giveaway),
                  Row(
                    children: [
                      Text(S.current.Please_select),
                      const Icon(Icons.keyboard_arrow_down)
                    ],
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.5.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(S.current.Use_coupons),
                  Row(
                    children: [
                      Text(S.current.Please_select),
                      const Icon(Icons.keyboard_arrow_down)
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildUploadPicWidget() {
    return Container(
      padding:
          EdgeInsets.only(left: 14.w, top: 23.w, right: 14.w, bottom: 18.w),
      decoration: BoxDecoration(
        color: const Color(0xffF7F7F7),
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${S.current.Upload_pictures}${S.current.Upload_pic_tips}"),
          Container(
            margin: EdgeInsets.only(top: 14.w),
            child: Wrap(
              children: [
                Container(
                  width: 92.w,
                  height: 92.w,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.w)),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSubmitBtn() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 75.w, left: 16.w, right: 16.w),
      child: TextButton(
        onPressed: () {},
        child: Text(S.current.Submit),
      ),
    );
  }
}
