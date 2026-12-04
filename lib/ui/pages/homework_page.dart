import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/grading.dart';
import '../../domain/homework.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/question_view.dart';

/// 我的作业
///
/// 作业全部在本地组建与完成：可以从错题本、某个实验的配套题，
/// 或直接按学科抽题组成一份作业单，做完记录正确率。
class HomeworkPage extends StatelessWidget {
  const HomeworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final list = state.homeworks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的作业'),
        actions: [
          IconButton(
            tooltip: '新建作业',
            onPressed: () => showCreateHomeworkDialog(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.assignment_outlined,
              title: '还没有作业',
              description: '点右上角加号，从错题本或实验配套题里挑几道组成一份作业',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                for (final h in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HomeworkCard(homework: h),
                  ),
              ],
            ),
    );
  }
}

/// 新建作业对话框
Future<void> showCreateHomeworkDialog(BuildContext context) async {
  final state = context.read<AppState>();
  final homework = await showDialog<Homework>(
    context: context,
    builder: (_) => const _CreateHomeworkDialog(),
  );
  if (homework != null) {
    await state.addHomework(homework);
  }
}

class _HomeworkCard extends StatelessWidget {
  const _HomeworkCard({required this.homework});

  final Homework homework;

  @override
  Widget build(BuildContext context) {
    final color = homework.subject?.color ?? AppColors.primary;
    return LabCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HomeworkRunnerPage(homeworkId: homework.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  homework.title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (homework.finished)
                const Icon(Icons.check_circle_rounded,
                    size: 18, color: AppColors.success)
              else if (homework.overdue)
                const Icon(Icons.schedule_rounded,
                    size: 18, color: AppColors.danger),
              IconButton(
                icon: const Icon(Icons.close_rounded,
                    size: 16, color: AppColors.textFaint),
                onPressed: () =>
                    context.read<AppState>().removeHomework(homework.id),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${homework.doneCount}/${homework.totalCount} 题',
                style: const TextStyle(color: AppColors.textDim, fontSize: 12.5),
              ),
              const SizedBox(width: 14),
              Text(
                homework.doneCount == 0
                    ? '未开始'
                    : '正确率 ${(homework.accuracy * 100).round()}%',
                style: const TextStyle(
                    color: AppColors.textDim, fontSize: 12.5),
              ),
              if (homework.subject != null) ...[
                const SizedBox(width: 14),
                SubjectChip(subject: homework.subject!, compact: true),
              ],
            ],
          ),
          const SizedBox(height: 10),
          ProgressRow(ratio: homework.progress, color: color, height: 5),
        ],
      ),
    );
  }
}

/// 作业作答页
class HomeworkRunnerPage extends StatefulWidget {
  const HomeworkRunnerPage({super.key, required this.homeworkId});

  final String homeworkId;

  @override
  State<HomeworkRunnerPage> createState() => _HomeworkRunnerPageState();
}

class _HomeworkRunnerPageState extends State<HomeworkRunnerPage> {
  late List<Question> _questions;
  int _index = 0;
  final Map<String, Set<int>> _selected = {};
  final Map<String, String> _textAnswers = {};
  final Set<String> _answered = {};

  @override
  void initState() {
    super.initState();
    final homework = _homework();
    final all = Catalog.allQuestions;
    _questions = all.where((q) => homework.questionIds.contains(q.id)).toList();
  }

  Homework _homework() {
    final list = context.read<AppState>().homeworks;
    return list.firstWhere(
      (h) => h.id == widget.homeworkId,
      orElse: () => Homework(
        id: widget.homeworkId,
        title: '作业',
        createdAt: DateTime.now(),
      ),
    );
  }

  Question get _q => _questions[_index];

  bool _isCorrect(Question q) => checkAnswer(
        q,
        selected: _selected[q.id] ?? const {},
        textAnswer: _textAnswers[q.id] ?? '',
      );

