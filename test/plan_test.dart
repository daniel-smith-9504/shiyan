import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/domain/plan.dart';

StudyPlan _plan(int taskCount, int days) {
  return StudyPlan(
    id: 'p1',
    title: '计划',
    createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    startDate: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    days: days,
    tasks: [
      for (var i = 0; i < taskCount; i++)
        PlanTask(id: 't$i', title: '任务 $i', experimentId: 'phy-pendulum'),
    ],
  );
}

void main() {
  group('计划进度', () {
    test('空计划进度为 0', () {
      final p = _plan(0, 7);
      expect(p.progress, 0);
      expect(p.finished, isFalse);
    });

    test('全部完成时进度为 1 且 finished', () {
      var p = _plan(4, 7);
      final tasks = [
        for (final t in p.tasks)
          t.copyWith(done: true, doneAt: DateTime.fromMillisecondsSinceEpoch(1)),
      ];
      p = p.copyWith(tasks: tasks);
      expect(p.progress, 1);
      expect(p.finished, isTrue);
      expect(p.doneCount, 4);
    });

    test('部分完成时进度按比例', () {
      var p = _plan(4, 7);
      final tasks = [...p.tasks];
      tasks[0] = tasks[0].copyWith(done: true);
      p = p.copyWith(tasks: tasks);
      expect(p.progress, closeTo(0.25, 1e-9));
      expect(p.finished, isFalse);
    });
  });

  group('按天分组', () {
    test('任务按天均匀分布', () {
      final p = _plan(7, 7);
      final byDay = p.tasksByDay();
      expect(p.tasksPerDay, 1);
      expect(byDay.length, 7);
      expect(byDay[0]!.length, 1);
      expect(byDay[6]!.length, 1);
    });

    test('任务多于天数时每天多组', () {
      final p = _plan(10, 7);
      final byDay = p.tasksByDay();
      expect(p.tasksPerDay, 2);
      // 10 个任务每天 2 个，占满 5 天
      expect(byDay.length, 5);
      expect(byDay[0]!.length, 2);
      expect(byDay[4]!.length, 2);
    });

    test('所有任务都被分配到某一天', () {
      final p = _plan(13, 7);
      final byDay = p.tasksByDay();
      final total = byDay.values.fold<int>(0, (a, l) => a + l.length);
      expect(total, 13);
    });
  });

  group('序列化', () {
    test('计划往返一致', () {
      final p = _plan(3, 7);
      final back = StudyPlan.fromJson(p.toJson());
      expect(back.id, p.id);
      expect(back.title, p.title);
      expect(back.days, p.days);
      expect(back.tasks.length, p.tasks.length);
      expect(back.tasks.first.id, p.tasks.first.id);
      expect(back.tasks.first.experimentId, p.tasks.first.experimentId);
    });

    test('任务往返一致（含完成状态）', () {
      final t = PlanTask(
        id: 't1',
        title: '做实验',
        experimentId: 'phy-pendulum',
        questionIds: const ['q1', 'q2'],
        done: true,
        doneAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
      final back = PlanTask.fromJson(t.toJson());
      expect(back.done, isTrue);
      expect(back.questionIds, ['q1', 'q2']);
      expect(back.doneAt!.millisecondsSinceEpoch,
          t.doneAt!.millisecondsSinceEpoch);
    });

    test('未完成任务的 doneAt 为 null', () {
      final t = PlanTask(id: 't1', title: 'x');
      final back = PlanTask.fromJson(t.toJson());
      expect(back.done, isFalse);
      expect(back.doneAt, isNull);
    });
  });
}
