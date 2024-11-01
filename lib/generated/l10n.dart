// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `登入`
  String get Login {
    return Intl.message(
      '登入',
      name: 'Login',
      desc: '',
      args: [],
    );
  }

  /// `郵箱`
  String get Email {
    return Intl.message(
      '郵箱',
      name: 'Email',
      desc: '',
      args: [],
    );
  }

  /// `密碼`
  String get Password {
    return Intl.message(
      '密碼',
      name: 'Password',
      desc: '',
      args: [],
    );
  }

  /// `忘記密碼`
  String get Forgot_your_password {
    return Intl.message(
      '忘記密碼',
      name: 'Forgot_your_password',
      desc: '',
      args: [],
    );
  }

  /// `您還未打卡！`
  String get Clock_in_tips_no {
    return Intl.message(
      '您還未打卡！',
      name: 'Clock_in_tips_no',
      desc: '',
      args: [],
    );
  }

  /// `打卡`
  String get Clock_in {
    return Intl.message(
      '打卡',
      name: 'Clock_in',
      desc: '',
      args: [],
    );
  }

  /// `已進入打卡范围：山姆超市B區`
  String get Clock_in_tips {
    return Intl.message(
      '已進入打卡范围：山姆超市B區',
      name: 'Clock_in_tips',
      desc: '',
      args: [],
    );
  }

  /// `未打卡`
  String get Not_clocking_in {
    return Intl.message(
      '未打卡',
      name: 'Not_clocking_in',
      desc: '',
      args: [],
    );
  }

  /// `上傳`
  String get Upload {
    return Intl.message(
      '贈品記錄',
      name: 'Upload',
      desc: '',
      args: [],
    );
  }

  String get Upload2 {
    return Intl.message(
      '上传',
      name: 'Upload2',
      desc: '',
      args: [],
    );
  }

  String get Edit_profile {
    return Intl.message(
      '修改个人资料',
      name: 'Edit_profile',
      desc: '',
      args: [],
    );
  }

  /// `統計`
  String get Statistics {
    return Intl.message(
      '盤點',
      name: 'Statistics',
      desc: '',
      args: [],
    );
  }

  /// `更多通知`
  String get More_notifications {
    return Intl.message(
      '更多通知',
      name: 'More_notifications',
      desc: '',
      args: [],
    );
  }

  /// `上新商品`
  String get New_product_launch {
    return Intl.message(
      '上新商品',
      name: 'New_product_launch',
      desc: '',
      args: [],
    );
  }

  /// `暢銷商品`
  String get Best_selling_products {
    return Intl.message(
      '暢銷商品',
      name: 'Best_selling_products',
      desc: '',
      args: [],
    );
  }

  /// `推薦商品`
  String get Recommended_products {
    return Intl.message(
      '推薦商品',
      name: 'Recommended_products',
      desc: '',
      args: [],
    );
  }

  /// `查看打卡紀錄`
  String get Check_the_clock_record {
    return Intl.message(
      '查看打卡紀錄',
      name: 'Check_the_clock_record',
      desc: '',
      args: [],
    );
  }

  /// `打卡紀錄`
  String get Clock_record {
    return Intl.message(
      '打卡紀錄',
      name: 'Clock_record',
      desc: '',
      args: [],
    );
  }

  String get Clock_in_apply {
    return Intl.message(
      '打卡申请',
      name: 'Clock_in_apply',
      desc: '',
      args: [],
    );
  }

  String get Sales_campaign {
    return Intl.message(
      '参与行销',
      name: 'Sales_campaign',
      desc: '',
      args: [],
    );
  }

  /// `打卡詳情`
  String get Clock_record_detail {
    return Intl.message(
      '打卡詳情',
      name: 'Clock_record_detail',
      desc: '',
      args: [],
    );
  }

  String get My_page {
    return Intl.message(
      '我的',
      name: 'My_page',
      desc: '',
      args: [],
    );
  }

  /// `拍照打卡`
  String get Take_photos_and_check_in {
    return Intl.message(
      '拍照打卡',
      name: 'Take_photos_and_check_in',
      desc: '',
      args: [],
    );
  }

  /// `拍照`
  String get Take_photo {
    return Intl.message(
      '拍照',
      name: 'Take_photo',
      desc: '',
      args: [],
    );
  }

  /// `注：需拍全身照`
  String get Take_photo_tips {
    return Intl.message(
      '注：需拍全身照',
      name: 'Take_photo_tips',
      desc: '',
      args: [],
    );
  }

  /// `銷售商品列表`
  String get Sales_Product_List {
    return Intl.message(
      '目標行銷商品',
      name: 'Sales_Product_List',
      desc: '',
      args: [],
    );
  }

  /// `數量`
  String get Count {
    return Intl.message(
      '數量',
      name: 'Count',
      desc: '',
      args: [],
    );
  }

  /// `送出數`
  String get Number_of_pieces2 {
    return Intl.message(
      '送出數',
      name: 'Number_of_pieces2',
      desc: '',
      args: [],
    );
  }

  /// `總價`
  String get Total_price2 {
    return Intl.message(
      '總價',
      name: 'Total_price2',
      desc: '',
      args: [],
    );
  }

  /// `金額`
  String get Amount {
    return Intl.message(
      '金額',
      name: 'Amount',
      desc: '',
      args: [],
    );
  }

  /// `行銷員`
  String get Salesman {
    return Intl.message(
      '行銷員',
      name: 'Salesman',
      desc: '',
      args: [],
    );
  }

  /// `下單日期`
  String get Order_date {
    return Intl.message(
      '下單日期',
      name: 'Order_date',
      desc: '',
      args: [],
    );
  }

  /// `地点`
  String get Address {
    return Intl.message(
      '地点',
      name: 'Address',
      desc: '',
      args: [],
    );
  }

  /// `產品詳情`
  String get Product_detail {
    return Intl.message(
      '產品詳情',
      name: 'Product_detail',
      desc: '',
      args: [],
    );
  }

  String get Product_Catalog {
    return Intl.message(
      '商品目录',
      name: 'Product_Catalog',
      desc: '',
      args: [],
    );
  }

  /// `*銷售時間`
  String get Sale_time {
    return Intl.message(
      '*銷售時間',
      name: 'Sale_time',
      desc: '',
      args: [],
    );
  }

  /// `*銷售產品`
  String get Sale_product {
    return Intl.message(
      '*銷售產品',
      name: 'Sale_product',
      desc: '',
      args: [],
    );
  }

  /// `*零售價`
  String get Retail_price {
    return Intl.message(
      '*零售價',
      name: 'Retail_price',
      desc: '',
      args: [],
    );
  }

  /// `*件數`
  String get Number_of_pieces {
    return Intl.message(
      '*件數',
      name: 'Number_of_pieces',
      desc: '',
      args: [],
    );
  }

  /// `*總價`
  String get Total_price {
    return Intl.message(
      '*總價',
      name: 'Total_price',
      desc: '',
      args: [],
    );
  }

  /// `*贈品`
  String get Giveaway {
    return Intl.message(
      '*贈品',
      name: 'Giveaway',
      desc: '',
      args: [],
    );
  }

  /// `贈品`
  String get Giveaway2 {
    return Intl.message(
      '贈品',
      name: 'Giveaway2',
      desc: '',
      args: [],
    );
  }

  /// `*使用優惠券`
  String get Use_coupons {
    return Intl.message(
      '*使用優惠券',
      name: 'Use_coupons',
      desc: '',
      args: [],
    );
  }

  /// `請選擇`
  String get Please_select {
    return Intl.message(
      '請選擇',
      name: 'Please_select',
      desc: '',
      args: [],
    );
  }

  /// `請填寫`
  String get Please_fill_in {
    return Intl.message(
      '請填寫',
      name: 'Please_fill_in',
      desc: '',
      args: [],
    );
  }

  /// `*上传图片`
  String get Upload_pictures {
    return Intl.message(
      '*上传图片',
      name: 'Upload_pictures',
      desc: '',
      args: [],
    );
  }

  /// `提交`
  String get Submit {
    return Intl.message(
      '提交',
      name: 'Submit',
      desc: '',
      args: [],
    );
  }

  /// `上传銷售商品`
  String get Upload_goods_for_sale {
    return Intl.message(
      '保存贈品記錄',
      name: 'Upload_goods_for_sale',
      desc: '',
      args: [],
    );
  }

  /// `（需将售出产品与赠品/优惠券发一起拍照）`
  String get Upload_pic_tips {
    return Intl.message(
      '（需将售出产品与赠品/优惠券发一起拍照）',
      name: 'Upload_pic_tips',
      desc: '',
      args: [],
    );
  }

  /// `今日还未统计`
  String get TodayNoStatistics {
    return Intl.message(
      '今日还未统计',
      name: 'TodayNoStatistics',
      desc: '',
      args: [],
    );
  }

  /// `去盤點`
  String get Take_stock {
    return Intl.message(
      '去盤點',
      name: 'Take_stock',
      desc: '',
      args: [],
    );
  }

  /// `盤點`
  String get Take_stock2 {
    return Intl.message(
      '盤點',
      name: 'Take_stock2',
      desc: '',
      args: [],
    );
  }

  /// `商品盤點`
  String get Product_Take_stock {
    return Intl.message(
      '商品盤點',
      name: 'Product_Take_stock',
      desc: '',
      args: [],
    );
  }

  /// `试吃`
  String get Taste_test {
    return Intl.message(
      '试吃',
      name: 'Taste_test',
      desc: '',
      args: [],
    );
  }

  /// `日期`
  String get Date {
    return Intl.message(
      '日期',
      name: 'Date',
      desc: '',
      args: [],
    );
  }

  /// `銷售總額`
  String get SaleTotal {
    return Intl.message(
      '銷售總額',
      name: 'SaleTotal',
      desc: '',
      args: [],
    );
  }

  /// `銷售价`
  String get Selling_price {
    return Intl.message(
      '銷售价',
      name: 'Selling_price',
      desc: '',
      args: [],
    );
  }

  /// `贈品盤點`
  String get Gift_inventory {
    return Intl.message(
      '贈品盤點',
      name: 'Gift_inventory',
      desc: '',
      args: [],
    );
  }

  /// `開場數`
  String get Opening_number {
    return Intl.message(
      '開場數',
      name: 'Opening_number',
      desc: '',
      args: [],
    );
  }

  /// `送出數`
  String get Sending_out_number {
    return Intl.message(
      '送出數',
      name: 'Sending_out_number',
      desc: '',
      args: [],
    );
  }

  /// `餘數`
  String get Remainder {
    return Intl.message(
      '餘數',
      name: 'Remainder',
      desc: '',
      args: [],
    );
  }

  /// `試吃盤點`
  String get Taste_check {
    return Intl.message(
      '試吃盤點',
      name: 'Taste_check',
      desc: '',
      args: [],
    );
  }

  /// `今日送出試吃數量`
  String get Taste_check_tips {
    return Intl.message(
      '今日送出試吃數量',
      name: 'Taste_check_tips',
      desc: '',
      args: [],
    );
  }

  /// `請輸入`
  String get Please_enter {
    return Intl.message(
      '請輸入',
      name: 'Please_enter',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'HK'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
