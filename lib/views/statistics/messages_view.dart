import 'package:tsm/tools.dart';

class MessagesView extends StatefulWidget {
  static const String routeName = "MessagesView";

  const MessagesView({super.key});

  @override
  State<MessagesView> createState() => _MessagesViewState();
}

class _MessagesViewState extends State<MessagesView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          '消息通知',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
        ],
      ),
    );
  }

  submit() {}
}
