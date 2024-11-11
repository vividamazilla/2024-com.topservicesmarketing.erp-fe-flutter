import 'dart:async'; // 添加 Timer 相关库
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart'; // 用于格式化时间
import 'package:latlong2/latlong.dart';
import 'package:tsm/tools.dart';
import 'package:tsm/views/clock_in/clock_record_view.dart';
import 'package:tsm/views/clock_in/photos_clock_in_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsm/views/clock_in/upload_photos_record_view.dart';
import '../../common/public_keys.dart';
import '../../utils/http/base_request.dart';

class ClockInView extends StatefulWidget {
  static const String routeName = "ClockInView";

  const ClockInView({super.key});

  @override
  State<ClockInView> createState() => _ClockInViewState();
}

class _ClockInViewState extends State<ClockInView> with WidgetsBindingObserver {
  String clockInTime = "上班時間 3:00 PM - 10:00 PM";
  String targetAddress = "行銷地址:";
  String userName = '';
  String clockWord = "上班打卡";
  String userIdentifier = '';
  String dutyTimeFrom = '';
  String dutyTimeTil = '';
  String tips = '';
  String campaignName = '';
  int clock_in_status = 0;
  String _currentTime = ''; // 实时时间显示
  Timer? _timer; // 定义计时器
  Position? _currentPosition;
  LatLng? _mapCenter;
  MapController _mapController = MapController(); // 添加 MapController
  double _zoomLevel = 16.0; // 添加缩放级别
  DateTime selectedDate = DateTime.now();
  // 初始化变量来存储时间
  String? clockTimeIN;
  List<String> clockTimes = ['', ''];
  double? targetLatitude;
  double? targetLongitude;
  Uint8List? photoData;
  Uint8List? avatar;
  String clockTypeForPhoto = 'CLOCK_IN';
  bool found = false;
  List<String> clockTypes = [
    'CLOCK_OUT',
    'LUNCH_AFTER',
    'LUNCH_BEFORE',
    'CLOCK_IN'
  ];
  List<Uint8List> clockInPhoto = [];
  List<ClockInItem> clockList = [
    ClockInItem(label: "上班 3:00PM"),
    ClockInItem(label: "下班 10:00PM"),
  ];
  List<List<Uint8List>> clockPhotos = [
    [], // CLOCK_IN
    [], // LUNCH_BEFORE
    [], // LUNCH_AFTER
    [] // CLOCK_OUT
  ];

