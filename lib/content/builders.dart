import '../domain/models.dart';

/// 步骤构造器
class StepBuilder {
  StepBuilder(this.title, this.prompt);

  final String title;
  final String prompt;
  String? detail;
  String? hint;
  bool Function(SimSnapshot snapshot)? done;

  StepBuilder withDetail(String v) {
    detail = v;
    return this;
  }

  StepBuilder withHint(String v) {
    hint = v;
    return this;
  }

  /// 完成条件：[key] 达到 [value]（含容差）
  StepBuilder when(String key, double value, {double tolerance = 0.02}) {
    done = (s) {
      if (!s.numbers.containsKey(key)) return false;
      return (s.numbers[key]! - value).abs() <=
          (value.abs() * tolerance + 1e-9);
    };
    return this;
  }

  /// 完成条件：[key] 达到 [value]，容差为绝对值
  StepBuilder whenNear(String key, double value, double tolerance) {
    done = (s) {
      if (!s.numbers.containsKey(key)) return false;
      return (s.numbers[key]! - value).abs() <= tolerance;
    };
    return this;
  }

  /// 完成条件：多个读数同时达到目标值
  ///
  /// 与连续调用 [when] 不同，这里的条件是「与」的关系。
  StepBuilder whenAll(List<(String, double)> targets) {
    done = (s) {
      for (final (key, value) in targets) {
        if (!s.numbers.containsKey(key)) return false;
        final tolerance = value.abs() * 0.02 + 1e-9;
        if ((s.numbers[key]! - value).abs() > tolerance) return false;
      }
      return true;
    };
    return this;
  }

  /// 完成条件：[key] 大于等于 [value]
  StepBuilder atLeast(String key, double value) {
    done = (s) => (s.numbers[key] ?? double.negativeInfinity) >= value;
    return this;
  }

  /// 完成条件：[key] 小于等于 [value]
  StepBuilder atMost(String key, double value) {
    done = (s) => (s.numbers[key] ?? double.infinity) <= value;
    return this;
  }

  /// 文本条件
  StepBuilder whenText(String key, bool Function(String value) test) {
    done = (s) => s.texts.containsKey(key) && test(s.texts[key]!);
    return this;
  }

  StepBuilder whenDone(bool Function(SimSnapshot s) test) {
    done = test;
    return this;
  }

  ExperimentStep build() => ExperimentStep(
        title: title,
        prompt: prompt,
        detail: detail,
        hint: hint,
        done: done,
      );
}

/// 题目构造器
class QuestionBuilder {
  QuestionBuilder(this.stem, this.type);

  final String stem;
  final QuestionType type;
  List<String> options = [];
  List<int> answers = [];
  String answerText = '';
  String explanation = '';
  double tolerance = 0.05;
  int difficulty = 1;
  String tag = '';
  String? experimentId;

  QuestionBuilder choice(List<String> opts, List<int> correct, {String? why}) {
    options = opts;
    answers = correct;
    if (why != null) explanation = why;
    return this;
  }

  QuestionBuilder multi(List<String> opts, List<int> correct, {String? why}) {
    options = opts;
    answers = correct;
    if (why != null) explanation = why;
    return this;
  }

  QuestionBuilder judge(bool correct, {String? why}) {
    options = const ['正确', '错误'];
    answers = [correct ? 0 : 1];
    if (why != null) explanation = why;
    return this;
  }

  QuestionBuilder fill(String answer, {String? why}) {
    answerText = answer;
    if (why != null) explanation = why;
    return this;
  }

  QuestionBuilder numeric(String answer, {double tol = 0.05, String? why}) {
    answerText = answer;
    tolerance = tol;
    if (why != null) explanation = why;
    return this;
  }

  QuestionBuilder level(int d) {
    difficulty = d;
    return this;
  }

  QuestionBuilder knowledge(String t) {
    tag = t;
    return this;
  }

  QuestionBuilder forExperiment(String id) {
    experimentId = id;
    return this;
  }

  Question build(String id) => Question(
        id: id,
        stem: stem,
        type: type,
        options: options,
        answerIndexes: answers,
        answerText: answerText,
        explanation: explanation,
        tolerance: tolerance,
        difficulty: difficulty,
        knowledgeTag: tag,
        experimentId: experimentId,
      );
}

/// 实验构造器
class ExperimentBuilder {
  ExperimentBuilder({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subject,
    required this.stage,
    required this.moduleId,
    required this.kind,
  });

  final String id;
  final String title;
  final String subtitle;
  final Subject subject;
  final GradeStage stage;
  final String moduleId;
  final ExperimentKind kind;

  List<int> grades = [];
  List<String> objectives = [];
  List<String> instruments = [];
  List<ExperimentStep> steps = [];
  List<Question> questions = [];
  List<String> knowledge = [];
  List<String> tags = [];
  int durationMinutes = 30;
  dynamic Function()? modelFactory;

  ExperimentBuilder forGrades(List<int> g) {
    grades = g;
    return this;
  }

  ExperimentBuilder goal(String o) {
    objectives.add(o);
    return this;
  }

  ExperimentBuilder apparatus(String i) {
    instruments.add(i);
    return this;
  }

  ExperimentBuilder duration(int m) {
    durationMinutes = m;
    return this;
  }

  ExperimentBuilder know(String k) {
    knowledge.add(k);
    return this;
  }

  ExperimentBuilder tag(String t) {
    tags.add(t);
    return this;
  }

  ExperimentBuilder step(StepBuilder s) {
    steps.add(s.build());
    return this;
  }

  ExperimentBuilder question(QuestionBuilder q) {
    q.experimentId ??= id;
    questions.add(q.build('$id-q${questions.length + 1}'));
    return this;
  }

  ExperimentBuilder model(dynamic Function() factory) {
    modelFactory = factory;
    return this;
  }

  Experiment build() => Experiment(
        id: id,
        title: title,
        subtitle: subtitle,
        subject: subject,
        stage: stage,
        grades: grades,
        moduleId: moduleId,
        kind: kind,
        objectives: objectives,
        instruments: instruments,
        steps: steps,
        durationMinutes: durationMinutes,
        knowledge: knowledge,
        tags: tags,
        questions: questions,
        modelFactory: modelFactory,
      );
}
