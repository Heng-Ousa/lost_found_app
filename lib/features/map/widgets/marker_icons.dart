import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/report_ui.dart' show yellow;

/// Teardrop pins: black for LOST, yellow for FOUND, bigger when selected.
class MarkerIcons {
  final BitmapDescriptor lost;
  final BitmapDescriptor found;
  final BitmapDescriptor lostSelected;
  final BitmapDescriptor foundSelected;

  const MarkerIcons({
    required this.lost,
    required this.found,
    required this.lostSelected,
    required this.foundSelected,
  });

  BitmapDescriptor forItem({required bool isFound, required bool selected}) {
    if (isFound) return selected ? foundSelected : found;
    return selected ? lostSelected : lost;
  }

  static Future<MarkerIcons> create() async {
    return MarkerIcons(
      lost: await _pin(Colors.black, 1),
      found: await _pin(yellow, 1),
      lostSelected: await _pin(Colors.black, 1.35),
      foundSelected: await _pin(yellow, 1.35),
    );
  }

  static Future<BitmapDescriptor> _pin(Color fill, double scale) async {
    const ratio = 3.0;
    final w = 28.0 * scale;
    final h = 36.0 * scale;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);

    final radius = w / 2 - 2;
    final center = Offset(w / 2, w / 2);

    final head = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final tip = Path()
      ..moveTo(center.dx - radius * 0.8, center.dy + radius * 0.6)
      ..lineTo(center.dx + radius * 0.8, center.dy + radius * 0.6)
      ..lineTo(w / 2, h - 1.5)
      ..close();
    final pin = Path.combine(PathOperation.union, head, tip);

    canvas.drawPath(pin, Paint()..color = fill);
    canvas.drawPath(
      pin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black,
    );
    canvas.drawCircle(
      center,
      radius * 0.35,
      Paint()..color = fill == Colors.black ? Colors.white : Colors.black,
    );

    final image = await recorder.endRecording().toImage(
      (w * ratio).ceil(),
      (h * ratio).ceil(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(
      data!.buffer.asUint8List(),
      imagePixelRatio: ratio,
    );
  }
}