  @override
  void initState() {
    super.initState();
    _startMonitoringDistance();
    fetchGetUser();
    fetchGetWorkTime();
    fetchStoredAddresses();
    _startClock(); // 开始时间更新
    fetchGetClockRecord();
    _getCurrentLocation();
    _getCampaignLocation();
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

  Future<void> _getCampaignLocation() async {
    final prefs = await SharedPreferences.getInstance();

    // 检查存储的数据
    String? campaignZoneJson = prefs.getString('campaignZone_data');
    print("Stored campaignZone_data: $campaignZoneJson");

    setState(() {
      // 检查并解析 JSON 字符串为 Map
      Map<String, dynamic>? campaignZone = campaignZoneJson != null
          ? jsonDecode(campaignZoneJson) as Map<String, dynamic>
          : null;

      if (campaignZone == null) {
        print("Campaign zone data is null");
        return; // 数据为空，直接返回
      }

      // 从解析后的对象中提取 store 的数据
      Map<String, dynamic>? store =
          campaignZone['store'] as Map<String, dynamic>?;
      if (store != null) {
        targetLatitude = store['geoLatitude'] ?? 0.0;
        targetLongitude = store['geoLongitude'] ?? 0.0;
      }
    });
  }

  void _startMonitoringDistance() {
    Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      _monitorDistance();
    });
  }

  Future<void> _monitorDistance() async {
    if (_currentPosition != null &&
        targetLatitude != null &&
        targetLongitude != null) {
      double distance = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        targetLatitude!,
        targetLongitude!,
      );

      final prefs = await SharedPreferences.getInstance();

      // 获取存储的 JSON 字符串
      String? campaignJson =
          prefs.getString('campaign_data'); // 获取 campaign 的数据

      // 检查并解析 JSON 字符串为 Map
      Map<String, dynamic>? campaign = campaignJson != null
          ? jsonDecode(campaignJson) as Map<String, dynamic>
          : null;

      // 从解析后的对象中提取数据
      campaignName = campaign?['name'] ?? "默认地址1"; // 提取 campaign 的 name

      if (distance <= 200) {
        tips = '您已進入打卡范围：$campaignName';
        clock_in_status = 1;
      } else {
        tips = '尚未進入打卡范围：$campaignName';
        clock_in_status = 1;
      }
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
    targetAddress = "行銷地址:";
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

    if (response != null && response.statusCode == 200 && response.data != null) {
      final Map<String, dynamic> data = response.data;

      try {
        // 使用 http 包直接发送请求
        var baseUrl = PublicKeys.baseUrl; // 替换为实际的基地址
        final photoResponse = await http.get(
          Uri.parse('$baseUrl/misc/extern/asset/${data['photo']}'),
          headers: {
            'Accept': 'application/octet-stream',
          },
        );

        if (photoResponse.statusCode == 200) {
          setState(() {
            avatar = photoResponse.bodyBytes; // 使用二进制数据作为头像
          });
        }
      } catch (e) {
        debugPrint('Failed to fetch photo: $e');
      }

      setState(() {
        userName = data['name'] ?? '未知姓名';
        userIdentifier = data['identifier'] ?? '';

        // 获取并转换上班和下班时间
        dutyTimeFrom = data['dutyTimeFrom'] ?? '';
        dutyTimeTil = data['dutyTimeTil'] ?? '';

        // 将时间转换为更易读的格式
        clockInTime = "上班時間 ${_convertTimeFormat(dutyTimeFrom)} - ${_convertTimeFormat(dutyTimeTil)}";

        // 更新 clockList
        clockList = [
          ClockInItem(label: "上班 ${_convertTimeFormat(dutyTimeFrom)}"),
          ClockInItem(label: "下班 ${_convertTimeFormat(dutyTimeTil)}"),
        ];
      });
      print('clockList: $clockInTime');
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
        dutyTimeFrom = data2['dutyTimeFrom'] ?? '';
        dutyTimeTil = data2['dutyTimeTil'] ?? '';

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
    int from_timestamp = DateTime(selectedDate.year, selectedDate.month, selectedDate.day).millisecondsSinceEpoch;
    int to_timestamp = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59).millisecondsSinceEpoch;

    final response = await BaseRequest().toGet('/staff/attendance/from/$from_timestamp/to/$to_timestamp');

    if (response != null && response.statusCode == 200 && response.data is List) {
      final List<dynamic> data = response.data;

      // 遍历数据并确定 clockIn 和 clockOut 的状态
      List<String> clockTimes = ['', ''];
      for (var item in data) {
        final clockType = item['clockType'];
        final clockTime = DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(item['made']));
        if (clockType == 'CLOCK_OUT') {
          clockTimes[1] = clockTime; // 保存下班时间
        } else if (clockType == 'CLOCK_IN') {
          clockTimes[0] = clockTime; // 保存上班时间
        }
      }

      for (var clockType in ['CLOCK_OUT', 'LUNCH_AFTER', 'LUNCH_BEFORE', 'CLOCK_IN']) {
        for (var item in data) {
          final clockTypeItem = item['clockType'];
          final clockTime = DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(item['made']));
          if (clockTypeItem == clockType) {
            switch (clockType) {
              case 'CLOCK_OUT':
                clockTimes[1] = clockTime; // 保存下班时间
                clockTypeForPhoto = 'CLOCK_OUT';
                clockWord = "无需打卡";
                break;
              case 'LUNCH_AFTER':
                clockTypeForPhoto = 'CLOCK_OUT';
                clockWord = "下班打卡";
                break;
              case 'LUNCH_BEFORE':
                clockTypeForPhoto = 'LUNCH_AFTER';
                clockWord = "饭后打卡";
                break;
              case 'CLOCK_IN':
                clockTimes[0] = clockTime; // 保存上班时间
                clockTypeForPhoto = 'LUNCH_BEFORE';
                clockWord = "饭前打卡";
                break;
            }
            found = true;
            break;
          }
        }
        if (found) {
          break;
        }
      }

      // 按 clockType 分组并获取第一张图片
      for (var item in data) {
        final clockType = item['clockType'];
        final reference1 = item['reference'];

        // 获取图片
        final response2 = await BaseRequest().toGet('/staff/attendance/$reference1/photo');

        if (response2 != null && response2.data is List) {
          for (var data in response2.data) {
            if (data is Map<String, dynamic> && data.containsKey('photo') && data['photo'] is String && data['photo'].isNotEmpty) {
              try {
                // 使用 http 包直接发送请求
                var baseUrl = PublicKeys.baseUrl; // 替换为实际的基地址
                final response = await http.get(
                  Uri.parse('$baseUrl/misc/extern/asset/${item['photo']}'),
                  headers: {
                    'Accept': 'application/octet-stream',
                  },
                );

                if (response.statusCode == 200) {
                  // 将二进制数据追加到对应类型的列表中
                  switch (clockType) {
                    case 'CLOCK_IN':
                      clockPhotos[0].add(response.bodyBytes);
                      break;
                    case 'LUNCH_BEFORE':
                      clockPhotos[1].add(response.bodyBytes);
                      break;
                    case 'LUNCH_AFTER':
                      clockPhotos[2].add(response.bodyBytes);
                      break;
                    case 'CLOCK_OUT':
                      clockPhotos[3].add(response.bodyBytes);
                      break;
                  }
                  print(clockPhotos);
                  debugPrint('Successfully retrieved photo data with length: ${response.bodyBytes.length}');
                } else {
                  debugPrint('Failed to fetch photo with status: ${response.statusCode}');
                }
              } catch (e) {
                debugPrint('Failed to fetch photo: $e');
              }
            }
          }
        } else {
          debugPrint('Response data is not a list or is null.');
        }
      }

      if (mounted) {
        setState(() {
          clockList = [
            ClockInItem(label: "上班 ${_convertTimeFormat(dutyTimeFrom)}", isComplete: clockTimes[0] != ''),
            ClockInItem(label: "下班 ${_convertTimeFormat(dutyTimeTil)}", isComplete: clockTimes[1] != ''),
          ];
        });
      }
    } else {
      if (mounted) {
        setState(() {
          clockPhotos = [[], [], [], []];
          clockList = [];
        });
      }
    }
  }

