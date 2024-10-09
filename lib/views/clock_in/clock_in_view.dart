import 'package:tsm/tools.dart';
import 'package:tsm/views/clock_in/clock_record_view.dart';
import 'package:tsm/views/clock_in/photos_clock_in_view.dart';

class ClockInView extends StatefulWidget {
  static const String routeName = "ClockInView";

  const ClockInView({super.key});

  @override
  State<ClockInView> createState() => _ClockInViewState();
}

class _ClockInViewState extends State<ClockInView> {
  String clockInTime = "上班時間 3:00 PM - 10:00 PM";
  String targetAddress = "行銷地址 山姆超市B區";
  List<ClockInItem> clockList = [
    ClockInItem(label: "上班 3:00PM", isComplete: true),
    ClockInItem(label: "下班 10:00PM"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xffFFEA7D),
        title: Text(
          S.current.Clock_in,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeaderWidget(),
            buildContent(),
            buildMapWidget(),
            Container(
              margin: EdgeInsets.only(
                  left: 16.w, right: 16.w, top: 30.w, bottom: 21.w),
              width: double.infinity,
              child: TextButton(
                onPressed: () => checkRecord(),
                child: Text(S.current.Check_the_clock_record),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildHeaderWidget() {
    return Container(
      color: const Color(0xffFFEA7D),
      padding: EdgeInsets.only(bottom: 10.w),
      child: ListTile(
        leading: Container(
          height: 50.w,
          width: 50.w,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: Image.asset(Assets.images404, fit: BoxFit.cover),
        ),
        title: Text(
          "KazKaz",
          style: TextStyle(fontSize: 18.w, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          "员工編號 000001",
          style: const TextStyle(color: Color(0xff626B74)),
        ),
      ),
    );
  }

  Widget buildContent() {
    return Container(
      margin: EdgeInsets.only(top: 18.w),
      padding: EdgeInsets.only(left: 16.w, right: 16.w),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.access_time_outlined,
                  color: const Color(0xffFFE351), size: 16.w),
              SizedBox(width: 4.w),
              Text(clockInTime,
                  style: const TextStyle(color: Color(0xff626B74))),
            ],
          ),
          Container(
            alignment: Alignment.center,
            margin: EdgeInsets.only(top: 10.w, bottom: 31.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.location_on_outlined,
                    color: const Color(0xffFFE351), size: 16.w),
                SizedBox(width: 4.w),
                Text(targetAddress,
                    style: const TextStyle(color: Color(0xff626B74))),
              ],
            ),
          ),
          Row(
            children: List.generate(clockList.length, (index) {
              return Expanded(
                child: Container(
                  padding: EdgeInsets.only(top: 16.w, bottom: 16.w, left: 16.w),
                  margin: EdgeInsets.only(
                      right: index == 0 ? 7.5.w : 0,
                      left: index == 1 ? 7.5.w : 0),
                  decoration: BoxDecoration(
                    color: !clockList[index].isComplete
                        ? const Color(0xffF8F8F8)
                        : null,
                    gradient: clockList[index].isComplete
                        ? const LinearGradient(
                            colors: [Color(0xfffcebbd), Color(0xffFFFFFF)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.1, 0.5],
                          )
                        : null,
                    border: Border.all(
                      color: clockList[index].isComplete
                          ? const Color(0xffFFEA7D)
                          : const Color(0xffEFEFEF),
                    ),
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(clockList[index].label),
                      Row(
                        children: [
                          Icon(
                            clockList[index].isComplete
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: clockList[index].isComplete
                                ? const Color(0xffFFE351)
                                : const Color(0xffDEDEDE),
                            size: 16.w,
                          ),
                          SizedBox(height: 8.w),
                          Text(
                            clockList[index].isComplete
                                ? "2:58PM${S.current.Clock_in}"
                                : S.current.Not_clocking_in,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            }),
          ),
          GestureDetector(
            onTap: () => clockIn(),
            child: Container(
              margin: EdgeInsets.only(top: 43.w),
              width: 188.w,
              height: 188.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                    colors: [Color(0xffFFF3B2), Color(0xffFFD951)],
                    stops: [0.4, 1]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("上班打卡",
                      style: TextStyle(
                          fontSize: 28.sp, fontWeight: FontWeight.w600)),
                  Text("02:58:00", style: TextStyle(fontSize: 16.sp)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMapWidget() {
    return Container(
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.only(top: 27.w, bottom: 27.w),
            child: Text(S.current.Clock_in_tips), //todo isAddress confirm
          ),
          //todo Map
          Container(
            margin: EdgeInsets.only(top: 12.w, left: 15.w, right: 15.w),
            height: 139.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6.w),
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  checkRecord() {
    Navigator.pushNamed(context, ClockRecordView.routeName);
  }

  clockIn() {
    Navigator.pushNamed(context, PhotosClockInView.routeName);
  }
}

class ClockInItem {
  String label;
  bool isComplete;

  ClockInItem({this.label = "", this.isComplete = false});
}
