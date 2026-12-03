import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/question_view.dart';
import 'practice_page.dart';

/// 题库页：按学科与知识点浏览全部题目
class BankPage extends StatefulWidget {
  const BankPage({super.key});

  @override
  State<BankPage> createState() => _BankPageState();
}

class _BankPageState extends State<BankPage> {
  Subject? _subject;
  String? _tag;
  QuestionType? _type;
  int _difficulty = 0;
  String _keyword = '';

  List<Question> get _filtered {
    var list = Catalog.allQuestions;
    if (_subject != null) {
      list = list.where((q) {
        final exp = Catalog.byId(q.experimentId ?? '');
        return exp?.subject == _subject;
      }).toList();
    }
    if (_tag != null) {
      list = list.where((q) => q.knowledgeTag == _tag).toList();
    }
    if (_type != null) {
      list = list.where((q) => q.type == _type).toList();
    }
    if (_difficulty > 0) {
      list = list.where((q) => q.difficulty == _difficulty).toList();
    }
    final k = _keyword.trim();
    if (k.isNotEmpty) {
      list = list
          .where((q) =>
              q.stem.contains(k) || q.knowledgeTag.contains(k))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final tagCounts = Catalog.knowledgeTagCounts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('题库'),
        actions: [
          if (list.isNotEmpty)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PracticePage(
                    questionIds: list.map((q) => q.id).toList(),
                  ),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('练习这些'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              onChanged: (v) => setState(() => _keyword = v),
              decoration: const InputDecoration(
                hintText: '搜索题干或知识点',
                prefixIcon: Icon(Icons.search_rounded,
                    size: 20, color: AppColors.textFaint),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _Filter(
                  label: '全部学科',
                  selected: _subject == null,
                  onTap: () => setState(() {
                    _subject = null;
                    _tag = null;
                  }),
                ),
                for (final s in Subject.values)
                  _Filter(
                    label: '${s.label} ${Catalog.subjectQuestionCounts[s] ?? 0}',
                    color: s.color,
                    selected: _subject == s,
                    onTap: () => setState(() {
                      _subject = _subject == s ? null : s;
                      _tag = null;
                    }),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _Filter(
                  label: '全部题型',
                  selected: _type == null,
                  onTap: () => setState(() => _type = null),
                ),
                for (final t in QuestionType.values)
                  _Filter(
                    label: t.label,
                    selected: _type == t,
                    onTap: () =>
                        setState(() => _type = _type == t ? null : t),
                  ),
                const SizedBox(width: 8),
                _Filter(
                  label: '难度筛选',
                  selected: _difficulty > 0,
                  onTap: () => setState(() => _difficulty = 0),
                ),
                for (var d = 1; d <= 3; d++)
                  _Filter(
                    label: d == 1 ? '基础' : (d == 2 ? '进阶' : '挑战'),
                    color: AppColors.warning,
                    selected: _difficulty == d,
                    onTap: () =>
                        setState(() => _difficulty = _difficulty == d ? 0 : d),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _Filter(
                  label: '全部知识点',
                  selected: _tag == null,
                  onTap: () => setState(() => _tag = null),
                ),
                for (final e in tagCounts.entries)
                  _Filter(
                    label: '${e.key} ${e.value}',
                    color: AppColors.chemistry,
                    selected: _tag == e.key,
                    onTap: () =>
                        setState(() => _tag = _tag == e.key ? null : e.key),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '共 ${list.length} 道题',
                style: const TextStyle(
                    color: AppColors.textFaint, fontSize: 12),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: '没有符合条件的题目',
                    description: '换个筛选条件试试',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final q = list[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _QuestionCard(question: q),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? c.withValues(alpha: 0.18)
                : AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? c.withValues(alpha: 0.6) : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? c : AppColors.textDim,
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final exp = Catalog.byId(question.experimentId ?? '');
    final attempts = state.attempts
        .where((a) => a.questionId == question.id)
        .toList();
    final done = attempts.isNotEmpty && attempts.last.correct;

    return LabCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PracticePage(questionIds: [question.id]),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuestionMeta(question: question),
          const SizedBox(height: 10),
          Text(
            question.stem,
            style: const TextStyle(
                color: AppColors.text, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (exp != null)
                Expanded(
                  child: Text(
                    '来自实验：${exp.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textFaint, fontSize: 11.5),
                  ),
                )
              else
                const Spacer(),
              if (attempts.isNotEmpty)
                Icon(
                  done ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  size: 15,
                  color: done ? AppColors.success : AppColors.danger,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