// 时间转换函数
  String _convertTimeFormat(String time) {
    try {
      // 假设 time 的格式为 "HH:mm:ss"，你可以根据实际情况调整解析和格式化
      final timeParts = time.split(':');

      if (timeParts.length != 3) {
        throw FormatException("$time时间格式不正确，应为 HH:mm:ss");
      }

      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      int second = int.parse(timeParts[2]);

      String period = hour >= 12 ? "PM" : "AM";

      // 转换为12小时制
      if (hour > 12) {
        hour = hour - 12;
      }

      // 如果小时数为0，转换为12
      if (hour == 0) {
        hour = 12;
      }

      // 格式化分钟和秒，确保两位数
      String formattedMinute = minute.toString().padLeft(2, '0');
      String formattedSecond = second.toString().padLeft(2, '0');

      return "$hour:$formattedMinute:$formattedSecond $period";
    } catch (e) {
      // 处理异常
      print('时间格式转换错误: $e');
      return '时间格式错误';
    }
  }

  Future<void> _initializeLocation() async {
    await _getCurrentLocation(); // 获取当前位置
    setState(() {
      if (_mapCenter != null) {
        _mapController.move(_mapCenter!, _zoomLevel); // 设置地图中心为当前位置
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          //_refreshData();
          return true;
        },
        child: Scaffold(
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
                buildClockRecord(),
                Container(
                  margin: EdgeInsets.only(
                      left: 16.w, right: 16.w, top: 30.w, bottom: 21.w),
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => checkRecord(),
                    child: Text(S.current.Check_the_clock_record),
                  ),
                ),
              ],
            ),
          ),
        ));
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
          child: avatar != null
              ? Image.memory(
            avatar!,
            width: 60.w,
            height: 60.w,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                Assets.images404,
                width: 60.w,
                height: 60.w,
              ); // 如果加载失败，显示默认图片
            },
          )
              : Image.asset(
            Assets.images404,
            width: 60.w,
            height: 60.w,
          ), // 当 avatar 为空时显示默认图片
        ),
        title: Text(
          "$userName",
          style: TextStyle(fontSize: 18.w, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          "员工编号 $userIdentifier",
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
                                ? "${clockTimes[index]}${S.current.Clock_in}"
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
            onTap: () => clockIn(context),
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
                  Text(clockWord,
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
          child: Text(tips), //todo isAddress confirm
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

  Widget buildClockRecord() {
    return Container(
      margin: EdgeInsets.only(top: 18.0, bottom: 20.0), // 添加顶部和底部边距
      padding: EdgeInsets.only(left: 16.0, right: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, // 水平居中
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // 垂直居中
              children: [
                Text('上班打卡', textAlign: TextAlign.center), // 文字居中
                SizedBox(height: 8.0), // 添加一些垂直间距
                clockPhotos[0].isNotEmpty
                    ? Image.memory(
                        clockPhotos[0][0],
                        width: 60.w,
                        height: 60.w,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            Assets.images404,
                            width: 60.w,
                            height: 60.w,
                          ); // 如果加载失败，显示默认图片
                        },
                      )
                    : Image.asset(
                        Assets.images404,
                        width: 60.w,
                        height: 60.w,
                      ),
                GestureDetector(
                  onTap: () => addPhotos(),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center, // 水平居中
                    children: [
                      Text("附加相片",
                          style: TextStyle(color: Colors.black)), // 设置按钮文字颜色
                      Icon(Icons.add_circle_sharp,
                          color: Colors.grey, size: 20), // 调整图标大小
                    ],
                  ),
                )
              ],
            ),
          ),
          SizedBox(width: 8.0), // 添加水平间距
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // 垂直居中
              children: [
                Text('饭前打卡', textAlign: TextAlign.center), // 文字居中
                SizedBox(height: 8.0), // 添加一些垂直间距
                clockPhotos[1].isNotEmpty
                    ? Image.memory(
                        clockPhotos[1][0],
                        width: 60.w,
                        height: 60.w,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            Assets.images404,
                            width: 60.w,
                            height: 60.w,
                          ); // 如果加载失败，显示默认图片
                        },
                      )
                    : Image.asset(
                        Assets.images404,
                        width: 60.w,
                        height: 60.w,
                      ),
                GestureDetector(
                  onTap: () => addPhotos(),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center, // 水平居中
                    children: [
                      Text("附加相片",
                          style: TextStyle(color: Colors.black)), // 设置按钮文字颜色
                      Icon(Icons.add_circle_sharp,
                          color: Colors.grey, size: 20), // 调整图标大小
                    ],
                  ),
                )
              ],
            ),
          ),
          SizedBox(width: 8.0), // 添加水平间距
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // 垂直居中
              children: [
                Text('饭后打卡', textAlign: TextAlign.center), // 文字居中
                SizedBox(height: 8.0), // 添加一些垂直间距
                clockPhotos[2].isNotEmpty
                    ? Image.memory(
                        clockPhotos[2][0],
                        width: 60.w,
                        height: 60.w,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            Assets.images404,
                            width: 60.w,
                            height: 60.w,
                          ); // 如果加载失败，显示默认图片
                        },
                      )
                    : Image.asset(
                        Assets.images404,
                        width: 60.w,
                        height: 60.w,
                      ),
                GestureDetector(
                  onTap: () => addPhotos(),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center, // 水平居中
                    children: [
                      Text("附加相片",
                          style: TextStyle(color: Colors.black)), // 设置按钮文字颜色
                      Icon(Icons.add_circle_sharp,
                          color: Colors.grey, size: 20), // 调整图标大小
                    ],
                  ),
                )
              ],
            ),
          ),
          SizedBox(width: 8.0), // 添加水平间距
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // 垂直居中
              children: [
                Text('下班打卡', textAlign: TextAlign.center), // 文字居中
                SizedBox(height: 8.0), // 添加一些垂直间距
                clockPhotos[3].isNotEmpty
                    ? Image.memory(
                        clockPhotos[3][0],
                        width: 60.w,
                        height: 60.w,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            Assets.images404,
                            width: 60.w,
                            height: 60.w,
                          ); // 如果加载失败，显示默认图片
                        },
                      )
                    : Image.asset(
                        Assets.images404,
                        width: 60.w,
                        height: 60.w,
                      ),
                GestureDetector(
                  onTap: () => addPhotos(),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center, // 水平居中
                    children: [
                      Text("附加相片",
                          style: TextStyle(color: Colors.black)), // 设置按钮文字颜色
                      Icon(Icons.add_circle_sharp,
                          color: Colors.grey, size: 20), // 调整图标大小
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  checkRecord() {
    Navigator.pushNamed(context, ClockRecordView.routeName); // 传递参数);
  }

  addPhotos() {
    Navigator.pushNamed(context, UploadPhotosRecordView.routeName);
  }

  void clockIn(BuildContext context) {
    if (clock_in_status == 1) {
      Navigator.pushNamed(
        context,
        PhotosClockInView.routeName,
        arguments: {'clockType': clockTypeForPhoto},
      ).then((_) {
        // 当返回到当前页面时刷新数据
        _refreshData();
      });
    } else if (clock_in_status == 2) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('提示'),
            content: Text('今日打卡已完成！'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('确定'),
              ),
            ],
          );
        },
      );
      Navigator.pushNamed(
        context,
        PhotosClockInView.routeName,
        arguments: {'clockType': clockTypeForPhoto},
      );
    } else if (clock_in_status == 0) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('提示'),
            content: Text('未进入打卡区域！'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('确定'),
              ),
            ],
          );
        },
      );
    }
  }

  void _refreshData() {
    _startMonitoringDistance();
    fetchGetUser();
    fetchGetWorkTime();
    fetchStoredAddresses();
    _startClock(); // 开始时间更新
    fetchGetClockRecord();
    _getCurrentLocation();
    _getCampaignLocation();
    _initializeLocation();
    setState(() {});
  }
}

class ClockInItem {
  String label;
  bool isComplete;

  ClockInItem({this.label = "", this.isComplete = false});
}
