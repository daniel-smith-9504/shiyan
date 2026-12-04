import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/simulation_view.dart';
import 'practice_page.dart';

/// 实验详情页
class ExperimentPage extends StatefulWidget {
  const ExperimentPage({super.key, required this.experimentId});

  final String experimentId;

  @override
  State<ExperimentPage> createState() => _ExperimentPageState();
}

class _ExperimentPageState extends State<ExperimentPage> {
  SimModel? _model;
  SimSnapshot _snapshot = const SimSnapshot();
  int _currentStep = 0;
  final Set<int> _done = {};
  bool _showTheory = false;
  String? _modelError;

  @override
  void initState() {
    super.initState();
    final exp = Catalog.byId(widget.experimentId);
    if (exp == null) return;
    final factory = exp.modelFactory;
    if (factory == null) {
      _modelError = '该实验为纸笔型，暂时没有可交互装置';
      return;
    }
    try {
      _model = factory() as SimModel;
    } catch (e) {
      _modelError = '装置加载失败：$e';
    }
    final p = context.read<AppState>().progressOf(widget.experimentId);
    _currentStep = p.stepsDone.clamp(0, exp.steps.length);
  }

  void _onSnapshot(SimSnapshot s) {
    if (mounted) setState(() => _snapshot = s);
  }

  void _checkStep() {
    final exp = Catalog.byId(widget.experimentId);
    if (exp == null || _model == null) return;
    if (_currentStep >= exp.steps.length) return;
    final step = exp.steps[_currentStep];
    final ok = step.done?.call(_snapshot) ?? false;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(step.hint ?? '还没有达到本步的目标，先调整参数再试试')),
      );
      return;
    }
    setState(() => _done.add(_currentStep));
    context.read<AppState>().markStepDone(widget.experimentId, _currentStep);
    if (_currentStep + 1 < exp.steps.length) {
      setState(() => _currentStep++);
    } else {
      context
          .read<AppState>()
          .completeExperiment(widget.experimentId, 100);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('实验全部完成！去做几道练习题巩固一下吧')),
      );
    }
  }

  /// 分享实验：生成一段文字摘要，交由系统分享面板处理
  Future<void> _share(BuildContext context, Experiment exp) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = StringBuffer()
      ..writeln('【开物实验室 · ${exp.title}】')
      ..writeln(exp.subtitle)
      ..writeln('学科：${exp.subject.label} · ${exp.stage.label}')
      ..writeln('时长：${exp.durationMinutes} 分钟 · ${exp.steps.length} 个步骤')
      ..writeln('实验目标：')
      ..writeln(exp.objectives.map((o) => '· $o').join('\n'))
      ..writeln('所需器材：${exp.instruments.join('、')}');
    try {
      final result = await context
          .read<AppState>()
          .shareText(text.toString(), filename: '${exp.id}_share.txt');
      messenger.showSnackBar(SnackBar(
        content: Text(result),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('分享失败：$e'),
        backgroundColor: AppColors.danger,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final exp = Catalog.byId(widget.experimentId);
    if (exp == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: '实验不存在',
        ),
      );
    }
    final state = context.watch<AppState>();
    final progress = state.progressOf(exp.id);
    final bookmarked = state.isBookmarked(exp.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(exp.title),
        actions: [
          IconButton(
            tooltip: '分享实验',
            onPressed: () => _share(context, exp),
            icon: const Icon(Icons.ios_share_rounded,
                color: AppColors.textDim, size: 20),
          ),
          IconButton(
            tooltip: bookmarked ? '取消收藏' : '收藏',
            onPressed: () => context.read<AppState>().toggleBookmark(exp.id),
            icon: Icon(
              bookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
              color: bookmarked ? AppColors.warning : AppColors.textDim,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              SubjectChip(subject: exp.subject, compact: true),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${exp.kind.label} · ${exp.stage.label}',
                  style: const TextStyle(color: AppColors.textDim, fontSize: 11),
                ),
              ),
              const Spacer(),
              Text(
                '${exp.durationMinutes} 分钟',
                style: const TextStyle(color: AppColors.textFaint, fontSize: 11.5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            exp.title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            exp.subtitle,
            style: const TextStyle(
              color: AppColors.textDim,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          ProgressRow(ratio: progress.ratio, color: exp.subject.color),
          const SizedBox(height: 20),
          if (_modelError != null)
            InfoBanner(text: _modelError!, icon: Icons.info_outline_rounded)
          else if (_model != null) ...[
            SimulationView(
              model: _model!,
              height: 300,
              onSnapshot: _onSnapshot,
              onTap: (p, s) => _model!.onTap(p, s),
            ),
            const SizedBox(height: 14),
            ActionBar(
              actions: _model!.actions.map((a) => SimAction(
                    label: a.label,
                    icon: a.icon,
                    primary: a.primary,
                    tip: a.tip,
                    run: () {
                      a.run();
                      setState(() {});
                    },
                  )).toList(),
            ),
            const SizedBox(height: 18),
            ControlPanel(
              model: _model!,
              onChanged: (k, v) {
                _model!.setParam(k, v);
                setState(() => _snapshot = _model!.snapshot);
              },
            ),
            if (_snapshot.texts.isNotEmpty) ...[
              const SizedBox(height: 6),
              ReadoutPanel(
                snapshot: _snapshot,
                numbers: const [],
                texts: _snapshot.texts.keys.toList(),
              ),
            ],
          ],
          const SizedBox(height: 18),
          _StepsSection(
            exp: exp,
            currentStep: _currentStep,
            done: _done,
            onCheck: _checkStep,
          ),
          const SizedBox(height: 18),
          _InfoSection(exp: exp, showTheory: _showTheory,
              onToggleTheory: () => setState(() => _showTheory = !_showTheory)),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PracticePage(experimentId: exp.id),
              ),
            ),
            icon: const Icon(Icons.quiz_rounded, size: 18),
            label: Text('进入练习（${exp.questions.length} 题）'),
          ),
        ],
      ),
    );
  }
}

