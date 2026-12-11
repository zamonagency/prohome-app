import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Til tanlash uchun davlat bayrog'i: `uz`, `ru` yoki `en` (Buyuk Britaniya).
/// Kod bilan chizilgan — emoji bayroqlar har qurilmada har xil chiqadi.
class LanguageFlag extends StatelessWidget {
  const LanguageFlag(this.code, {super.key, this.width = 42});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) {
    final size = Size(width, width * 2 / 3);
    return ExcludeSemantics(
      child: Container(
        width: size.width,
        height: size.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
        // Oq yo'l oq fonda yo'qolib ketmasin.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0x1F000000), width: 0.5),
        ),
        child: CustomPaint(size: size, painter: _FlagPainter(code)),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    switch (code) {
      case 'ru':
        _stripes(canvas, size, const [
          (1, Colors.white),
          (1, Color(0xFF0039A6)),
          (1, Color(0xFFD52B1E)),
        ]);
      case 'en':
        _britain(canvas, size);
      default:
        _uzbekistan(canvas, size);
    }
  }

  void _stripes(Canvas canvas, Size size, List<(double, Color)> stripes) {
    final total = stripes.fold<double>(0, (sum, s) => sum + s.$1);
    var y = 0.0;
    for (final (part, color) in stripes) {
      final h = size.height * part / total;
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, h + 0.5),
        Paint()..color = color,
      );
      y += h;
    }
  }

  void _uzbekistan(Canvas canvas, Size size) {
    const red = Color(0xFFCE1126);
    const blue = Color(0xFF0099B5);
    _stripes(canvas, size, const [
      (16, blue),
      (1, red),
      (16, Colors.white),
      (1, red),
      (16, Color(0xFF1EB53A)),
    ]);
    final h = size.height;
    final white = Paint()..color = Colors.white;
    // Yarim oy.
    final r = h * 0.12;
    final moon = Offset(h * 0.24, h * 0.16);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: moon, radius: r)),
        Path()..addOval(
          Rect.fromCircle(center: moon.translate(r * 0.42, 0), radius: r),
        ),
      ),
      white,
    );
    // 12 yulduz: 3, 4 va 5 tadan.
    final step = h * 0.095;
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 3 + row; i++) {
        _star(
          canvas,
          Offset(h * 0.46 + step * (2 - row + i), h * 0.065 + step * row),
          h * 0.035,
          white,
        );
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * 0.4;
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  void _britain(Canvas canvas, Size size) {
    const red = Color(0xFFC8102E);
    final w = size.width, h = size.height;
    final c = size.center(Offset.zero);
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF012169),
    );
    final corners = [Offset.zero, Offset(w, 0), Offset(w, h), Offset(0, h)];
    for (final p in corners) {
      canvas.drawLine(c, p, line(Colors.white, h * 0.2));
    }
    // Qizil qiya chiziqlar oqning o'rtasida emas — bir tomonga surilgan.
    for (final p in corners) {
      final d = p - c;
      final shift = Offset(d.dy, -d.dx) / d.distance * -h * 0.033;
      canvas.drawLine(c + shift, p + shift, line(red, h * 0.066));
    }
    for (final (color, width) in [(Colors.white, h / 3), (red, h / 5)]) {
      canvas.drawLine(Offset(c.dx, 0), Offset(c.dx, h), line(color, width));
      canvas.drawLine(Offset(0, c.dy), Offset(w, c.dy), line(color, width));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.code != code;
}
