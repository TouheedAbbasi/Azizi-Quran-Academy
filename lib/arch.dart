import 'package:flutter/material.dart';

import 'theme.dart';

/// The pointed dome arch from the academy logo.
Path archPath(Rect r) {
  final w = r.width, h = r.height, x = r.left, y = r.top;
  return Path()
    ..moveTo(x, y + h)
    ..lineTo(x, y + h * 0.5)
    ..cubicTo(x, y + h * 0.22, x + w * 0.36, y + h * 0.14, x + w / 2, y)
    ..cubicTo(x + w * 0.64, y + h * 0.14, x + w, y + h * 0.22, x + w, y + h * 0.5)
    ..lineTo(x + w, y + h)
    ..close();
}

class ArchClipper extends CustomClipper<Path> {
  const ArchClipper();
  @override
  Path getClip(Size size) => archPath(Offset.zero & size);
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter(this.fill, this.line, this.inset);
  final Color fill;
  final Color line;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = archPath(Offset.zero & size);
    canvas.drawPath(outer, Paint()..color = fill);
    canvas.drawPath(
        outer,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
    final inner = archPath((Offset.zero & size).deflate(inset));
    canvas.drawPath(
        inner,
        Paint()
          ..color = line.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant _ArchPainter old) =>
      old.fill != fill || old.line != line || old.inset != inset;
}

/// A framed arch with a double gold line, like a mushaf page border.
class ArchBox extends StatelessWidget {
  const ArchBox({
    super.key,
    required this.width,
    required this.height,
    required this.child,
    this.fill = AqaColors.green,
    this.line = AqaColors.gold,
    this.inset = 9,
  });
  final double width;
  final double height;
  final Widget child;
  final Color fill;
  final Color line;
  final double inset;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _ArchPainter(fill, line, inset), child: child),
      );
}