class _StepsSection extends StatelessWidget {
  const _StepsSection({
    required this.exp,
    required this.currentStep,
    required this.done,
    required this.onCheck,
  });

  final Experiment exp;
  final int currentStep;
  final Set<int> done;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: '实验步骤',
            subtitle: '完成当前步骤后点击「完成本步」',
            icon: Icons.list_alt_rounded,
            color: exp.subject.color,
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < exp.steps.length; i++)
            _StepItem(
              index: i,
              step: exp.steps[i],
              state: done.contains(i)
                  ? _StepState.done
                  : (i == currentStep ? _StepState.active : _StepState.idle),
              onCheck: i == currentStep ? onCheck : null,
            ),
        ],
      ),
    );
  }
}

enum _StepState { idle, active, done }

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.index,
    required this.step,
    required this.state,
    this.onCheck,
  });

  final int index;
  final ExperimentStep step;
  final _StepState state;
  final VoidCallback? onCheck;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _StepState.done => AppColors.success,
      _StepState.active => AppColors.primary,
      _StepState.idle => AppColors.textFaint,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.16),
                  border: Border.all(color: color, width: 1.4),
                ),
                child: state == _StepState.done
                    ? const Icon(Icons.check_rounded,
                        size: 14, color: AppColors.success)
                    : Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
              ),
              if (index < 9)
                Container(
                  width: 1.4,
                  height: 28,
                  color: AppColors.divider,
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    color: state == _StepState.idle
                        ? AppColors.textFaint
                        : AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.prompt,
                  style: const TextStyle(
                    color: AppColors.textDim,
                    fontSize: 12.5,
                    height: 1.6,
                  ),
                ),
                if (step.detail != null) ...[
                  const SizedBox(height: 6),
                  InfoBanner(
                    text: step.detail!,
                    icon: Icons.menu_book_rounded,
                    color: AppColors.info,
                  ),
                ],
                if (step.hint != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.tips_and_updates_rounded,
                          size: 13, color: AppColors.warning),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          step.hint!,
                          style: const TextStyle(
                              color: AppColors.warning, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
                if (onCheck != null) ...[
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: onCheck,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                    ),
                    child: const Text('完成本步',
                        style: TextStyle(fontSize: 12.5)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.exp,
    required this.showTheory,
    required this.onToggleTheory,
  });

  final Experiment exp;
  final bool showTheory;
  final VoidCallback onToggleTheory;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: '实验信息',
            icon: Icons.info_outline_rounded,
            color: AppColors.info,
            trailing: TextButton(
              onPressed: onToggleTheory,
              child: Text(showTheory ? '收起' : '展开'),
            ),
          ),
          if (showTheory) ...[
            const SizedBox(height: 12),
            _InfoBlock(title: '实验目标', items: exp.objectives),
            const SizedBox(height: 12),
            _InfoBlock(title: '所需器材', items: exp.instruments),
            const SizedBox(height: 12),
            _InfoBlock(title: '涉及知识点', items: exp.knowledge),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              exp.subtitle,
              style: const TextStyle(
                  color: AppColors.textDim, fontSize: 12.5, height: 1.6),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in exp.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.bgPanel,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(t,
                        style: const TextStyle(
                            color: AppColors.textDim, fontSize: 11)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 7),
                  child: Icon(Icons.circle, size: 4, color: AppColors.textFaint),
                ),
                Expanded(
                  child: Text(
                    i,
                    style: const TextStyle(
                        color: AppColors.textDim, fontSize: 12.5, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
