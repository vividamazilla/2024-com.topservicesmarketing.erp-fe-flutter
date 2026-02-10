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
      body:
      ListView(
        padding: const EdgeInsets.all(8),
        children: <Widget>[
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 100\n俊宏軒',
              style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 80\n保泰街',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 80\n上水匯',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 220\nV Walk',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 80\nTKO Gateway',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 45\n中文大學',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 80\n中環大廈',
                style: TextStyle(fontSize: 16)),
          ),
          Container(
            height: 90,
            child: const Text('2025-10-03\n雙黃白蓮蓉月餅(4個裝) x 40\n別樹一居',
                style: TextStyle(fontSize: 16)),
          ),
        ],
      )
    );
  }

  submit() {}
}
