import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/grading.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/question_view.dart';

/// 组卷与考试页
class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  Subject _subject = Subject.physics;
  int _count = 10;
  int _difficulty = 2;

  List<Question> _pick() {
    final pool = Catalog.questionsOfSubject(_subject)
        .where((q) => q.difficulty == _difficulty)
        .toList();
    if (pool.isEmpty) {
      return Catalog.questionsOfSubject(_subject);
    }
    return pool;
  }

  Future<void> _start() async {
    final pool = _pick();
    if (pool.isEmpty) return;
    final shuffled = List<Question>.from(pool)..shuffle();
    final chosen = shuffled.take(_count.clamp(1, shuffled.length)).toList();
    final paper = ExamPaper(
      id: 'paper-${DateTime.now().millisecondsSinceEpoch}',
      title: '${_subject.label} · ${_difficultyLabel(_difficulty)}卷',
      subject: _subject,
      questionIds: chosen.map((q) => q.id).toList(),
      createdAt: DateTime.now(),
      durationMinutes: (chosen.length * 1.5).ceil().clamp(5, 60),
    );
    await context.read<AppState>().savePaper(paper);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExamRunnerPage(paper: paper)),
    );
  }

  static String _difficultyLabel(int d) {
    switch (d) {
      case 1:
        return '基础';
      case 2:
        return '进阶';
      default:
        return '挑战';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pool = _pick();

    return Scaffold(
      appBar: AppBar(title: const Text('组卷考试')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          InfoBanner(
            icon: Icons.auto_awesome_rounded,
            color: AppColors.primary,
            text: '从 ${Catalog.allQuestions.length} 道题库中随机组卷，'
                '考试完全免费，做完立刻出成绩。',
          ),
          const SizedBox(height: 18),
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('选择学科',
                    style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in Subject.values)
                      ChoiceChip(
                        label: Text('${s.label} '
                            '(${Catalog.subjectQuestionCounts[s] ?? 0})'),
                        selected: _subject == s,
                        onSelected: (_) => setState(() => _subject = s),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('题目难度',
                    style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var d = 1; d <= 3; d++)
                      ChoiceChip(
                        label: Text(_difficultyLabel(d)),
                        selected: _difficulty == d,
                        onSelected: (_) => setState(() => _difficulty = d),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text('题目数量：$_count 道',
                    style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                Slider(
                  value: _count.toDouble(),
                  min: 5,
                  max: 30,
                  divisions: 5,
                  label: '$_count 道',
                  onChanged: (v) => setState(() => _count = v.round()),
                ),
                const SizedBox(height: 6),
                Text(
                  '本学科该难度下有 ${pool.length} 道题可选，'
                  '预计用时 ${(_count * 1.5).ceil()} 分钟。',
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 12.5, height: 1.6),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: pool.isEmpty ? null : _start,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('开始考试'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(
            title: '我的试卷',
            icon: Icons.description_outlined,
            color: AppColors.chemistry,
            subtitle: state.papers.isEmpty
                ? '还没有考过的试卷'
                : '共 ${state.papers.length} 份',
          ),
          const SizedBox(height: 12),
          if (state.papers.isEmpty)
            const LabCard(
              child: Text(
                '组一份卷子试试，答错的题会自动进入错题本。',
                style: TextStyle(color: AppColors.textDim, fontSize: 12.5, height: 1.6),
              ),
            )
          else
            for (final p in state.papers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PaperCard(paper: p),
              ),
        ],
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.paper});

  final ExamPaper paper;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ExamRunnerPage(paper: paper)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: paper.subject.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(Icons.description_rounded,
                color: paper.subject.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paper.title,
                    style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  '${paper.questionIds.length} 题 · ${paper.durationMinutes} 分钟'
                  '${paper.finished ? ' · 得分 ${paper.score?.round() ?? 0}' : ''}',
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 12),
                ),
              ],
            ),
          ),
          if (paper.finished)
            const Icon(Icons.check_circle_rounded,
                size: 18, color: AppColors.success)
          else
            IconButton(
              tooltip: '删除试卷',
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.textFaint, size: 20),
              onPressed: () => context.read<AppState>().removePaper(paper.id),
            ),
        ],
      ),
    );
  }
}

/// 考试作答页：限时作答，交卷后统一出成绩
class ExamRunnerPage extends StatefulWidget {
  const ExamRunnerPage({super.key, required this.paper});

  final ExamPaper paper;

  @override
  State<ExamRunnerPage> createState() => _ExamRunnerPageState();
}

