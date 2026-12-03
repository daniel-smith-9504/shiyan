// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';

void main() {
  test('统计', () {
    final exps = Catalog.experiments;
    var questions = 0;
    var steps = 0;
    var sims = 0;
    for (final e in exps) {
      questions += e.questions.length;
      steps += e.steps.length;
      if (e.modelFactory != null) sims++;
    }
    print('实验数：${exps.length}（含仿真装置 $sims 个）');
    print('步骤数：$steps');
    print('题目数：$questions');
    final byModule = <String, int>{};
    for (final e in exps) {
      byModule[e.moduleId] = (byModule[e.moduleId] ?? 0) + 1;
    }
    print('按模块：$byModule');
  });
}
