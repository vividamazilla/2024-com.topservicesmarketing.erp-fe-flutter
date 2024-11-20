import 'package:flutter/material.dart';
import 'package:tsm/views/clock_in/clock_in_view.dart';
import 'package:tsm/views/clock_in/clock_record_view.dart';
import 'package:tsm/views/clock_in/photos_clock_in_view.dart';
import 'package:tsm/views/clock_in/upload_photos_record_view.dart';
import 'package:tsm/views/home_view.dart';
import 'package:tsm/views/sales_product/product_catalog_view.dart';
import 'package:tsm/views/sales_product/sales_product_list_view.dart';
import 'package:tsm/views/sales_product/upload_goods_view.dart';
import 'package:tsm/views/sign_login/change_password_view.dart';
import 'package:tsm/views/sign_login/my_page_view.dart';
import 'package:tsm/views/sign_login/profile_view.dart';
import 'package:tsm/views/sign_login/sign_login_view.dart';
import 'package:tsm/views/statistics/gift_inventory_view.dart';
import 'package:tsm/views/statistics/messages_view.dart';
import 'package:tsm/views/statistics/product_take_stock_view.dart';
import 'package:tsm/views/statistics/statistics_view.dart';
import 'package:tsm/views/statistics/take_stock_view.dart';
import 'package:tsm/views/statistics/taste_check_view.dart';

class AppRoute extends NavigatorObserver {
  static String? currRoute;

  static Map<String, WidgetBuilder> routes = {
    SignLoginView.routeName: (ctx) => const SignLoginView(),
    HomeView.routeName: (ctx) => const HomeView(),
    ClockInView.routeName: (ctx) => const ClockInView(),
    ClockRecordView.routeName: (ctx) => const ClockRecordView(),
    PhotosClockInView.routeName: (ctx) => const PhotosClockInView(),
    SalesProductListView.routeName: (ctx) => const SalesProductListView(),
    UploadGoodsView.routeName: (ctx) => const UploadGoodsView(),
    StatisticsView.routeName: (ctx) => const StatisticsView(),
    TakeStockView.routeName: (ctx) => const TakeStockView(),
    ProductTakeStockView.routeName: (ctx) => const ProductTakeStockView(),
    GiftInventoryView.routeName: (ctx) => const GiftInventoryView(),
    TasteCheckView.routeName: (ctx) => const TasteCheckView(),
    ProductCatalogView.routeName: (ctx) => const ProductCatalogView(),
    MyPageView.routeName: (ctx) => const MyPageView(),
    ProfileView.routeName: (ctx) => const ProfileView(),
    UploadPhotosRecordView.routeName: (ctx) => const UploadPhotosRecordView(),
    ChangePasswordView.routeName: (ctx) => const ChangePasswordView(),
    MessagesView.routeName: (ctx) => const MessagesView(),


// LoginView.routeName: (ctx) => LoginView(email: routerArguments(ctx, "email")),
  };

  static dynamic routerArguments(BuildContext ctx, String name) {
    return ModalRoute.of(ctx)?.settings.arguments == null
        ? null
        : (ModalRoute.of(ctx)?.settings.arguments as Map)[name];
  }

  @override
  void didPop(Route? route, Route? previousRoute) {
    super.didPop(route!, previousRoute);
    String? previousName;
    previousName = previousRoute?.settings.name;

    currRoute = previousName;
    debugPrint(
        'YM----->  Pop-- previous:   ${route.settings.name}     curr:$previousName');
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);

    String? previousName;
    if (previousRoute != null) {
      previousName = previousRoute.settings.name;
    }
    currRoute = route.settings.name;
    debugPrint(
        'YM------- Push--curr: ${route.settings.name}   Previous:$previousName');
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    super.didRemove(route, previousRoute);
    currRoute = route.settings.name;
    debugPrint(
        'YM------- didRemove--curr: ${route.settings.name}   Previous:$previousRoute');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace();
    currRoute = newRoute?.settings.name;
    debugPrint(
        'YM------- didReplace--curr: ${newRoute?.settings.name}   Previous:${oldRoute?.settings.name}');
  }
}
