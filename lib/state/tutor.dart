import '../domain/models.dart';

/// 学习建议：根据实验进度给出下一步提示
class Tutor {
  const Tutor._();

  /// 实验的下一步提示
  static String nextStepHint(Experiment exp, ExperimentProgress progress) {
    if (progress.stepsDone >= exp.steps.length) {
      return '实验步骤已全部完成，做几道练习题检验一下掌握程度吧。';
    }
    final step = exp.steps[progress.stepsDone];
    return '第 ${progress.stepsDone + 1} 步 · ${step.title}：${step.prompt}';
  }

  /// 针对错题的知识点提示
  static String hintFor(Question q) {
    if (q.explanation.isNotEmpty) return q.explanation;
    if (q.knowledgeTag.isNotEmpty) {
      return '本题考查「${q.knowledgeTag}」，回看该知识点的讲解再试一次。';
    }
    return '再想一想，必要时回到实验步骤重新观察现象。';
  }

  /// 依据实验给出复习建议
  static List<String> reviewAdvice(Experiment exp, List<Question> wrong) {
    final tips = <String>[];
    if (wrong.isEmpty) {
      tips.add('「${exp.title}」的练习全部答对，可以挑战更难的实验了。');
      return tips;
    }
    final tags = <String>{};
    for (final q in wrong) {
      if (q.knowledgeTag.isNotEmpty) tags.add(q.knowledgeTag);
    }
    for (final t in tags) {
      tips.add('「$t」还没掌握牢，建议回看对应知识点后重做实验。');
    }
    if (tips.isEmpty) {
      tips.add('有 ${wrong.length} 道题做错了，重新做一遍实验有助于理解。');
    }
    return tips;
  }

  /// 根据正确率给一句鼓励
  static String encourage(double accuracy) {
    if (accuracy >= 0.9) return '正确率很高，知识点掌握得很扎实。';
    if (accuracy >= 0.7) return '正确率不错，把错题的知识点再过一遍就更好了。';
    if (accuracy > 0) return '别急，多做几次实验，错题会越来越少。';
    return '从任意一个实验开始，先动手做起来。';
  }
}
