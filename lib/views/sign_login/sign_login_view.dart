import 'package:tsm/tools.dart';
import 'package:tsm/views/home_view.dart';

class SignLoginView extends StatefulWidget {
  static const String routeName = "SignLoginView";

  const SignLoginView({super.key});

  @override
  State<SignLoginView> createState() => _SignLoginViewState();
}

class _SignLoginViewState extends State<SignLoginView> {
  TextEditingController accountC = TextEditingController();
  TextEditingController passwordC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        // appBar: AppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.only(left: 39.w, right: 39.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 53.w),
                    alignment: Alignment.center,
                    child: Image.asset(Assets.imagesLogo, width: 121.w, height: 66.w),
                  ),
                  Container(
                    alignment: Alignment.center,
                    margin: EdgeInsets.only(top: 25.w),
                    child: Text(
                      S.current.Login,
                      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 14.w, top: 21.w + 33.w, bottom: 9.w),
                    child: Text(S.current.Email, style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: accountC,
                      onChanged: (v) => setState(() {}),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 14.w, top: 21.w, bottom: 9.w),
                    child: Text(S.current.Password, style: TextStyle(fontSize: 16.sp)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffF4F3F3),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: TextField(
                      controller: passwordC,
                      onChanged: (v) => setState(() {}),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerRight,
                    margin: EdgeInsets.only(right: 7.w, top: 7.w),
                    child: Text(S.current.Forgot_your_password, style: const TextStyle(color: Color(0xffA4A4A4))),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 34.w),
                    width: MediaQuery.of(context).size.width,
                    child: TextButton(
                      style: TextButton.styleFrom(),
                      onPressed: checkValueNotNull() ? () => login() : null,
                      child: Text(S.current.Login, style: TextStyle(fontSize: 16.sp)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool checkValueNotNull() => accountC.text.isNotEmpty && passwordC.text.isNotEmpty;

  login() {
    //todo login
    if (true) {
      Navigator.pushNamedAndRemoveUntil(context, HomeView.routeName, (route) => false);
    }
  }
}
