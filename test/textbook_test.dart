import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/content/textbooks.dart';
import 'package:kaiwu_lab/domain/models.dart';
import 'package:kaiwu_lab/domain/textbook.dart';

void main() {
  group('教材章节', () {
    test('章节 id 唯一', () {
      final ids = Textbooks.all.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('章节引用的实验都必须存在', () {
      final allIds = Catalog.experiments.map((e) => e.id).toSet();
      for (final c in Textbooks.all) {
        for (final id in c.experimentIds) {
          expect(allIds.contains(id), isTrue,
              reason: '${c.textbook.label}《${c.title}》引用了不存在的实验 $id');
        }
      }
    });

    test('章节引用的实验学科必须一致', () {
      // 同一个知识点常同时出现在初中与高中课本里（如光合作用、溶液），
      // 因此允许章节跨学段复用实验，但学科必须对得上。
      for (final c in Textbooks.all) {
        for (final id in c.experimentIds) {
          final e = Catalog.byId(id)!;
          expect(e.subject, c.subject,
              reason: '${c.textbook.label}《${c.title}》引用了其他学科的实验 $id');
        }
      }
    });

    test('同一章内不重复引用同一实验', () {
      for (final c in Textbooks.all) {
        expect(c.experimentIds.toSet().length, c.experimentIds.length,
            reason: '${c.textbook.label}《${c.title}》内有重复实验');
      }
    });

    test('每个教材版本至少有一个学科可用', () {
      for (final t in Textbook.values) {
        if (t == Textbook.general) continue;
        final has = Subject.values.any((s) =>
            GradeStage.values.any((st) => Textbooks.hasChapters(t, s, st)));
        expect(has, isTrue, reason: '${t.label} 没有配置任何章节');
      }
    });

    test('按册次分组能覆盖该学科全部章节', () {
      for (final t in Textbook.values) {
        for (final s in Subject.values) {
          for (final st in GradeStage.values) {
            final chapters = Textbooks.chaptersOf(t, s, st);
            if (chapters.isEmpty) continue;
            final volumes = Textbooks.volumesOf(t, s, st);
            final grouped =
                chapters.where((c) => volumes.contains(c.volume)).length;
            expect(grouped, chapters.length);
          }
        }
      }
    });

    test('未被教材收录的实验可以统计出来', () {
      final allIds = Catalog.experiments.map((e) => e.id).toList();
      final unmapped = Textbooks.unmappedExperimentIds(allIds);
      // 允许存在未收录实验（科技与拓展内容），但数量应可控
      expect(unmapped.length, lessThan(allIds.length));
    });

    test('人教版初中物理覆盖全部主要章节', () {
      final chapters = Textbooks.chaptersOf(
          Textbook.renjiao, Subject.physics, GradeStage.junior);
      expect(chapters.length, greaterThanOrEqualTo(20));
      final ids =
          chapters.expand((c) => c.experimentIds).toSet();
      expect(ids.length, greaterThanOrEqualTo(40));
    });
  });
}
