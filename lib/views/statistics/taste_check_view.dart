import 'package:tsm/tools.dart';

class TasteCheckView extends StatefulWidget {
  static const String routeName = "TasteCheckView";

  const TasteCheckView({super.key});

  @override
  State<TasteCheckView> createState() => _TasteCheckViewState();
}

class _TasteCheckViewState extends State<TasteCheckView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          S.current.Taste_test,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Container(
                  margin: EdgeInsets.all(16.w),
                  padding:
                      EdgeInsets.symmetric(horizontal: 17.w, vertical: 10.w),
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F5F5),
                    borderRadius: BorderRadius.circular(8.w),
                  ),
                  child: Row(
                    children: [
                      Text(S.current.Taste_check_tips),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: S.current.Please_enter,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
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
