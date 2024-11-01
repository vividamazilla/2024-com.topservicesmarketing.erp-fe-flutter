import 'dart:async'; // 添加 Timer 相关库
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart'; // 用于格式化时间
import 'package:latlong2/latlong.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/clock_in/clock_record_view.dart';
import 'package:tsm/views/clock_in/photos_clock_in_view.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 如果没有，可以添加这个包

import '../../utils/http/base_request.dart';

class ClockInView extends StatefulWidget {
  static const String routeName = "ClockInView";

  const ClockInView({super.key});

  @override
  State<ClockInView> createState() => _ClockInViewState();
}

class _ClockInViewState extends State<ClockInView> {
  String clockInTime = "上班時間 3:00 PM - 10:00 PM";
  String targetAddress = "行銷地址:";
  String userName = '加载中...';
  String userIdentifier = '加载中...';
  String dutyTimeFrom = '加载中...';
  String dutyTimeTil = '加载中...';
  String _currentTime = '加载中...'; // 实时时间显示
  Timer? _timer; // 定义计时器
  Position? _currentPosition;
  LatLng? _mapCenter;
  MapController _mapController = MapController(); // 添加 MapController
  double _zoomLevel = 16.0; // 添加缩放级别
  DateTime selectedDate = DateTime.now();
  // 初始化变量来存储时间
  String? clockTimeIN;
  String? clockTimeOut;

  List<ClockInItem> clockList = [
    ClockInItem(label: "上班 3:00PM", isComplete: true),
    ClockInItem(label: "下班 10:00PM"),
  ];

  @override
  void initState() {
    super.initState();
    fetchGetUser();
    fetchGetWorkTime();
    fetchStoredAddresses();
    _startClock(); // 开始时间更新
    fetchGetClockRecord();
    _getCurrentLocation();
    _initializeLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 检查位置服务是否启用
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('Location services are disabled.');
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('Location permissions are denied.');
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permissions are permanently denied.');
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // 获取当前位置
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _mapCenter = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      print('Error getting current position: $e');
      return Future.error(e);
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // 页面销毁时停止计时器
    super.dispose();
  }

  void _startClock() {
    _updateTime(); // 初始化时获取一次时间
    _timer =
        Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }

  void _updateTime() {
    final String formattedTime =
        DateFormat('HH:mm:ss').format(DateTime.now()); // 打印日志调试
    setState(() {
      _currentTime = formattedTime; // 每秒更新时间
    });
  }

  Future<void> fetchStoredAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      String? campaignJson = prefs.getString('campaign_data');
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;
      targetAddress = targetAddress + (campaign?['name'] ?? "默认地址1");
    });
  }

  Future<void> fetchGetUser() async {
    final response = await BaseRequest().toGet('/staff');

    if (response != null &&
        response.statusCode == 200 &&
        response.data != null) {
      final Map<String, dynamic> data = response.data;

      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '未知编号';

        // 获取并转换上班和下班时间
        dutyTimeFrom = data['dutyTimeFrom'] ?? '加载中...';
        dutyTimeTil = data['dutyTimeTil'] ?? '加载中...';

        // 将时间转换为更易读的格式
        clockInTime =
            "上班時間 ${_convertTimeFormat(dutyTimeFrom)} - ${_convertTimeFormat(dutyTimeTil)}";

        // 更新 clockList
        clockList = [
          ClockInItem(
              label: "上班 ${_convertTimeFormat(dutyTimeFrom)}",
              isComplete: true),
          ClockInItem(label: "下班 ${_convertTimeFormat(dutyTimeTil)}"),
        ];
      });
      print('clockList:$clockInTime');
    } else {
      setState(() {
        userName = '获取失败';
        userIdentifier = '获取失败';
      });
    }
  }

  Future<void> fetchGetWorkTime() async {
    final response2 = await BaseRequest().toGet('/staff/roster');

    if (response2 != null &&
        response2.statusCode == 200 &&
        response2.data != null) {
      final Map<String, dynamic> data2 = response2.data;

      setState(() {
        // 获取并转换上班和下班时间
        dutyTimeFrom = data2['dutyTimeFrom'] ?? '加载中...';
        dutyTimeTil = data2['dutyTimeTil'] ?? '加载中...';

        // 将时间转换为更易读的格式
        clockInTime =
            "上班時間 ${_convertTimeFormat(dutyTimeFrom)} - ${_convertTimeFormat(dutyTimeTil)}";

        // 更新 clockList
        clockList = [
          ClockInItem(label: "上班 ${_convertTimeFormat(dutyTimeFrom)}"),
          ClockInItem(label: "下班 ${_convertTimeFormat(dutyTimeTil)}"),
        ];
      });
      print('clockList:$clockInTime');
    } else {
      setState(() {
        dutyTimeFrom = '获取失败';
        dutyTimeTil = '获取失败';
      });
    }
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

      // 遍历数据并确定 clockIn 和 clockOut 的状态
      for (var item in data) {
        final clockType = item['clockType'];
        final clockTime = DateFormat('hh:mm a')
            .format(DateTime.fromMillisecondsSinceEpoch(item['clock']));

        if (clockType == 'CLOCK_IN') {
          clockTimeIN = clockTime; // 保存上班时间
          clockList[0] = ClockInItem(isComplete: true);
        } else if (clockType == 'CLOCK_OUT') {
          clockTimeOut = clockTime; // 保存下班时间
          clockList[1] = ClockInItem(isComplete: true);
        }
      }

      setState(() {
        // 更新 clockList 的打卡状态
        clockList = [
          ClockInItem(isComplete: clockTimeIN != null),
          ClockInItem(isComplete: clockTimeOut != null),
        ];
      });
    } else {
      setState(() {
        clockList = [];
      });
    }
  }

