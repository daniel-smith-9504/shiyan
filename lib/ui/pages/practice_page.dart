import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/grading.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/question_view.dart';

/// 练习页
class PracticePage extends StatefulWidget {
  const PracticePage({super.key, this.experimentId, this.questionIds});

  final String? experimentId;
  final List<String>? questionIds;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late List<Question> _questions;
  int _index = 0;
  final Map<String, Set<int>> _selected = {};
  final Map<String, String> _textAnswers = {};
  final Set<String> _answered = {};

  @override
  void initState() {
    super.initState();
    if (widget.questionIds != null) {
      final all = Catalog.allQuestions;
      _questions =
          all.where((q) => widget.questionIds!.contains(q.id)).toList();
    } else {
      _questions = Catalog.questionsOf(widget.experimentId!);
    }
  }

  Question get _q => _questions[_index];

  void _submit() {
    if (_answered.contains(_q.id)) return;
    setState(() => _answered.add(_q.id));
    final correct = _isCorrect(_q);
    context.read<AppState>().recordAttempt(Attempt(
          questionId: _q.id,
          correct: correct,
          at: DateTime.now(),
          userAnswer: describeAnswer(
            _q,
            selected: _selected[_q.id] ?? const {},
            textAnswer: _textAnswers[_q.id] ?? '',
          ),
          experimentId: widget.experimentId ?? _q.experimentId,
        ));
  }

  bool _isCorrect(Question q) => checkAnswer(
        q,
        selected: _selected[q.id] ?? const {},
        textAnswer: _textAnswers[q.id] ?? '',
      );

  void _next() {
    if (_index + 1 >= _questions.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('练习')),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: '这个实验暂时没有配套练习',
        ),
      );
    }
    final q = _q;
    final answered = _answered.contains(q.id);
    final correct = _isCorrect(q);

    return Scaffold(
      appBar: AppBar(
        title: Text('练习 ${_index + 1}/${_questions.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_index + (answered ? 1 : 0)) / _questions.length,
            minHeight: 3,
            backgroundColor: AppColors.bgPanel,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          QuestionMeta(question: q),
          const SizedBox(height: 14),
          Text(
            q.stem,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 16,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          QuestionAnswerArea(
            question: q,
            selected: _selected[q.id] ?? const {},
            textAnswer: _textAnswers[q.id] ?? '',
            enabled: !answered,
            onToggleOption: (i) {
              setState(() {
                final sel = _selected.putIfAbsent(q.id, () => <int>{});
                if (q.type == QuestionType.multipleChoice) {
                  if (sel.contains(i)) {
                    sel.remove(i);
                  } else {
                    sel.add(i);
                  }
                } else {
                  sel
                    ..clear()
                    ..add(i);
                }
              });
            },
            onTextChanged: (v) => _textAnswers[q.id] = v,
          ),
          const SizedBox(height: 20),
          if (answered) ...[
            InfoBanner(
              text: correct
                  ? '回答正确。${q.explanation.isNotEmpty ? q.explanation : ''}'
                  : '回答错误。正确答案：${q.answerLabel}。${q.explanation}',
              icon: correct
                  ? Icons.check_circle_rounded
                  : Icons.error_outline_rounded,
              color: correct ? AppColors.success : AppColors.danger,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _next,
              child: Text(_index + 1 >= _questions.length ? '完成练习' : '下一题'),
            ),
          ] else
            FilledButton(
              onPressed: _submit,
              child: const Text('提交答案'),
            ),
          if (answered && _index + 1 < _questions.length) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: _next,
                child: const Text('跳过，看解析'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