class _ExamRunnerPageState extends State<ExamRunnerPage> {
  late final List<Question> _questions;
  final Map<String, Set<int>> _selected = {};
  final Map<String, String> _textAnswers = {};
  int _index = 0;
  late int _remainSeconds;
  bool _submitted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final all = Catalog.allQuestions;
    _questions =
        all.where((q) => widget.paper.questionIds.contains(q.id)).toList();
    _remainSeconds = widget.paper.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted || _submitted) return;
    if (_remainSeconds <= 0) {
      _timer?.cancel();
      _submit();
      return;
    }
    setState(() => _remainSeconds--);
  }

  Question get _q => _questions[_index];

  bool _isCorrect(Question q) => checkAnswer(
        q,
        selected: _selected[q.id] ?? const {},
        textAnswer: _textAnswers[q.id] ?? '',
      );

  Future<void> _submit() async {
    if (_submitted) return;
    _submitted = true;
    final wrongIds = <String>[];
    var correct = 0;
    for (final q in _questions) {
      final ok = _isCorrect(q);
      if (ok) {
        correct++;
      } else {
        wrongIds.add(q.id);
      }
      context.read<AppState>().recordAttempt(Attempt(
            questionId: q.id,
            correct: ok,
            at: DateTime.now(),
            userAnswer: describeAnswer(
              q,
              selected: _selected[q.id] ?? const {},
              textAnswer: _textAnswers[q.id] ?? '',
            ),
            experimentId: q.experimentId,
          ));
    }
    final score =
        _questions.isEmpty ? 0.0 : correct / _questions.length * 100;
    final paper = ExamPaper(
      id: widget.paper.id,
      title: widget.paper.title,
      subject: widget.paper.subject,
      questionIds: widget.paper.questionIds,
      createdAt: widget.paper.createdAt,
      durationMinutes: widget.paper.durationMinutes,
      score: score,
      finished: true,
      wrongIds: wrongIds,
    );
    await context.read<AppState>().savePaper(paper);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('考试')),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: '试卷里没有题目',
        ),
      );
    }
    if (_submitted) {
      return _ResultView(
        paper: widget.paper,
        questions: _questions,
        selected: _selected,
        textAnswers: _textAnswers,
      );
    }
    final q = _q;
    final minutes = _remainSeconds ~/ 60;
    final seconds = _remainSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: Text('第 ${_index + 1}/${_questions.length} 题'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                Icon(Icons.timer_outlined,
                    size: 18,
                    color: _remainSeconds < 60
                        ? AppColors.danger
                        : AppColors.textDim),
                const SizedBox(width: 4),
                Text(
                  '$minutes:${seconds.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: _remainSeconds < 60
                        ? AppColors.danger
                        : AppColors.textDim,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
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
            enabled: true,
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
          const SizedBox(height: 24),
          Row(
            children: [
              if (_index > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _index--),
                    child: const Text('上一题'),
                  ),
                ),
              if (_index > 0) const SizedBox(width: 10),
              Expanded(
                child: _index + 1 >= _questions.length
                    ? FilledButton(
                        onPressed: _confirmSubmit,
                        child: const Text('交卷'),
                      )
                    : FilledButton(
                        onPressed: () => setState(() => _index++),
                        child: const Text('下一题'),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _confirmSubmit,
              child: const Text('提前交卷'),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSubmit() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('确认交卷',
            style: TextStyle(color: AppColors.text, fontSize: 16)),
        content: const Text(
          '交卷后会立刻给出成绩，答错的题会进入错题本。',
          style: TextStyle(color: AppColors.textDim, fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('再检查一下'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submit();
            },
            child: const Text('确认交卷'),
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.paper,
    required this.questions,
    required this.selected,
    required this.textAnswers,
  });

  final ExamPaper paper;
  final List<Question> questions;
  final Map<String, Set<int>> selected;
  final Map<String, String> textAnswers;

  @override
  Widget build(BuildContext context) {
    final correct = questions.where((q) => checkAnswer(
              q,
              selected: selected[q.id] ?? const {},
              textAnswer: textAnswers[q.id] ?? '',
            )).length;
    final score = questions.isEmpty ? 0.0 : correct / questions.length * 100;

    return Scaffold(
      appBar: AppBar(title: const Text('考试成绩')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          LabCard(
            child: Column(
              children: [
                Text(
                  '${score.round()}',
                  style: TextStyle(
                    color: score >= 60 ? AppColors.success : AppColors.danger,
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text('分',
                    style: TextStyle(color: AppColors.textDim, fontSize: 13)),
                const SizedBox(height: 12),
                Text(
                  '共 ${questions.length} 题，答对 $correct 题，'
                  '答错 ${questions.length - correct} 题',
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 13, height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InfoBanner(
            icon: score >= 60
                ? Icons.celebration_rounded
                : Icons.lightbulb_outline_rounded,
            color: score >= 60 ? AppColors.success : AppColors.warning,
            text: score >= 60
                ? '做得不错！可以挑战更高难度的试卷了。'
                : '别灰心，把错题在「我的」页面重做一遍就能提分。',
          ),
          const SizedBox(height: 18),
          const SectionTitle(
            title: '逐题回顾',
            icon: Icons.fact_check_outlined,
            color: AppColors.chemistry,
          ),
          const SizedBox(height: 12),
          for (final q in questions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReviewTile(
                question: q,
                ok: checkAnswer(
                  q,
                  selected: selected[q.id] ?? const {},
                  textAnswer: textAnswers[q.id] ?? '',
                ),
              ),
            ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('返回试卷列表'),
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.question, required this.ok});

  final Question question;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: const EdgeInsets.all(14),
      borderColor: ok
          ? AppColors.success.withValues(alpha: 0.45)
          : AppColors.danger.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 18,
                color: ok ? AppColors.success : AppColors.danger,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question.stem,
                  style: const TextStyle(
                      color: AppColors.text, fontSize: 13.5, height: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '正确答案：${question.answerLabel}',
            style: const TextStyle(color: AppColors.success, fontSize: 12.5),
          ),
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              question.explanation,
              style: const TextStyle(
                  color: AppColors.textDim, fontSize: 12.5, height: 1.6),
            ),
          ],
        ],
      ),
    );
  }
}