// 时间转换函数
  String _convertTimeFormat(String time) {
    // 这里假设 time 的格式为 "HH:mm:ss"，你可以根据实际情况调整解析和格式化
    final timeParts = time.split(':');
    int hour = int.parse(timeParts[0]);
    String minute = timeParts[1];
    String period = hour >= 12 ? "PM" : "AM";

    // 转换为12小时制
    if (hour > 12) {
      hour = hour - 12;
    }

    return "$hour:$minute $period";
  }

  Future<void> _initializeLocation() async {
    await _getCurrentLocation(); // 获取当前位置
    if (_currentPosition != null) {
      setState(() {
        _mapCenter =
            LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
        _mapController.move(_mapCenter!, _zoomLevel); // 设置地图中心为当前位置
      });
    }
  }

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
          "$userName",
          style: TextStyle(fontSize: 18.w, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          "员工編號 $userIdentifier",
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
                  Text(_currentTime,
                      style: TextStyle(fontSize: 16.sp)), // 实时时间显示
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
      child: Column(children: [
        Container(
          margin: EdgeInsets.only(top: 27.w, bottom: 27.w),
          child: Text(S.current.Clock_in_tips), //todo isAddress confirm
        ),
        // Map widget using flutter_map
        Container(
          margin: EdgeInsets.only(left: 16.w, right: 16.w, top: 20.w),
          height: 170.w,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffEFEFEF), width: 1.w),
            borderRadius: BorderRadius.circular(4.w),
          ),
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  center: _mapCenter ?? LatLng(0, 0),
                  zoom: _zoomLevel,
                ),
                mapController: _mapController,
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png",
                    subdomains: ['a', 'b', 'c'],
                  ),
                  if (_mapCenter != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _mapCenter!,
                          builder: (context) => const Icon(
                            Icons.location_pin,
                            size: 30,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              // 放大、缩小、回到当前位置的按钮
              Positioned(
                right: 10.w,
                bottom: 10.w,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.zoom_in),
                      onPressed: () {
                        setState(() {
                          _zoomLevel += 1;
                          _mapController.move(_mapCenter!, _zoomLevel);
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.zoom_out),
                      onPressed: () {
                        setState(() {
                          _zoomLevel -= 1;
                          _mapController.move(_mapCenter!, _zoomLevel);
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: () async {
                        await _getCurrentLocation();
                        if (_currentPosition != null) {
                          setState(() {
                            _mapCenter = LatLng(_currentPosition!.latitude,
                                _currentPosition!.longitude);
                            _mapController.move(_mapCenter!, _zoomLevel);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
      ]),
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
