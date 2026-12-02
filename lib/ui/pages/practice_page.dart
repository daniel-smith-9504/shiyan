import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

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
          userAnswer: _userAnswerText(),
          experimentId: widget.experimentId,
        ));
  }

  String _userAnswerText() {
    final sel = _selected[_q.id];
    if (sel != null && sel.isNotEmpty) {
      return sel.map((i) => _q.options[i]).join('、');
    }
    return _textAnswers[_q.id] ?? '';
  }

  bool _isCorrect(Question q) {
    switch (q.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
        final sel = _selected[q.id];
        return sel != null &&
            sel.length == 1 &&
            q.answerIndexes.contains(sel.first);
      case QuestionType.multipleChoice:
        final sel = _selected[q.id];
        if (sel == null || sel.isEmpty) return false;
        if (sel.length != q.answerIndexes.length) return false;
        return sel.containsAll(q.answerIndexes);
      case QuestionType.fillBlank:
        final a = (_textAnswers[q.id] ?? '').trim();
        return a.isNotEmpty && a == q.answerText.trim();
      case QuestionType.numeric:
        final a = double.tryParse(_textAnswers[q.id]?.trim() ?? '');
        if (a == null) return false;
        final expected = double.tryParse(q.answerText);
        if (expected == null) return false;
        if (expected == 0) return (a - expected).abs() < 1e-9;
        return (a - expected).abs() / expected.abs() <= q.tolerance;
    }
  }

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
          Row(
            children: [
              _Tag(text: q.type.label, color: AppColors.info),
              const SizedBox(width: 8),
              if (q.knowledgeTag.isNotEmpty)
                _Tag(text: q.knowledgeTag, color: AppColors.chemistry),
              const Spacer(),
              for (var i = 1; i <= 3; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: Icon(
                    i <= q.difficulty
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 15,
                    color: i <= q.difficulty
                        ? AppColors.warning
                        : AppColors.textFaint,
                  ),
                ),
            ],
          ),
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
          _AnswerArea(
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
                  : Icons.error_rounded,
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

class _AnswerArea extends StatelessWidget {
  const _AnswerArea({
    required this.question,
    required this.selected,
    required this.textAnswer,
    required this.enabled,
    required this.onToggleOption,
    required this.onTextChanged,
  });

  final Question question;
  final Set<int> selected;
  final String textAnswer;
  final bool enabled;
  final void Function(int index) onToggleOption;
  final void Function(String value) onTextChanged;

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
      case QuestionType.multipleChoice:
        return Column(
          children: [
            for (var i = 0; i < question.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OptionTile(
                  index: i,
                  text: question.options[i],
                  selected: selected.contains(i),
                  multiple: question.type == QuestionType.multipleChoice,
                  enabled: enabled,
                  onTap: () => onToggleOption(i),
                ),
              ),
          ],
        );
      case QuestionType.fillBlank:
      case QuestionType.numeric:
        return TextField(
          enabled: enabled,
          onChanged: onTextChanged,
          keyboardType: question.type == QuestionType.numeric
              ? const TextInputType.numberWithOptions(decimal: true, signed: true)
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: question.type == QuestionType.numeric
                ? '输入数值'
                : '输入答案',
            suffixText: question.type == QuestionType.numeric ? '（可含单位）' : null,
          ),
        );
    }
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.index,
    required this.text,
    required this.selected,
    required this.multiple,
    required this.enabled,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool selected;
  final bool multiple;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: multiple ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius:
                      multiple ? BorderRadius.circular(6) : null,
                  color: selected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.chartAxis,
                    width: 1.4,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded,
                        size: 13, color: AppColors.onPrimary)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                      color: AppColors.text, fontSize: 13.5, height: 1.5),
                ),
              ),
              Text(
                String.fromCharCode(65 + index),
                style: const TextStyle(
                    color: AppColors.textFaint,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}
