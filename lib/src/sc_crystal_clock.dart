import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Real local device time. Angles are clockwise from twelve o'clock.
class ScClockAngles {
  const ScClockAngles(this.hour, this.minute, this.second);
  final double hour, minute, second;
  factory ScClockAngles.at(DateTime time) {
    final seconds = time.second + time.millisecond / 1000 + time.microsecond / 1000000;
    final minutes = time.minute + seconds / 60;
    final hours = (time.hour % 12) + minutes / 60;
    const circle = math.pi * 2;
    return ScClockAngles(hours * circle / 12, minutes * circle / 60, seconds * circle / 60);
  }
}

/// The dial belongs to the viewer, not to the moving geographic texture.
/// Draw every element within the existing sphere; leave the central 53px
/// medallion free, using the supplied original transparent logo bytes.
void paintScCrystalClock(Canvas canvas, Offset center, DateTime localTime, ui.Image? logo) {
  final angles = ScClockAngles.at(localTime);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.save();
  // The approved globe is slightly elliptical in its source artwork.
  canvas.scale(1, 98 / 104);
  final face = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 102));
  canvas.clipPath(face, doAntiAlias: true);

  for (var index = 0; index < 12; index++) {
    final major = index % 3 == 0;
    canvas.save();
    canvas.rotate(index * math.pi / 6);
    final marker = RRect.fromRectAndRadius(
      Rect.fromLTRB(major ? -2.35 : -1.6, -99, major ? 2.35 : 1.6, major ? -87 : -91),
      const Radius.circular(0.9),
    );
    canvas.drawRRect(marker.shift(const Offset(0.7, 0.9)), Paint()..color = const Color(0xB500160D));
    canvas.drawRRect(marker, Paint()..shader = ui.Gradient.linear(
      const Offset(-2.5, 0), const Offset(2.5, 0),
      const [Color(0xFF986218), Color(0xFFFFEDB1), Color(0xFFC6A052)],
      const [0, .45, 1],
    ));
    canvas.restore();
  }

  _crystalHand(canvas, angles.hour, 72, 4.1);
  _crystalHand(canvas, angles.minute, 91, 3.0);
  _secondsHand(canvas, angles.second);
  canvas.restore();

  if (logo != null) {
    // Exact 400x400 user-supplied logo. No added hub or letter artwork.
    const diameter = 53.0 * 1.5;
    final badge = Rect.fromCenter(center: Offset.zero, width: diameter, height: diameter);
    canvas.drawCircle(const Offset(0, 1.6), diameter / 2 + 0.9,
      Paint()..color = const Color(0xA000120A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4));
    canvas.drawImageRect(logo,
      Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
      badge, Paint()..filterQuality = FilterQuality.high);
  }
  canvas.restore();
}

void _crystalHand(Canvas canvas, double angle, double length, double halfWidth) {
  canvas.save();
  canvas.rotate(angle);
  const start = 25.5;
  final shoulder = start + (length - start) * .28;
  final outline = Path()
    ..moveTo(-halfWidth * .42, -start)
    ..lineTo(-halfWidth, -shoulder)
    ..lineTo(0, -length)
    ..lineTo(halfWidth, -shoulder)
    ..lineTo(halfWidth * .42, -start)
    ..close();
  canvas.drawPath(outline.shift(const Offset(.7, 1.3)),
    Paint()..color = const Color(0xB3000C08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1));
  // Translucent sapphire-glass body, not solid metal. Globe details show through.
  canvas.drawPath(outline, Paint()..shader = ui.Gradient.linear(
    Offset(-halfWidth, 0), Offset(halfWidth, 0),
    const [Color(0xB9F5FFFF), Color(0x45B9E9F0), Color(0x9DEBFFFF), Color(0x59698D99)],
    const [0, .36, .58, 1],
  ));
  final facet = Path()
    ..moveTo(0, -start)
    ..lineTo(-halfWidth, -shoulder)
    ..lineTo(0, -length)
    ..close();
  canvas.drawPath(facet, Paint()..color = const Color(0x26FFFFFF));
  canvas.drawPath(outline, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = .85
    ..strokeJoin = StrokeJoin.round
    ..shader = ui.Gradient.linear(Offset(-halfWidth, 0), Offset(halfWidth, 0),
      const [Color(0xFFB88C3C), Color(0xFFFFF1C0), Color(0xFFB78932)],
      const [0, .45, 1]));
  canvas.drawLine(Offset(0, -start - 2), Offset(0, -length + 5),
    Paint()..color = const Color(0xB0F6FFFF)..strokeWidth = .58..strokeCap = StrokeCap.round);
  canvas.restore();
}

void _secondsHand(Canvas canvas, double angle) {
  canvas.save();
  canvas.rotate(angle);
  canvas.drawLine(const Offset(0.7, -26), const Offset(.7, -96),
    Paint()..color = const Color(0xAA06170F)..strokeWidth = 2.0);
  canvas.drawLine(const Offset(0, -26), const Offset(0, -96),
    Paint()..strokeWidth = 1.35..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(const Offset(0, -26), const Offset(0, -96),
        const [Color(0xB0DCFAFF), Color(0xFFF9E5A1), Color(0xC0FFFFFF)],
        const [0, .58, 1]));
  canvas.restore();
}
