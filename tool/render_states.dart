import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kaiwu_lab/engine/models/tech_more.dart';
import 'package:kaiwu_lab/engine/models/physics_batch3.dart';

/// 临时工具：渲染某些模型的特定状态，便于检查绘制效果。
///
/// 运行：flutter test tool/render_states.dart
Future<void> main() async {
  await _loadFont();
  final outDir = Directory('build/canvases');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  final gate = LogicGateModel();
  for (final g in [0.0, 1.0, 2.0]) {
    gate.setParam('gate', g);
    await _render(gate, '${outDir.path}/state-logic-${g.toInt()}.png');
  }
  final eye = EyeModel();
  for (final t in [0.0, 1.0, 2.0]) {
    eye.setParam('type', t);
    await _render(eye, '${outDir.path}/state-eye-${t.toInt()}.png');
  }
  final beam = BeamModel();
  for (final m in [0.0, 1.0, 2.0]) {
    beam.setParam('material', m);
    await _render(beam, '${outDir.path}/state-beam-${m.toInt()}.png');
  }
  stdout.writeln('状态画布已输出');
}

Future<void> _loadFont() async {
  final loader = FontLoader('KaiwuSans');
  final bytes = File('assets/fonts/KaiwuSans.ttf').readAsBytesSync();
  loader.addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> _render(Object model, String path) async {
  const width = 720.0;
  const height = 520.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, width, height),
    Paint()..color = const Color(0xFF1E2E48),
  );
  (model as dynamic).paint(canvas, const Size(width, height));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  image.dispose();
  picture.dispose();
}
