/// 学习计划中的一个任务条目
class PlanTask {
  const PlanTask({
    required this.id,
    required this.title,
    this.experimentId,
    this.questionIds = const [],
    this.done = false,
    this.doneAt,
  });

  final String id;
  final String title;

  /// 关联的实验（做完实验即完成该任务）
  final String? experimentId;

  /// 关联的练习题
  final List<String> questionIds;

  final bool done;
  final DateTime? doneAt;

  PlanTask copyWith({
    bool? done,
    DateTime? doneAt,
    List<String>? questionIds,
  }) =>
      PlanTask(
        id: id,
        title: title,
        experimentId: experimentId,
        questionIds: questionIds ?? this.questionIds,
        done: done ?? this.done,
        doneAt: doneAt ?? this.doneAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'experimentId': experimentId,
        'questionIds': questionIds,
        'done': done,
        'doneAt': doneAt?.millisecondsSinceEpoch,
      };

  factory PlanTask.fromJson(Map<String, dynamic> json) => PlanTask(
        id: json['id'] as String,
        title: json['title'] as String,
        experimentId: json['experimentId'] as String?,
        questionIds:
            (json['questionIds'] as List? ?? const []).cast<String>(),
        done: json['done'] as bool? ?? false,
        doneAt: json['doneAt'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                (json['doneAt'] as num).toInt()),
      );
}

/// 一份学习计划
class StudyPlan {
  const StudyPlan({
    required this.id,
    required this.title,
    required this.createdAt,
    this.tasks = const [],
    this.startDate,
    this.days = 7,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final List<PlanTask> tasks;

  /// 计划开始日期
  final DateTime? startDate;

  /// 计划持续天数
  final int days;

  int get doneCount => tasks.where((t) => t.done).length;

  int get totalCount => tasks.length;

  double get progress => totalCount == 0 ? 0 : doneCount / totalCount;

  /// 计划是否已结束（所有任务完成）
  bool get finished => totalCount > 0 && doneCount == totalCount;

  /// 按天分组的任务：第 0 天为开始当天
  Map<int, List<PlanTask>> tasksByDay() {
    final result = <int, List<PlanTask>>{};
    for (var i = 0; i < tasks.length; i++) {
      final day = (i / tasksPerDay).floor();
      result.putIfAbsent(day, () => []).add(tasks[i]);
    }
    return result;
  }

  /// 每天安排的任务数
  int get tasksPerDay {
    if (tasks.isEmpty) return 1;
    return (tasks.length / days).ceil().clamp(1, tasks.length);
  }

  StudyPlan copyWith({List<PlanTask>? tasks}) => StudyPlan(
        id: id,
        title: title,
        createdAt: createdAt,
        tasks: tasks ?? this.tasks,
        startDate: startDate,
        days: days,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'startDate': startDate?.millisecondsSinceEpoch,
        'days': days,
      };

  factory StudyPlan.fromJson(Map<String, dynamic> json) => StudyPlan(
        id: json['id'] as String,
        title: json['title'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (json['createdAt'] as num?)?.toInt() ?? 0),
        tasks: (json['tasks'] as List? ?? const [])
            .map((e) => PlanTask.fromJson(e as Map<String, dynamic>))
            .toList(),
        startDate: json['startDate'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                (json['startDate'] as num).toInt()),
        days: (json['days'] as num?)?.toInt() ?? 7,
      );
}
