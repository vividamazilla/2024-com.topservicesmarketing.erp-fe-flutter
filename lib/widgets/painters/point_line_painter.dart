import 'package:tsm/tools.dart';

class PointLinePainter extends CustomPainter {
  bool isTop;

  PointLinePainter({this.isTop = false});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xffD9D9D9)
      ..strokeWidth = 2.w;

    if (isTop)
      canvas.drawLine(
          Offset(size.width / 2, 10.w), Offset(size.width / 2, 100.w), paint);
    if (!isTop)
      canvas.drawLine(
          Offset(size.width / 2, 0.w), Offset(size.width / 2, -100.w), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
