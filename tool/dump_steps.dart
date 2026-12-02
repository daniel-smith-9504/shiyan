// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';

/// 打印每个实验的步骤条件与模型控制项，便于编写可达性脚本
void main() {
  test('dump', () {
    for (final exp in Catalog.experiments) {
      final factory = exp.modelFactory;
      if (factory == null) {
        print('${exp.id}: 无模型');
        continue;
      }
      final m = factory() as dynamic;
      final controls = (m.controls as List)
          .map((c) => '${c.key}[${c.min}~${c.max}]默认${c.value}')
          .join(' ');
      final actions =
          (m.actions as List).map((a) => a.label).join(' | ');
      print('== ${exp.id} 控件: $controls  按钮: $actions');
      for (var i = 0; i < exp.steps.length; i++) {
        final s = exp.steps[i];
        print('   ${i + 1}. ${s.title} / ${s.prompt}');
      }
    }
  });
}
