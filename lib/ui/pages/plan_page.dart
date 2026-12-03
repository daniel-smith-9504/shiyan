import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../domain/plan.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'experiment_page.dart';

/// 学习计划：把实验与练习排进日程，逐日完成。
///
/// 计划可由学生自己创建（家长或老师也可以在本机创建），
/// 任务完成后自动记录进度，计划完成度一目了然。
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final plans = state.plans;

    return Scaffold(
      appBar: AppBar(
        title: const Text('学习计划'),
        actions: [
          IconButton(
            tooltip: '新建计划',
            onPressed: () => _createPlan(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: plans.isEmpty
          ? _emptyState(context)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final p in plans) _buildPlan(context, p),
              ],
            ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_month_outlined,
                size: 48, color: AppColors.textFaint),
            const SizedBox(height: 14),
            const Text('还没有学习计划',
                style: TextStyle(
                    color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              '创建一个计划，把要练的实验和题目按天排好，\n每天打开就知道该做什么。',
              style: TextStyle(color: AppColors.textDim, fontSize: 13, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _createPlan(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('新建计划'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlan(BuildContext context, StudyPlan plan) {
    final byDay = plan.tasksByDay();
    final days = byDay.keys.toList()..sort();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(plan.title,
                      style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700)),
                ),
                Text('${plan.doneCount}/${plan.totalCount}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: '删除计划',
                  icon: const Icon(Icons.delete_outline,
                      size: 17, color: AppColors.textFaint),
                  onPressed: () => context.read<AppState>().removePlan(plan.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: plan.progress,
                minHeight: 5,
                backgroundColor: AppColors.bgPanel,
                valueColor:
                    const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            for (final day in days) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.bgPanel,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text('第 ${day + 1} 天',
                          style: const TextStyle(
                              color: AppColors.textDim, fontSize: 11)),
                    ),
                  ],
                ),
              ),
              for (final t in byDay[day]!) _buildTask(context, plan, t),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTask(BuildContext context, StudyPlan plan, PlanTask task) {
    final exp = task.experimentId == null
        ? null
        : Catalog.byId(task.experimentId!);
    return InkWell(
      onTap: () {
        if (exp != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExperimentPage(experimentId: exp.id),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: task.done,
                onChanged: (_) => context
                    .read<AppState>()
                    .togglePlanTask(plan.id, task.id),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: const BorderSide(color: AppColors.textFaint),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      color: task.done ? AppColors.textFaint : AppColors.text,
                      fontSize: 13,
                      decoration:
                          task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.questionIds.isNotEmpty)
                    Text('${task.questionIds.length} 道练习题',
                        style: const TextStyle(
                            color: AppColors.textFaint, fontSize: 11)),
                ],
              ),
            ),
            if (exp != null)
              SubjectChip(subject: exp.subject, compact: true),
            if (exp != null)
              const Icon(Icons.chevron_right_rounded,
                  size: 16, color: AppColors.textFaint),
          ],
        ),
      ),
    );
  }

  Future<void> _createPlan(BuildContext context) async {
    final created = await showDialog<StudyPlan>(
      context: context,
      builder: (_) => const _CreatePlanDialog(),
    );
    if (created == null || !context.mounted) return;
    await context.read<AppState>().addPlan(created);
  }
}

/// 新建计划对话框：命名、选天数、勾选要做的实验
class _CreatePlanDialog extends StatefulWidget {
  const _CreatePlanDialog();

  @override
  State<_CreatePlanDialog> createState() => _CreatePlanDialogState();
}

class _CreatePlanDialogState extends State<_CreatePlanDialog> {
  final _nameCtrl = TextEditingController(text: '我的学习计划');
  int _days = 7;
  final _selected = <String>{};
  Subject? _subject;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exps = _subject == null
        ? Catalog.experiments
        : Catalog.experiments.where((e) => e.subject == _subject).toList();

    return AlertDialog(
      backgroundColor: AppColors.bgCard,
      title: const Text('新建学习计划',
          style: TextStyle(color: AppColors.text, fontSize: 16)),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: AppColors.text, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                labelText: '计划名称',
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
            Row(
              children: [
                const Text('持续天数',
                    style: TextStyle(color: AppColors.textDim, fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _days.toDouble(),
                    min: 3,
                    max: 30,
                    divisions: 27,
                    label: '$_days 天',
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _days = v.round()),
                  ),
                ),
                Text('$_days 天',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('全部'),
                  selected: _subject == null,
                  onSelected: (_) => setState(() => _subject = null),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.bgPanel,
                  labelStyle: TextStyle(
                      fontSize: 12,
                      color: _subject == null
                          ? AppColors.bg
                          : AppColors.textDim),
                  side: BorderSide.none,
                ),
                for (final s in Subject.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: _subject == s,
                    onSelected: (_) => setState(() => _subject = s),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.bgPanel,
                    labelStyle: TextStyle(
                        fontSize: 12,
                        color:
                            _subject == s ? AppColors.bg : AppColors.textDim),
                    side: BorderSide.none,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.divider),
                ),
                child: ListView.builder(
                  itemCount: exps.length,
                  itemBuilder: (_, i) {
                    final e = exps[i];
                    final on = _selected.contains(e.id);
                    return CheckboxListTile(
                      dense: true,
                      value: on,
                      onChanged: (v) => setState(() {
                        if (v ?? false) {
                          _selected.add(e.id);
                        } else {
                          _selected.remove(e.id);
                        }
                      }),
                      title: Text(e.title,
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
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _selected.isEmpty
              ? null
              : () {
                  final tasks = <PlanTask>[];
                  var i = 0;
                  for (final id in _selected) {
                    final e = Catalog.byId(id);
                    if (e == null) continue;
                    tasks.add(PlanTask(
                      id: 'task-${DateTime.now().millisecondsSinceEpoch}-$i',
                      title: e.title,
                      experimentId: e.id,
                      questionIds:
                          e.questions.map((q) => q.id).toList(),
                    ));
                    i++;
                  }
                  Navigator.of(context).pop(
                    StudyPlan(
                      id: 'plan-${DateTime.now().millisecondsSinceEpoch}',
                      title: _nameCtrl.text.trim().isEmpty
                          ? '我的学习计划'
                          : _nameCtrl.text.trim(),
                      createdAt: DateTime.now(),
                      startDate: DateTime.now(),
                      days: _days,
                      tasks: tasks,
                    ),
                  );
                },
          child: const Text('创建'),
        ),
      ],
    );
  }
}
