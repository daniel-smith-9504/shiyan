import 'models.dart';

/// 一份作业。
///
/// 原版「我的作业」是云端下发的老师作业；本产品不连服务器，
/// 因此作业由学生自己在本地组建：从错题本、实验配套题里挑题，
/// 组成一份可以反复练的作业单，并记录每道题的作答情况。
class Homework {
  Homework({
    required this.id,
    required this.title,
    required this.createdAt,
    this.subject,
    this.questionIds = const [],
    this.doneQuestionIds = const {},
    this.correctQuestionIds = const {},
    this.dueDate,
  });

  final String id;
  final String title;
  final DateTime createdAt;

  /// 作业涉及的学科，null 表示混合
  final Subject? subject;

  /// 作业包含的题目
  final List<String> questionIds;

  /// 已作答的题目
  final Set<String> doneQuestionIds;

  /// 答对的题目
  final Set<String> correctQuestionIds;

  /// 截止日期（可选）
  final DateTime? dueDate;

  int get totalCount => questionIds.length;

  int get doneCount => doneQuestionIds.length;

  int get correctCount =>
      correctQuestionIds.where((id) => questionIds.contains(id)).length;

  double get progress => totalCount == 0 ? 0 : doneCount / totalCount;

  double get accuracy => doneCount == 0 ? 0 : correctCount / doneCount;

  /// 是否全部完成
  bool get finished => totalCount > 0 && doneCount >= totalCount;

  /// 是否已过期
  bool get overdue =>
      dueDate != null && !finished && DateTime.now().isAfter(dueDate!);

  Homework copyWith({
    String? title,
    Subject? subject,
    List<String>? questionIds,
    Set<String>? doneQuestionIds,
    Set<String>? correctQuestionIds,
    DateTime? dueDate,
  }) =>
      Homework(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        subject: subject ?? this.subject,
        questionIds: questionIds ?? this.questionIds,
        doneQuestionIds: doneQuestionIds ?? this.doneQuestionIds,
        correctQuestionIds: correctQuestionIds ?? this.correctQuestionIds,
        dueDate: dueDate ?? this.dueDate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'subject': subject?.name,
        'questionIds': questionIds,
        'doneQuestionIds': doneQuestionIds.toList(),
        'correctQuestionIds': correctQuestionIds.toList(),
        'dueDate': dueDate?.millisecondsSinceEpoch,
      };

  factory Homework.fromJson(Map<String, dynamic> json) => Homework(
        id: json['id'] as String,
        title: json['title'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (json['createdAt'] as num?)?.toInt() ?? 0),
        subject: json['subject'] == null
            ? null
            : Subject.values.firstWhere(
                (s) => s.name == json['subject'],
                orElse: () => Subject.physics,
              ),
        questionIds:
            (json['questionIds'] as List? ?? const []).cast<String>(),
        doneQuestionIds:
            ((json['doneQuestionIds'] as List?) ?? const []).cast<String>().toSet(),
        correctQuestionIds: ((json['correctQuestionIds'] as List?) ?? const [])
            .cast<String>()
            .toSet(),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(json['dueDate'] as int),
      );
}
