import 'package:tsm/tools.dart';

class ThemeUtil {
  static ThemeData themeData() {
    return ThemeData(
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          disabledBackgroundColor: const Color(0xffD7D7D7),
          foregroundColor: Colors.black,
          backgroundColor: const Color(0xffFFEA7D),
          padding: EdgeInsets.symmetric(vertical: 16.w),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.w)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.zero,
        leadingAndTrailingTextStyle:
            TextStyle(fontSize: 14.sp, color: Colors.black),
      ),
    );
  }
}
