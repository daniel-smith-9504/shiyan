import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../content/textbooks.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../domain/textbook.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';
import 'experiment_page.dart';

/// 教材同步：按教材章节浏览实验
class TextbookPage extends StatefulWidget {
  const TextbookPage({super.key});

  @override
  State<TextbookPage> createState() => _TextbookPageState();
}

class _TextbookPageState extends State<TextbookPage> {
  Subject _subject = Subject.physics;
  GradeStage _stage = GradeStage.junior;

  /// 只显示当前教材确实有章节数据的学科 / 学段组合
  void _normalize(Textbook textbook) {
    final combos = <(Subject, GradeStage)>[];
    for (final s in Subject.values) {
      for (final st in GradeStage.values) {
        if (Textbooks.hasChapters(textbook, s, st)) combos.add((s, st));
      }
    }
    if (combos.isEmpty) return;
    if (!combos.contains((_subject, _stage))) {
      _subject = combos.first.$1;
      _stage = combos.first.$2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textbook = state.textbook;
    _normalize(textbook);

    final chapters = Textbooks.chaptersOf(textbook, _subject, _stage);
    final volumes = Textbooks.volumesOf(textbook, _subject, _stage);
    final experimentTotal = chapters
        .fold<int>(0, (a, c) => a + c.experimentIds.length);

    return Scaffold(
      appBar: AppBar(title: const Text('教材同步')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _TextbookPicker(
            current: textbook,
            onChanged: (t) => context.read<AppState>().setTextbook(t),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Subject.values)
                if (_subjectsFor(textbook).contains(s))
                  _Chip(
                    label: s.label,
                    color: s.color,
                    selected: _subject == s,
                    onTap: () => setState(() => _subject = s),
                  ),
              const SizedBox(width: 4),
              for (final st in GradeStage.values)
                if (_stagesFor(textbook, _subject).contains(st))
                  _Chip(
                    label: st.label,
                    color: AppColors.info,
                    selected: _stage == st,
                    onTap: () => setState(() => _stage = st),
                  ),
            ],
          ),
          const SizedBox(height: 16),
          if (chapters.isEmpty)
            const EmptyState(
              icon: Icons.menu_book_rounded,
              title: '这套教材暂未收录该学科',
              description: '可以切换到「通用」按知识点浏览全部实验',
            )
          else ...[
            InfoBanner(
              text: '${textbook.label} · ${_subject.label}${_stage.label}'
                  ' 共 ${chapters.length} 个章节、$experimentTotal 个实验。'
                  '未标注实验的章节正在制作中。',
              icon: Icons.menu_book_rounded,
              color: _subject.color,
            ),
            const SizedBox(height: 16),
            for (final volume in volumes) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 4),
                child: Text(
                  volume,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final chapter in chapters.where((c) => c.volume == volume))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ChapterCard(
                    chapter: chapter,
                    progress: state,
                  ),
                ),
              const SizedBox(height: 6),
            ],
          ],
        ],
      ),
    );
  }

  List<Subject> _subjectsFor(Textbook t) => Subject.values
      .where((s) => GradeStage.values.any((st) => Textbooks.hasChapters(t, s, st)))
      .toList();

  List<GradeStage> _stagesFor(Textbook t, Subject s) => GradeStage.values
      .where((st) => Textbooks.hasChapters(t, s, st))
      .toList();
}

class _TextbookPicker extends StatelessWidget {
  const _TextbookPicker({required this.current, required this.onChanged});

  final Textbook current;
  final ValueChanged<Textbook> onChanged;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.library_books_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text(
                '选择你学校的教材',
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                current.publisher,
                style: const TextStyle(
                    color: AppColors.textFaint, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in Textbook.values)
                _Chip(
                  label: t.label,
                  color: AppColors.primary,
                  selected: current == t,
                  onTap: () => onChanged(t),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapter, required this.progress});

  final TextbookChapter chapter;
  final AppState progress;

  @override
  Widget build(BuildContext context) {
    final experiments = chapter.experimentIds
        .map(Catalog.byId)
        .whereType<Experiment>()
        .toList();
    final done = experiments
        .where((e) => progress.progressOf(e.id).completed)
        .length;

    return LabCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: chapter.subject.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(Icons.auto_stories_rounded,
              size: 17, color: chapter.subject.color),
        ),
        title: Text(
          chapter.title,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            experiments.isEmpty
                ? '该章节实验正在制作'
                : '${chapter.section} · $done/${experiments.length} 已完成',
            style: TextStyle(
              color: experiments.isEmpty
                  ? AppColors.textFaint
                  : AppColors.textDim,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ),
        children: [
          if (experiments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '这一章对应的实验还在开发中，可以先去「全部实验」找相近的内容。',
                  style: TextStyle(
                      color: AppColors.textFaint, fontSize: 12, height: 1.6),
                ),
              ),
            )
          else
            for (final e in experiments)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _ExperimentRow(
                  experiment: e,
                  done: progress.progressOf(e.id).completed,
                ),
              ),
        ],
      ),
    );
  }
}

class _ExperimentRow extends StatelessWidget {
  const _ExperimentRow({required this.experiment, required this.done});

  final Experiment experiment;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExperimentPage(experimentId: experiment.id),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.bgPanel,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.play_circle_outline_rounded,
              size: 17,
              color: done ? AppColors.success : AppColors.textFaint,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                experiment.title,
                style: const TextStyle(color: AppColors.text, fontSize: 13),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 16, color: AppColors.textFaint),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color:
              selected ? color.withValues(alpha: 0.18) : AppColors.bgCard,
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
