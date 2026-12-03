import 'models.dart';

/// 判分：选择题看选项下标，填空/计算题看文本
bool checkAnswer(
  Question q, {
  Set<int> selected = const {},
  String textAnswer = '',
}) {
  switch (q.type) {
    case QuestionType.singleChoice:
    case QuestionType.trueFalse:
      return selected.length == 1 && q.answerIndexes.contains(selected.first);
    case QuestionType.multipleChoice:
      if (selected.isEmpty || selected.length != q.answerIndexes.length) {
        return false;
      }
      return selected.containsAll(q.answerIndexes);
    case QuestionType.fillBlank:
      final a = textAnswer.trim();
      return a.isNotEmpty && a == q.answerText.trim();
    case QuestionType.numeric:
      final a = double.tryParse(textAnswer.trim());
      if (a == null) return false;
      final expected = double.tryParse(q.answerText);
      if (expected == null) return false;
      if (expected == 0) return (a - expected).abs() < 1e-9;
      return (a - expected).abs() / expected.abs() <= q.tolerance;
  }
}

/// 用户作答的可读文本，用于错题本记录
String describeAnswer(
  Question q, {
  Set<int> selected = const {},
  String textAnswer = '',
}) {
  if (selected.isNotEmpty) {
    return selected.map((i) => q.options[i]).join('、');
  }
  return textAnswer;
}