  void _submit() {
    if (_answered.contains(_q.id)) return;
    setState(() => _answered.add(_q.id));
    final correct = _isCorrect(_q);
    final state = context.read<AppState>();
    state.recordAttempt(Attempt(
      questionId: _q.id,
      correct: correct,
      at: DateTime.now(),
      userAnswer: describeAnswer(
        _q,
        selected: _selected[_q.id] ?? const {},
        textAnswer: _textAnswers[_q.id] ?? '',
      ),
      experimentId: _q.experimentId,
    ));
    state.submitHomeworkAnswer(widget.homeworkId, _q.id, correct: correct);
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('作业')),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: '这份作业里没有题目',
        ),
      );
    }
    final q = _q;
    final answered = _answered.contains(q.id);
    final correct = _isCorrect(q);

    return Scaffold(
      appBar: AppBar(
        title: Text('作业 ${_index + 1}/${_questions.length}'),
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
            onToggleOption: (i) => setState(() {
              final set = {..._selected[q.id] ?? const <int>{}};
              if (q.type == QuestionType.multipleChoice) {
                set.contains(i) ? set.remove(i) : set.add(i);
              } else {
                set
                  ..clear()
                  ..add(i);
              }
              _selected[q.id] = set;
            }),
            onTextChanged: (v) => _textAnswers[q.id] = v,
          ),
          const SizedBox(height: 20),
          if (!answered)
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('提交答案'),
            )
          else ...[
            InfoBanner(
              text: correct
                  ? '回答正确。${q.explanation.isNotEmpty ? q.explanation : ''}'
                  : '回答错误。正确答案：${q.answerLabel}。${q.explanation}',
              icon: correct
                  ? Icons.check_circle_outline_rounded
                  : Icons.error_outline_rounded,
              color: correct ? AppColors.success : AppColors.danger,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(_index + 1 >= _questions.length ? '完成作业' : '下一题'),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreateHomeworkDialog extends StatefulWidget {
  const _CreateHomeworkDialog();

  @override
  State<_CreateHomeworkDialog> createState() => _CreateHomeworkDialogState();
}

class _CreateHomeworkDialogState extends State<_CreateHomeworkDialog> {
  final _titleCtrl = TextEditingController(text: '今日作业');
  Subject? _subject;

  /// 选题来源
  _Source _source = _Source.wrong;

  /// 手动勾选的题目
  final _picked = <String>{};

  /// 随机抽题数量
  int _randomCount = 10;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final wrong = state.wrongQuestions;
    final pool = switch (_source) {
      _Source.wrong => wrong,
      _Source.subject => _subject == null
          ? const <Question>[]
          : Catalog.allQuestions
              .where((q) => q.experimentId != null &&
                  Catalog.byId(q.experimentId!)?.subject == _subject)
              .toList(),
      _Source.manual => Catalog.allQuestions,
    };

    return AlertDialog(
      backgroundColor: AppColors.bgCard,
      title: const Text('新建作业',
          style: TextStyle(color: AppColors.text, fontSize: 16)),
      content: SizedBox(
        width: 420,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppColors.text, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                labelText: '作业名称',
                labelStyle: const TextStyle(color: AppColors.textDim, fontSize: 13),
                filled: true,
                fillColor: AppColors.bgPanel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in [
                  (_Source.wrong, '从错题本'),
                  (_Source.subject, '按学科抽题'),
                  (_Source.manual, '手动选题'),
                ])
                  ChoiceChip(
                    label: Text(s.$2),
                    selected: _source == s.$1,
                    onSelected: (_) => setState(() {
                      _source = s.$1;
                      _picked.clear();
                    }),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.bgPanel,
                    labelStyle: TextStyle(
                        fontSize: 12,
                        color: _source == s.$1
                            ? AppColors.bg
                            : AppColors.textDim),
                    side: BorderSide.none,
                  ),
              ],
            ),
            if (_source == _Source.subject) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in Subject.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _subject == s,
                      onSelected: (_) =>
                          setState(() => _subject = _subject == s ? null : s),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.bgPanel,
                      labelStyle: TextStyle(
                          fontSize: 12,
                          color: _subject == s
                              ? AppColors.bg
                              : AppColors.textDim),
                      side: BorderSide.none,
                    ),
                ],
              ),
            ],
            if (_source == _Source.subject) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('抽题数量',
                      style:
                          TextStyle(color: AppColors.textDim, fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: _randomCount.toDouble(),
                      min: 5,
                      max: 30,
                      divisions: 25,
                      label: '$_randomCount 题',
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          setState(() => _randomCount = v.round()),
                    ),
                  ),
                  Text('$_randomCount 题',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.divider),
                ),
                child: pool.isEmpty
                    ? const Center(
                        child: Text(
                          '这里还没有可选的题目',
                          style: TextStyle(
                              color: AppColors.textFaint, fontSize: 12.5),
                        ),
                      )
                    : Material(
                        color: Colors.transparent,
                        child: ListView.builder(
                          itemCount: pool.length,
                          itemBuilder: (_, i) {
                            final q = pool[i];
                            final on = _picked.contains(q.id);
                            return CheckboxListTile(
                              dense: true,
                              value: on,
                              onChanged: (v) => setState(() {
                                if (v ?? false) {
                                  _picked.add(q.id);
                                } else {
                                  _picked.remove(q.id);
                                }
                              }),
                              title: Text(q.stem,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.textDim, fontSize: 12.5)),
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: AppColors.primary,
                              checkboxShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3)),
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final ids = switch (_source) {
              _Source.wrong => _picked.toList(),
              _Source.subject => _randomPick(),
              _Source.manual => _picked.toList(),
            };
            if (ids.isEmpty) return;
            Navigator.of(context).pop(
              Homework(
                id: 'hw-${DateTime.now().millisecondsSinceEpoch}',
                title: _titleCtrl.text.trim().isEmpty
                    ? '我的作业'
                    : _titleCtrl.text.trim(),
                createdAt: DateTime.now(),
                subject: _subject,
                questionIds: ids,
              ),
            );
          },
          child: const Text('创建'),
        ),
      ],
    );
  }

  /// 按学科随机抽题
  List<String> _randomPick() {
    final pool = _subject == null
        ? Catalog.allQuestions
        : Catalog.allQuestions
            .where((q) =>
                q.experimentId != null &&
                Catalog.byId(q.experimentId!)?.subject == _subject)
            .toList();
    if (pool.isEmpty) return [];
    final ids = pool.map((q) => q.id).toList()..shuffle();
    return ids.take(_randomCount.clamp(1, ids.length)).toList();
  }
}

enum _Source { wrong, subject, manual }
