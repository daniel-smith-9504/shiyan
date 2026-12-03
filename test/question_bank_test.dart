import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/domain/grading.dart';
import 'package:kaiwu_lab/domain/models.dart';

void main() {
  group('题库', () {
    test('每道题都归属到某个实验', () {
      for (final q in Catalog.allQuestions) {
        expect(q.experimentId, isNotNull, reason: '${q.id} 缺少实验归属');
        expect(Catalog.byId(q.experimentId!), isNotNull,
            reason: '${q.id} 指向的实验不存在');
      }
    });

    test('按学科筛选的题目总数与题库一致', () {
      var total = 0;
      for (final s in Subject.values) {
        final list = Catalog.questionsOfSubject(s);
        expect(list.length, Catalog.subjectQuestionCounts[s]);
        total += list.length;
      }
      expect(total, Catalog.allQuestions.length);
    });

    test('按知识点筛选的题目数量与统计一致', () {
      final counts = Catalog.knowledgeTagCounts;
      expect(counts, isNotEmpty);
      var total = 0;
      for (final e in counts.entries) {
        expect(Catalog.questionsOfTag(e.key).length, e.value);
        total += e.value;
      }
      expect(total, lessThanOrEqualTo(Catalog.allQuestions.length));
    });

    test('题库覆盖四个学科', () {
      for (final s in Subject.values) {
        expect(Catalog.subjectQuestionCounts[s] ?? 0, greaterThan(0),
            reason: '${s.label} 学科没有题目');
      }
    });
  });

  group('判分', () {
    test('单选题选对得满分', () {
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.singleChoice);
      expect(checkAnswer(q, selected: {q.answerIndexes.first}), isTrue);
      final wrong = (q.answerIndexes.first + 1) % q.options.length;
      expect(checkAnswer(q, selected: {wrong}), isFalse);
    });

    test('多选题必须全选才对', () {
      final multi = Catalog.allQuestions
          .where((x) => x.type == QuestionType.multipleChoice)
          .toList();
      if (multi.isEmpty) return;
      final q = multi.first;
      expect(checkAnswer(q, selected: q.answerIndexes.toSet()), isTrue);
      if (q.answerIndexes.length > 1) {
        expect(checkAnswer(q, selected: {q.answerIndexes.first}), isFalse);
      }
    });

    test('计算题按相对误差判定', () {
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.numeric);
      final expected = double.parse(q.answerText);
      expect(checkAnswer(q, textAnswer: q.answerText), isTrue);
      expect(checkAnswer(q, textAnswer: '${expected * 1.001}'), isTrue);
      expect(checkAnswer(q, textAnswer: '${expected * 1.5}'), isFalse);
    });

    test('填空题答案需完全一致', () {
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.fillBlank);
      expect(checkAnswer(q, textAnswer: q.answerText), isTrue);
      expect(checkAnswer(q, textAnswer: ' ${q.answerText} '), isTrue);
      expect(checkAnswer(q, textAnswer: '错误答案'), isFalse);
    });

    test('作答描述可读', () {
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.singleChoice);
      final text = describeAnswer(q, selected: {q.answerIndexes.first});
      expect(text, q.options[q.answerIndexes.first]);
    });
  });
}
