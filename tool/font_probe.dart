import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> main() async {
  final loader = FontLoader('KaiwuSans');
  final bytes = File('assets/fonts/KaiwuSans.ttf').readAsBytesSync();
  loader.addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 700, 220));
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 700, 220),
    Paint()..color = const Color(0xFF16233A),
  );
  final samples = [
    '℃ 摄氏度 25℃',
    '°C 度 25°C',
    '×÷→↓↑·—√∝Ωμ₂₃',
    '密度 ρ 浮力 F浮 斜面',
  ];
  var y = 30.0;
  for (final s in samples) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: const TextStyle(
          color: Color(0xFFE8EEF7),
          fontSize: 22,
          fontFamily: 'KaiwuSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(20, y));
    y += 45;
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(700, 220);
  final bytesOut = await image.toByteData(format: ui.ImageByteFormat.png);
  File('build/font_probe.png').writeAsBytesSync(bytesOut!.buffer.asUint8List());
  picture.dispose();
  image.dispose();
}
