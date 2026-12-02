// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';

/// 打印每个实验模型的控件、按钮与快照 key，便于编写可达性脚本
void main() {
  test('dump', () {
    for (final exp in Catalog.experiments) {
      final factory = exp.modelFactory;
      if (factory == null) continue;
      final m = factory() as dynamic;
      final controls = (m.controls as List)
          .map((c) => '${c.key}[${c.min}~${c.max}]默认${c.value}')
          .join(' ');
      final actions =
          (m.actions as List).map((a) => a.label).join(' | ');
      final snap = m.snapshot as dynamic;
      final nums = (snap.numbers as Map).keys.join(',');
      final txts = (snap.texts as Map).keys.join(',');
      print('== ${exp.id}');
      print('   控件: $controls');
      print('   按钮: $actions');
      print('   数字key: $nums');
      print('   文本key: $txts');
    }
  });
}
