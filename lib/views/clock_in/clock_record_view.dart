import 'package:tsm/tools.dart';
import 'package:tsm/widgets/painters/point_line_painter.dart';
import 'package:intl/intl.dart'; // 格式化日期
import '../../utils/http/base_request.dart';
import '../../utils/toast_util.dart';

class ClockRecordView extends StatefulWidget {
  static const String routeName = "ClockRecordView";

  const ClockRecordView({super.key});

  @override
  State<ClockRecordView> createState() => _ClockRecordViewState();
}

class _ClockRecordViewState extends State<ClockRecordView> {
  String number = "0";
  DateTime selectedDate = DateTime.now(); // 存储选定日期
  List<ClockDetailModel> details = [];

  @override
  void initState() {
    super.initState();
    fetchGetClockRecord(); // 初始化时获取数据
  }

  Future<void> fetchGetClockRecord() async {
    // 获取选中日期的00:00和24:00的时间戳
    int from_timestamp =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day)
            .millisecondsSinceEpoch;
    int to_timestamp = DateTime(
            selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59)
        .millisecondsSinceEpoch;

    final response = await BaseRequest()
        .toGet('/staff/attendance/from/$from_timestamp/to/$to_timestamp');

    if (response != null &&
        response.statusCode == 200 &&
        response.data is List) {
      final List<dynamic> data = response.data;

      setState(() {
        number = data.length.toString();
        details = data.map((item) {
          final campaignZone = item['campaignZone'] as Map<String, dynamic>;
          final store = campaignZone['store'] as Map<String, dynamic>;
          String clockType = '';
          if (item['clockType'] == 'CLOCK_IN') {
            clockType = '上班打卡';
          } else if (item['clockType'] == 'LUNCH_BEFORE') {
            clockType = '飯前打卡';
          } else if (item['clockType'] == 'LUNCH_AFTER') {
            clockType = '飯後打卡';
          } else if (item['clockType'] == 'CLOCK_OUT') {
            clockType = '下班打卡';
          }
          final clockTime = DateFormat('HH:mm')
              .format(DateTime.fromMillisecondsSinceEpoch(item['made']));
          return ClockDetailModel(
            label: '$clockType  $clockTime',
            address: '${store['name']} - ${campaignZone['name']}',
            clock: item['clock'],
          );
        }).toList();

        // 按照 clock 时间戳进行排序
        details.sort((a, b) => a.clock.compareTo(b.clock));
      });
    } else {
      ToastUtil.showBottomToast("系统错误");
      setState(() {
        number = "0";
        details = [];
      });
    }
  }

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
            CalendarDatePicker(
              currentDate: DateTime.now(),
              initialDate: selectedDate,
              firstDate: DateTime.now().subtract(const Duration(days: 30)),
              lastDate: DateTime.now().add(const Duration(days: 30)),
              onDateChanged: (v) {
                setState(() {
                  selectedDate = v; // 更新选中的日期
                });
                fetchGetClockRecord(); // 每次更改日期后重新请求数据
              },
              selectableDayPredicate: (DateTime v) {
                return true;
              },
            ),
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
                            text: "（共$number條紀錄）",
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
}

class ClockDetailModel {
  String label;
  String address;
  int clock; // 新增字段，用于存储时间戳

  ClockDetailModel({this.label = "", this.address = "", this.clock = 0});
}
