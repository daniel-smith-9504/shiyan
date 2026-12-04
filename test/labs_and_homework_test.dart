import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/content/labs.dart';
import 'package:kaiwu_lab/content/modules.dart';
import 'package:kaiwu_lab/domain/homework.dart';
import 'package:kaiwu_lab/domain/models.dart';

void main() {
  group('实验室入口', () {
    test('共 15 个实验室', () {
      expect(ContentLabs.all.length, 15);
    });

    test('实验室 id 不重复', () {
      final ids = ContentLabs.all.map((l) => l.id).toSet();
      expect(ids.length, ContentLabs.all.length);
    });

    test('每个实验室引用的模块都存在', () {
      for (final lab in ContentLabs.all) {
        expect(lab.moduleIds, isNotEmpty, reason: '${lab.title} 没有关联模块');
        for (final id in lab.moduleIds) {
          expect(ContentModules.byId(id), isNotNull,
              reason: '${lab.title} 引用了不存在的模块 $id');
        }
      }
    });

    test('每个实验室下都有实验', () {
      for (final lab in ContentLabs.all) {
        final list = Catalog.experimentsOfModules(lab.moduleIds);
        expect(list, isNotEmpty, reason: '${lab.title} 下没有实验');
      }
    });

    test('覆盖原版的五个缺失实验室', () {
      const expected = {
        '有机实验室',
        '近代实验室',
        '科学实验室',
        '家庭实验室',
        '体育运动实验室',
      };
      final titles = ContentLabs.all.map((l) => l.title).toSet();
      expect(titles.containsAll(expected), isTrue,
          reason: '缺少实验室：${expected.difference(titles)}');
    });

    test('按 id 查找实验室', () {
      final lab = ContentLabs.byId('lab-mech');
      expect(lab, isNotNull);
      expect(lab!.title, '受力实验室');
      expect(ContentLabs.byId('not-exist'), isNull);
    });
  });

  group('学段与学科', () {
    test('学段包含小学', () {
      expect(GradeStage.values.map((s) => s.label), contains('小学'));
    });

    test('学科包含科学', () {
      expect(Subject.values.map((s) => s.label), contains('科学'));
    });

    test('小学学段有科学学科的实验', () {
      final list = Catalog.experiments
          .where((e) => e.stage == GradeStage.primary)
          .toList();
      expect(list, isNotEmpty);
      expect(list.every((e) => e.subject == Subject.science), isTrue);
    });

    test('科学学科的实验覆盖五个方向', () {
      final ids = Catalog.experiments
          .where((e) => e.subject == Subject.science)
          .map((e) => e.moduleId)
          .toSet();
      expect(ids, containsAll(['sci-primary', 'sci-modern', 'sci-general',
        'sci-life', 'sci-sport']));
    });

    test('有机化学模块有实验', () {
      expect(Catalog.experimentsOf('chem-organic'), isNotEmpty);
    });
  });

  group('我的作业', () {
    test('进度与正确率统计正确', () {
      final hw = Homework(
        id: 'hw-1',
        title: '测试作业',
        createdAt: DateTime.now(),
        questionIds: const ['q1', 'q2', 'q3', 'q4'],
        doneQuestionIds: const {'q1', 'q2'},
        correctQuestionIds: const {'q1'},
      );
      expect(hw.totalCount, 4);
      expect(hw.doneCount, 2);
      expect(hw.correctCount, 1);
      expect(hw.progress, 0.5);
      expect(hw.accuracy, 0.5);
      expect(hw.finished, isFalse);
    });

    test('全部作答后视为完成', () {
      final hw = Homework(
        id: 'hw-2',
        title: '测试作业',
        createdAt: DateTime.now(),
        questionIds: const ['q1', 'q2'],
        doneQuestionIds: const {'q1', 'q2'},
        correctQuestionIds: const {'q1'},
      );
      expect(hw.finished, isTrue);
      expect(hw.progress, 1.0);
    });

    test('空作业进度为零且不算完成', () {
      final hw = Homework(
        id: 'hw-3',
        title: '空作业',
        createdAt: DateTime.now(),
      );
      expect(hw.progress, 0);
      expect(hw.finished, isFalse);
    });

    test('序列化后再解析数据一致', () {
      final hw = Homework(
        id: 'hw-4',
        title: '力学作业',
        createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        subject: Subject.physics,
        questionIds: const ['q1', 'q2'],
        doneQuestionIds: const {'q1'},
        correctQuestionIds: const {'q1'},
        dueDate: DateTime.fromMillisecondsSinceEpoch(1700000009000),
      );
      final restored = Homework.fromJson(hw.toJson());
      expect(restored.id, 'hw-4');
      expect(restored.title, '力学作业');
      expect(restored.subject, Subject.physics);
      expect(restored.questionIds, ['q1', 'q2']);
      expect(restored.doneQuestionIds, {'q1'});
      expect(restored.correctQuestionIds, {'q1'});
      expect(restored.dueDate, hw.dueDate);
    });
  });
}
