import 'package:tsm/tools.dart';
import 'package:tsm/widgets/painters/point_line_painter.dart';

class ClockRecordView extends StatefulWidget {
  static const String routeName = "ClockRecordView";

  const ClockRecordView({super.key});

  @override
  State<ClockRecordView> createState() => _ClockRecordViewState();
}

class _ClockRecordViewState extends State<ClockRecordView> {
  List<ClockDetailModel> details = [
    ClockDetailModel(
        label: "上班  09:25", address: "广州市黄埔大道东美林Live天美林Live天地山姆超市B區"),
    ClockDetailModel(
        label: "下班  06:10", address: "广州市黄埔大道东美林Live天美林Live天地山姆超市B區"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(S.current.Clock_record,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cdp,
            Container(
              alignment: Alignment.centerLeft,
              margin: EdgeInsets.only(left: 16.w, right: 16.w, top: 15.w),
              padding: EdgeInsets.only(
                  left: 15.w, top: 19.w, right: 15.w, bottom: 25.w),
              decoration: BoxDecoration(
                  color: const Color(0xffF9F9F9),
                  borderRadius: BorderRadius.circular(8.w)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: S.current.Clock_record_detail,
                      style: TextStyle(
                          fontSize: 16.sp, color: const Color(0xff2A2A2A)),
                      children: [
                        TextSpan(
                            text: "（共2條紀錄）",
                            style: TextStyle(
                                color: const Color(0xff757171),
                                fontSize: 12.sp)),
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 24.w),
                    child: Column(
                      children: List.generate(
                        details.length,
                        (index) {
                          return Container(
                            margin: EdgeInsets.only(
                                bottom: index != details.length - 1 ? 41.w : 0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomPaint(
                                  painter: PointLinePainter(
                                      isTop: index == 0 ? true : false),
                                  child: Icon(Icons.circle,
                                      size: 12.w,
                                      color: const Color(0xffD9D9D9)),
                                ),
                                Container(
                                  margin: EdgeInsets.only(left: 10.w),
                                  constraints: BoxConstraints(maxWidth: 280.w),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        details[index].label,
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            color: const Color(0xff2A2A2A)),
                                      ),
                                      Text(
                                        details[index].address,
                                        style: const TextStyle(
                                            color: Color(0xff8F8F8F)),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  CalendarDatePicker cdp = CalendarDatePicker(
    currentDate: DateTime.now(),
    initialDate: DateTime.now(),
    firstDate: DateTime.now().subtract(Duration(days: 30)),
    lastDate: DateTime.now().add(Duration(days: 30)),
    onDateChanged: (v) {
      debugPrint("v---------------------->${v}");
    },
    selectableDayPredicate: (DateTime v) {
      return true;
    },
    onDisplayedMonthChanged: (d) {
      debugPrint("d---------------------->${d}");
    },
  );
}

class ClockDetailModel {
  String label;
  String address;

  ClockDetailModel({this.label = "", this.address = ""});
}
