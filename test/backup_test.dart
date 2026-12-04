import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/core/backup.dart';
import 'package:kaiwu_lab/domain/diy.dart';
import 'package:kaiwu_lab/domain/homework.dart';
import 'package:kaiwu_lab/domain/models.dart';
import 'package:kaiwu_lab/domain/plan.dart';

Backup _sample() => Backup(
      profile: Profile(nickname: '小明', grade: 8, stage: GradeStage.junior),
      progress: {
        'phy-lever': ExperimentProgress(
          stepsDone: 3,
          stepsTotal: 4,
          completed: false,
          simSeconds: 12.5,
          bestScore: 88,
          lastPlayedAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        ),
      },
      attempts: [
        Attempt(
          questionId: 'q-1',
          correct: true,
          at: DateTime.fromMillisecondsSinceEpoch(1700000001000),
          userAnswer: 'A',
        ),
      ],
      bookmarks: [
        Bookmark(
          experimentId: 'phy-lever',
          at: DateTime.fromMillisecondsSinceEpoch(1700000002000),
        ),
      ],
      papers: [
        ExamPaper(
          id: 'paper-1',
          title: '力学小测',
          subject: Subject.physics,
          questionIds: const ['q-1', 'q-2'],
          createdAt: DateTime.fromMillisecondsSinceEpoch(1700000003000),
          durationMinutes: 20,
          score: 90,
          finished: true,
        ),
      ],
      diyExperiments: [
        DiyExperiment(
          id: 'diy-1',
          name: '我的小电路',
          parts: const ['battery', 'resistor', 'lamp'],
          createdAt: DateTime.fromMillisecondsSinceEpoch(1700000004000),
          note: '串联两个负载',
        ),
      ],
      plans: [
        StudyPlan(
          id: 'plan-1',
          title: '期中复习',
          createdAt: DateTime.fromMillisecondsSinceEpoch(1700000005000),
          tasks: const [
            PlanTask(id: 't-1', title: '做杠杆实验', experimentId: 'phy-lever'),
          ],
          days: 7,
        ),
      ],
      homeworks: [
        Homework(
          id: 'hw-1',
          title: '力学错题订正',
          createdAt: DateTime.fromMillisecondsSinceEpoch(1700000005500),
          subject: Subject.physics,
          questionIds: const ['q-1', 'q-2'],
          doneQuestionIds: const {'q-1'},
          correctQuestionIds: const {'q-1'},
        ),
      ],
      soundEnabled: false,
      exportedAt: DateTime.fromMillisecondsSinceEpoch(1700000006000),
    );

void main() {
  group('学习记录备份', () {
    test('导出再导入，数据完全一致', () {
      final original = _sample();
      final restored = Backup.decode(original.encode());

      expect(restored.profile.nickname, '小明');
      expect(restored.profile.grade, 8);
      expect(restored.profile.stage, GradeStage.junior);

      expect(restored.progress.length, 1);
      final p = restored.progress['phy-lever']!;
      expect(p.stepsDone, 3);
      expect(p.stepsTotal, 4);
      expect(p.completed, isFalse);
      expect(p.bestScore, 88);

      expect(restored.attempts.length, 1);
      expect(restored.attempts.first.correct, isTrue);
      expect(restored.attempts.first.userAnswer, 'A');

      expect(restored.bookmarks.length, 1);
      expect(restored.bookmarks.first.experimentId, 'phy-lever');

      expect(restored.papers.length, 1);
      expect(restored.papers.first.questionIds, ['q-1', 'q-2']);
      expect(restored.papers.first.finished, isTrue);

      expect(restored.diyExperiments.length, 1);
      expect(restored.diyExperiments.first.parts, ['battery', 'resistor', 'lamp']);

      expect(restored.plans.length, 1);
      expect(restored.plans.first.tasks.length, 1);

      expect(restored.homeworks.length, 1);
      expect(restored.homeworks.first.questionIds, ['q-1', 'q-2']);
      expect(restored.homeworks.first.doneQuestionIds, {'q-1'});
      expect(restored.homeworks.first.correctQuestionIds, {'q-1'});
      expect(restored.homeworks.first.subject, Subject.physics);

      expect(restored.soundEnabled, isFalse);
    });

    test('非本应用的备份会被拒绝', () {
      expect(
        () => Backup.decode('{"app":"other_app","version":1,"data":{}}'),
        throwsFormatException,
      );
    });

    test('格式损坏的备份会被拒绝', () {
      expect(() => Backup.decode('这不是 JSON'), throwsFormatException);
      expect(() => Backup.decode('[1,2,3]'), throwsFormatException);
    });

    test('缺少字段的备份能容错解析', () {
      final restored = Backup.decode(
          '{"app":"kaiwu_lab","version":1,"data":{"soundEnabled":true}}');
      expect(restored.progress, isEmpty);
      expect(restored.attempts, isEmpty);
      expect(restored.soundEnabled, isTrue);
    });

    test('备份文件名带日期后缀', () {
      final name = Backup.suggestFilename();
      expect(name, startsWith('kaiwu_lab_backup_'));
      expect(name, endsWith('.json'));
    });
  });
}
