import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../content/modules.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'experiment_page.dart';

/// 实验列表页
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.moduleId});

  final String? moduleId;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  Subject? _subject;
  GradeStage? _stage;
  bool _onlyUnfinished = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final module = widget.moduleId == null
        ? null
        : ContentModules.byId(widget.moduleId!);

    var list = widget.moduleId == null
        ? Catalog.experiments
        : Catalog.experimentsOf(widget.moduleId!);

    if (_subject != null) {
      list = list.where((e) => e.subject == _subject).toList();
    }
    if (_stage != null) {
      list = list.where((e) => e.stage == _stage).toList();
    }
    if (_onlyUnfinished) {
      list = list.where((e) => !state.progressOf(e.id).completed).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(module?.title ?? '全部实验'),
        actions: [
          IconButton(
            tooltip: '只看未完成',
            onPressed: () => setState(() => _onlyUnfinished = !_onlyUnfinished),
            icon: Icon(
              _onlyUnfinished
                  ? Icons.filter_alt_rounded
                  : Icons.filter_alt_outlined,
              color: _onlyUnfinished ? AppColors.primary : AppColors.textDim,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (module != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  module.description,
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 12.5, height: 1.6),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Subject.values)
                  _FilterChip(
                    label: s.label,
                    color: s.color,
                    selected: _subject == s,
                    onTap: () => setState(
                        () => _subject = _subject == s ? null : s),
                  ),
                for (final st in GradeStage.values)
                  _FilterChip(
                    label: st.label,
                    color: AppColors.info,
                    selected: _stage == st,
                    onTap: () => setState(
                        () => _stage = _stage == st ? null : st),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.filter_alt_off_rounded,
                    title: '没有符合条件的实验',
                    description: '调整筛选条件试试',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final exp = list[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ExploreCard(
                          experiment: exp,
                          progress: state.progressOf(exp.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.6) : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textDim,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.experiment, required this.progress});

  final Experiment experiment;
  final ExperimentProgress progress;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExperimentPage(experimentId: experiment.id),
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: experiment.subject.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              _iconFor(experiment.subject),
              color: experiment.subject.color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  experiment.title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  experiment.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 12),
                ),
                const SizedBox(height: 8),
                ProgressRow(
                  ratio: progress.ratio,
                  color: experiment.subject.color,
                  height: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textFaint, size: 20),
        ],
      ),
    );
  }

  static IconData _iconFor(Subject s) {
    switch (s) {
      case Subject.physics:
        return Icons.bolt_rounded;
      case Subject.chemistry:
        return Icons.science_rounded;
      case Subject.biology:
        return Icons.biotech_rounded;
      case Subject.mathematics:
        return Icons.calculate_rounded;
      case Subject.technology:
        return Icons.memory_rounded;
      case Subject.science:
        return Icons.explore_rounded;
    }
  }
}
