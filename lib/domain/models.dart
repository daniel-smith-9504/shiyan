import 'package:material_ui/material_ui.dart';

/// 学段
enum GradeStage {
  primary('小学'),
  junior('初中'),
  senior('高中');

  const GradeStage(this.label);

  final String label;
}

/// 学科
enum Subject {
  physics('物理', Color(0xFF4C8DFF)),
  chemistry('化学', Color(0xFFFFB020)),
  biology('生物', Color(0xFF3DDC97)),
  mathematics('数学', Color(0xFF7C6BFF)),
  technology('科技', Color(0xFFB07CFF)),
  science('科学', Color(0xFF00C2A8));

  const Subject(this.label, this.color);

  final String label;
  final Color color;
}

/// 年级：0 表示不区分
class Grade {
  const Grade(this.value);

  final int value;

  static const List<Grade> all = [
    Grade(7),
    Grade(8),
    Grade(9),
    Grade(10),
    Grade(11),
    Grade(12),
  ];
}

/// 实验类型
enum ExperimentKind {
  explore('探究'),
  measure('测量'),
  design('设计'),
  analyze('分析');

  const ExperimentKind(this.label);

  final String label;
}

/// 曲线上的一个点
class SeriesPoint {
  const SeriesPoint(this.x, this.y);

  final double x;
  final double y;
}

/// 一次仿真的快照
class SimSnapshot {
  const SimSnapshot({
    this.numbers = const {},
    this.texts = const {},
    this.series = const [],
  });

  /// 数值读数
  final Map<String, double> numbers;

  /// 文本读数 / 结论
  final Map<String, String> texts;

  /// 曲线数据
  final List<SeriesPoint> series;

  double number(String key) => numbers[key] ?? 0;

  String text(String key) => texts[key] ?? '';
}

/// 实验步骤
class ExperimentStep {
  const ExperimentStep({
    required this.title,
    required this.prompt,
    this.detail,
    this.hint,
    this.done,
  });

  final String title;

  /// 引导语
  final String prompt;

  /// 知识点补充
  final String? detail;

  /// 操作提示
  final String? hint;

  /// 完成判定：返回 true 表示该步骤已达成
  final bool Function(SimSnapshot snapshot)? done;
}

/// 题目类型
enum QuestionType {
  singleChoice('单选'),
  multipleChoice('多选'),
  trueFalse('判断'),
  fillBlank('填空'),
  numeric('计算');

  const QuestionType(this.label);

  final String label;
}

/// 题目
class Question {
  const Question({
    required this.id,
    required this.stem,
    required this.type,
    this.options = const [],
    this.answerIndexes = const [],
    this.answerText = '',
    this.explanation = '',
    this.tolerance = 0.05,
    this.difficulty = 1,
    this.knowledgeTag = '',
    this.experimentId,
  });

  final String id;
  final String stem;
  final QuestionType type;
  final List<String> options;

  /// 选择题的正确答案下标
  final List<int> answerIndexes;

  /// 填空 / 计算题的答案文本
  final String answerText;
  final String explanation;

  /// 数值题允许的相对误差
  final double tolerance;

  /// 难度 1~3
  final int difficulty;
  final String knowledgeTag;
  final String? experimentId;

  /// 答案的可读形式
  String get answerLabel {
    switch (type) {
      case QuestionType.singleChoice:
      case QuestionType.multipleChoice:
      case QuestionType.trueFalse:
        final idx = answerIndexes;
        if (idx.isEmpty) return '—';
        return idx.map((i) => options[i]).join('、');
      case QuestionType.fillBlank:
      case QuestionType.numeric:
        return answerText;
    }
  }
}

/// 实验
class Experiment {
  const Experiment({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subject,
    required this.stage,
    required this.grades,
    required this.moduleId,
    required this.kind,
    required this.objectives,
    required this.instruments,
    required this.steps,
    required this.durationMinutes,
    required this.knowledge,
    required this.tags,
    this.questions = const [],
    this.modelFactory,
  });

  final String id;
  final String title;
  final String subtitle;
  final Subject subject;
  final GradeStage stage;

  /// 适用年级（0 表示通用）
  final List<int> grades;
  final String moduleId;
  final ExperimentKind kind;
  final List<String> objectives;
  final List<String> instruments;
  final List<ExperimentStep> steps;
  final int durationMinutes;
  final List<String> knowledge;
  final List<String> tags;
  final List<Question> questions;

  /// 仿真模型工厂
  final dynamic Function()? modelFactory;
}

/// 知识模块
class ModuleNode {
  const ModuleNode({
    required this.id,
    required this.title,
    required this.subject,
    required this.stage,
    this.description = '',
  });

  final String id;
  final String title;
  final Subject subject;
  final GradeStage stage;
  final String description;
}

/// 实验学习进度
class ExperimentProgress {
  ExperimentProgress({
    this.stepsDone = 0,
    this.stepsTotal = 0,
    this.completed = false,
    this.simSeconds = 0,
    this.bestScore,
    this.lastPlayedAt,
  });

  int stepsDone;
  int stepsTotal;
  bool completed;
  double simSeconds;
  double? bestScore;
  DateTime? lastPlayedAt;

  double get ratio => stepsTotal == 0 ? 0 : stepsDone / stepsTotal;

