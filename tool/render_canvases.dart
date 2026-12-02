import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/domain/sim_base.dart';

/// 把每个实验的仿真画布渲染成 PNG，便于人工检查绘制效果。
///
/// 运行：flutter test tool/render_canvases.dart
/// 输出：build/canvases/<实验id>.png
Future<void> main() async {
  await _loadFont();
  final outDir = Directory('build/canvases');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  for (final exp in Catalog.experiments) {
    final factory = exp.modelFactory;
    if (factory == null) continue;
    final model = factory() as SimModel;
    // 步进若干帧，让动画处于中间态
    for (var i = 0; i < 30; i++) {
      model.step(1 / 60);
      model.stepTime(1 / 60);
    }
    await _render(model, '${outDir.path}/${exp.id}.png');
    stdout.writeln('渲染完成 ${exp.id}.png');
  }
  stdout.writeln('全部画布已输出到 ${outDir.path}');
}

/// 加载项目内置的中文字体，否则画布上的文字会渲染成方块
Future<void> _loadFont() async {
  final loader = FontLoader('KaiwuSans');
  final bytes = File('assets/fonts/KaiwuSans.ttf').readAsBytesSync();
  loader.addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> _render(SimModel model, String path) async {
  const width = 720.0;
  const height = 520.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, width, height),
    Paint()..color = const Color(0xFF1E2E48),
  );
  model.paint(canvas, const Size(width, height));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  image.dispose();
  picture.dispose();
}
