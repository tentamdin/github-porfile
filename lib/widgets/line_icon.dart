import 'package:flutter/material.dart';

enum LineIcons { back, close, openOut, fillIn, star }

/// Thin stroked icons that match the weight of the text beside them.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.icon, {
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 1.75,
  });

  final LineIcons icon;
  final double size;
  final Color color;

  /// In units of the icon's 24 by 24 grid.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LineIconPainter(icon, color, strokeWidth),
    );
  }
}

class _LineIconPainter extends CustomPainter {
  const _LineIconPainter(this.icon, this.color, this.strokeWidth);

  final LineIcons icon;
  final Color color;
  final double strokeWidth;

  static const Map<LineIcons, List<List<Offset>>> _lines = {
    LineIcons.back: [
      [Offset(15, 5), Offset(8, 12), Offset(15, 19)],
    ],
    LineIcons.close: [
      [Offset(6, 6), Offset(18, 18)],
      [Offset(18, 6), Offset(6, 18)],
    ],
    LineIcons.openOut: [
      [Offset(7, 17), Offset(17, 7)],
      [Offset(8, 7), Offset(17, 7), Offset(17, 16)],
    ],
    LineIcons.fillIn: [
      [Offset(17, 17), Offset(7, 7)],
      [Offset(7, 16), Offset(7, 7), Offset(16, 7)],
    ],
    LineIcons.star: [
      [
        Offset(12, 3.5),
        Offset(14.6, 8.9),
        Offset(20.5, 9.7),
        Offset(16.2, 13.8),
        Offset(17.2, 19.7),
        Offset(12, 16.9),
        Offset(6.8, 19.7),
        Offset(7.8, 13.8),
        Offset(3.5, 9.7),
        Offset(9.4, 8.9),
        Offset(12, 3.5),
      ],
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final points in _lines[icon]!) {
      final path = Path()..addPolygon(points, points.first == points.last);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_LineIconPainter old) =>
      old.icon != icon || old.color != color || old.strokeWidth != strokeWidth;
}
