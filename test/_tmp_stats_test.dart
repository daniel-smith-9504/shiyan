import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/content/modules.dart';

void main() {
  test('stats', () {
    final exps = Catalog.experiments;
    final steps = exps.fold<int>(0, (a, e) => a + e.steps.length);
    final qs = Catalog.allQuestions;
    final bySubject = <String, int>{};
    for (final e in exps) {
      bySubject[e.subject.name] = (bySubject[e.subject.name] ?? 0) + 1;
    }
    final byStage = <String, int>{};
    for (final e in exps) {
      byStage[e.stage.name] = (byStage[e.stage.name] ?? 0) + 1;
    }
    // ignore: avoid_print
    print('STATS>> 实验=${exps.length} 步骤=$steps 题目=${qs.length} 模块=${ContentModules.all.length}');
    // ignore: avoid_print
    print('STATS>> 学科=$bySubject');
    // ignore: avoid_print
    print('STATS>> 学段=$byStage');
  });
}
