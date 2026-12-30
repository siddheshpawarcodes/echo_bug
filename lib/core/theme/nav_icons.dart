import 'package:flutter/material.dart';

/// The firefly set drawn for the bottom bar.
enum NavIcon { home, backdrops, record, library, settings }

/// Draws a [NavIcon] on a 24x24 grid. [active] is the filled version.
class NavIconPainter extends CustomPainter {
  const NavIconPainter(this.icon, this.color, {this.active = false});

  final NavIcon icon;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.scale(size.width / 24);
    switch (icon) {
      case NavIcon.home:
        _home(canvas);
      case NavIcon.backdrops:
        _backdrops(canvas);
      case NavIcon.record:
        _record(canvas);
      case NavIcon.library:
        _library(canvas);
      case NavIcon.settings:
        _settings(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(NavIconPainter old) => old.icon != icon || old.color != color || old.active != active;

  Paint _line([double width = 1.8]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint get _fill => Paint()..color = color;

  /// Punches a hole, so whatever is under the icon shows through.
  Paint _cut([double? width]) => Paint()
    ..blendMode = BlendMode.clear
    ..style = width == null ? PaintingStyle.fill : PaintingStyle.stroke
    ..strokeWidth = width ?? 0
    ..strokeCap = StrokeCap.round;

  RRect _rounded(double left, double top, double right, double bottom, double radius) =>
      RRect.fromLTRBR(left, top, right, bottom, Radius.circular(radius));

  /// An oval leaning by [angle] radians.
  void _wing(Canvas canvas, Offset center, double angle, Size size, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height), paint);
    canvas.restore();
  }

  /// A house with a firefly inside.
  void _home(Canvas canvas) {
    final house = Path()
      ..addPolygon(const [
        Offset(3.5, 10.8),
        Offset(12, 3.5),
        Offset(20.5, 10.8),
        Offset(20.5, 20.5),
        Offset(3.5, 20.5),
      ], true);
    if (active) canvas.drawPath(house, _fill);
    canvas.drawPath(house, _line());
    final ink = active ? _cut() : _fill;
    canvas.drawCircle(const Offset(12, 15.6), 2.2, ink);
    for (final side in [-1.0, 1.0]) {
      _wing(canvas, Offset(12 + side * 2.9, 12.2), side * .75, const Size(2.6, 4.4), ink);
    }
  }

  /// A tiny bee between two rings of echo.
  void _backdrops(Canvas canvas) {
    for (final radius in [7.2, 10.8]) {
      final box = Rect.fromCircle(center: const Offset(12, 12), radius: radius);
      final ring = _line(active ? 2 : 1.5);
      canvas.drawArc(box, -.7, 1.4, false, ring);
      canvas.drawArc(box, 3.14159 - .7, 1.4, false, ring);
    }
    final wings = Paint()..color = color.withValues(alpha: .65);
    for (final side in [-1.0, 1.0]) {
      _wing(canvas, Offset(12 + side * 2.9, 10.6), side * .95, const Size(3, 5), wings);
      // Antennae.
      canvas.drawLine(Offset(12 + side * .7, 7.6), Offset(12 + side * 2, 5.4), _line(1));
    }
    canvas.drawCircle(const Offset(12, 8.8), 1.8, _fill);
    canvas.drawOval(Rect.fromCenter(center: const Offset(12, 14.2), width: 5.6, height: 8), _fill);
    for (final y in [13.2, 15.8]) {
      canvas.drawLine(Offset(9.6, y), Offset(14.4, y), _cut(1.1));
    }
  }

  /// A microphone with a bug's stripes and antennae.
  void _record(Canvas canvas) {
    final body = _rounded(8, 5.5, 16, 16.5, 4);
    if (active) canvas.drawRRect(body, _fill);
    canvas.drawRRect(body, _line());
    for (final y in [10.6, 13.4]) {
      canvas.drawLine(Offset(8.6, y), Offset(15.4, y), active ? _cut(1.4) : _line(1.4));
    }
    canvas.drawPath(Path()..moveTo(10, 5.6)..quadraticBezierTo(9.4, 2.8, 6.8, 2.4), _line(1.4));
    canvas.drawPath(Path()..moveTo(14, 5.6)..quadraticBezierTo(14.6, 2.8, 17.2, 2.4), _line(1.4));
    canvas.drawCircle(const Offset(6.6, 2.5), 1.2, _fill);
    canvas.drawCircle(const Offset(17.4, 2.5), 1.2, _fill);
    canvas.drawPath(Path()..moveTo(5, 11.6)..cubicTo(5, 21.2, 19, 21.2, 19, 11.6), _line());
    canvas.drawLine(const Offset(12, 19), const Offset(12, 22.4), _line());
  }

  /// A jar of fireflies: the saved recordings.
  void _library(Canvas canvas) {
    final jar = _rounded(5, 7, 19, 21.5, 5);
    if (active) canvas.drawRRect(jar, _fill);
    canvas.drawRRect(jar, _line());
    final lid = _rounded(7.6, 2.6, 16.4, 4.6, 1);
    if (active) canvas.drawRRect(lid, _fill);
    canvas.drawRRect(lid, _line());
    for (final (center, radius) in [
      (const Offset(9.6, 12.4), 1.5),
      (const Offset(14.4, 14.8), 1.9),
      (const Offset(10.2, 17.8), 1.2),
    ]) {
      canvas.drawCircle(center, radius, active ? _cut() : _fill);
    }
  }

  /// A flower.
  void _settings(Canvas canvas) {
    canvas.drawCircle(const Offset(12, 12), 3.2, active ? _fill : _line());
    for (final petal in const [
      Offset(12, 4.4),
      Offset(18.6, 8.2),
      Offset(18.6, 15.8),
      Offset(12, 19.6),
      Offset(5.4, 15.8),
      Offset(5.4, 8.2),
    ]) {
      canvas.drawCircle(petal, active ? 2.7 : 2, active ? _fill : _line(1.5));
    }
  }
}