  Map<String, dynamic> toJson() => {
        'stepsDone': stepsDone,
        'stepsTotal': stepsTotal,
        'completed': completed,
        'simSeconds': simSeconds,
        'bestScore': bestScore,
        'lastPlayedAt': lastPlayedAt?.millisecondsSinceEpoch,
      };

  factory ExperimentProgress.fromJson(Map<String, dynamic> json) {
    final ts = json['lastPlayedAt'];
    return ExperimentProgress(
      stepsDone: (json['stepsDone'] as num?)?.toInt() ?? 0,
      stepsTotal: (json['stepsTotal'] as num?)?.toInt() ?? 0,
      completed: json['completed'] as bool? ?? false,
      simSeconds: (json['simSeconds'] as num?)?.toDouble() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toDouble(),
      lastPlayedAt:
          ts == null ? null : DateTime.fromMillisecondsSinceEpoch(ts as int),
    );
  }
}

/// 一次答题记录
class Attempt {
  Attempt({
    required this.questionId,
    required this.correct,
    required this.at,
    this.userAnswer,
    this.experimentId,
  });

  final String questionId;
  final bool correct;
  final DateTime at;
  final String? userAnswer;
  final String? experimentId;

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'correct': correct,
        'at': at.millisecondsSinceEpoch,
        'userAnswer': userAnswer,
        'experimentId': experimentId,
      };

  factory Attempt.fromJson(Map<String, dynamic> json) => Attempt(
        questionId: json['questionId'] as String,
        correct: json['correct'] as bool? ?? false,
        at: DateTime.fromMillisecondsSinceEpoch(
            (json['at'] as num?)?.toInt() ?? 0),
        userAnswer: json['userAnswer'] as String?,
        experimentId: json['experimentId'] as String?,
      );
}

/// 收藏项
class Bookmark {
  const Bookmark({
    required this.experimentId,
    required this.at,
  });

  final String experimentId;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'experimentId': experimentId,
        'at': at.millisecondsSinceEpoch,
      };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
        experimentId: json['experimentId'] as String,
        at: DateTime.fromMillisecondsSinceEpoch(
            (json['at'] as num?)?.toInt() ?? 0),
      );
}

/// 会员权益。
///
/// 本产品**没有付费点**：每一项都是 0 元且已解锁，
/// 保留这个结构只是为了与同类应用的信息架构保持一致。
class Entitlement {
  const Entitlement({
    required this.id,
    required this.title,
    required this.description,
    this.icon,
    this.originalPrice = 0,
    this.unlocked = true,
  });

  final String id;
  final String title;
  final String description;
  final IconData? icon;

  /// 原价，永远是 0
  final double originalPrice;

  /// 是否已解锁，永远是 true
  final bool unlocked;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'originalPrice': originalPrice,
        'unlocked': unlocked,
      };

  factory Entitlement.fromJson(Map<String, dynamic> json) => Entitlement(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        originalPrice: (json['originalPrice'] as num?)?.toDouble() ?? 0,
        unlocked: json['unlocked'] as bool? ?? true,
      );
}

/// 用户档案
class Profile {
  Profile({
    this.nickname = '同学',
    this.grade = 0,
    this.stage = GradeStage.junior,
    Set<Subject>? subjects,
    DateTime? createdAt,
  })  : subjects = subjects ?? {Subject.physics, Subject.chemistry},
        createdAt = createdAt ?? DateTime.now();

  String nickname;
  int grade;
  GradeStage stage;
  Set<Subject> subjects;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'grade': grade,
        'stage': stage.name,
        'subjects': subjects.map((e) => e.name).toList(),
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        nickname: json['nickname'] as String? ?? '同学',
        grade: (json['grade'] as num?)?.toInt() ?? 0,
        stage: GradeStage.values.firstWhere(
          (e) => e.name == json['stage'],
          orElse: () => GradeStage.junior,
        ),
        subjects: ((json['subjects'] as List?) ?? const [])
            .map((e) => Subject.values.firstWhere(
                  (s) => s.name == e,
                  orElse: () => Subject.physics,
                ))
            .toSet(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (json['createdAt'] as num?)?.toInt() ?? 0),
      );
}

/// 试卷
class ExamPaper {
  const ExamPaper({
    required this.id,
    required this.title,
    required this.subject,
    required this.questionIds,
    required this.createdAt,
    required this.durationMinutes,
    this.score,
    this.finished = false,
    this.wrongIds = const [],
  });

  final String id;
  final String title;
  final Subject subject;
  final List<String> questionIds;
  final DateTime createdAt;
  final int durationMinutes;
  final double? score;
  final bool finished;
  final List<String> wrongIds;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject.name,
        'questionIds': questionIds,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'durationMinutes': durationMinutes,
        'score': score,
        'finished': finished,
        'wrongIds': wrongIds,
      };

  factory ExamPaper.fromJson(Map<String, dynamic> json) => ExamPaper(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: Subject.values.firstWhere(
          (e) => e.name == json['subject'],
          orElse: () => Subject.physics,
        ),
        questionIds:
            ((json['questionIds'] as List?) ?? const []).cast<String>(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (json['createdAt'] as num?)?.toInt() ?? 0),
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 20,
        score: (json['score'] as num?)?.toDouble(),
        finished: json['finished'] as bool? ?? false,
        wrongIds: ((json['wrongIds'] as List?) ?? const []).cast<String>(),
      );
}
