import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../content/labs.dart';
import '../../content/modules.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../domain/textbook.dart';
import '../../state/app_state.dart';
import '../../state/tutor.dart';
import '../widgets/common.dart';
import 'bank_page.dart';
import 'diy_page.dart';
import 'exam_page.dart';
import 'experiment_page.dart';
import 'explore_page.dart';
import 'labs_page.dart';
import 'plan_page.dart';
import 'textbook_page.dart';

/// 首页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchCtrl = TextEditingController();
  String _keyword = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// 「继续学习」优先展示做到一半的实验，其次是还没开始的实验
  List<Experiment> _recommended(AppState state) {
    final all = Catalog.experiments;
    final inProgress = all
        .where((e) {
          final p = state.progressOf(e.id);
          return p.stepsDone > 0 && !p.completed;
        })
        .toList()
      ..sort((a, b) => state.progressOf(b.id).lastPlayedAt
              ?.compareTo(state.progressOf(a.id).lastPlayedAt ?? DateTime(0)) ??
          0);
    final result = <Experiment>[...inProgress];
    for (final e in all) {
      if (result.length >= 4) break;
      if (!result.any((x) => x.id == e.id) &&
          !state.progressOf(e.id).completed) {
        result.add(e);
      }
    }
    return result.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final modules = ContentModules.all;
    final recommended = _recommended(state);
    final keyword = _keyword;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(Icons.science_rounded,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '开物实验室',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${state.profile.nickname}，欢迎回来',
                            style: const TextStyle(
                                color: AppColors.textDim, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    const FreeBadge(),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _keyword = v),
                  decoration: InputDecoration(
                    hintText: '搜索实验、知识点或器材',
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 20, color: AppColors.textFaint),
                    suffixIcon: keyword.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            color: AppColors.textFaint,
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _keyword = '');
                            },
                          ),
                  ),
                ),
              ),
            ),
            if (keyword.isNotEmpty)
              _SearchResults(keyword: keyword)
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: InfoBanner(
                    icon: Icons.volunteer_activism_rounded,
                    color: AppColors.primary,
                    text: '共 ${Catalog.experiments.length} 个可交互实验、'
                        '${Catalog.allQuestions.length} 道配套题目，'
                        '面向中学生的虚拟实验室，全部内容永久免费。',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: SectionTitle(
                    title: '学习概览',
                    icon: Icons.insights_rounded,
                    color: AppColors.info,
                    subtitle: Tutor.encourage(state.accuracy),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          label: '已完成实验',
                          value: '${state.completedCount}',
                          icon: Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          label: '答题正确率',
                          value: state.attempts.isEmpty
                              ? '—'
                              : '${(state.accuracy * 100).round()}%',
                          icon: Icons.emoji_events_rounded,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          label: '收藏实验',
                          value: '${state.bookmarks.length}',
                          icon: Icons.bookmark_rounded,
                          color: AppColors.technology,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: SectionTitle(
                    title: '继续学习',
                    icon: Icons.play_circle_outline_rounded,
                    color: AppColors.primary,
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ExplorePage()),
                      ),
                      child: const Text('全部实验'),
                    ),
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: recommended.length,
                itemBuilder: (context, i) {
                  final exp = recommended[i];
                  final p = state.progressOf(exp.id);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: _ExperimentCard(experiment: exp, progress: p),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: _TextbookEntry(
                    textbook: state.textbook,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TextbookPage()),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: SectionTitle(
                    title: '快捷入口',
                    icon: Icons.bolt_rounded,
                    color: AppColors.warning,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.quiz_rounded,
                          color: AppColors.info,
                          title: '题库',
                          subtitle: '${Catalog.allQuestions.length} 道题',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BankPage()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.description_rounded,
                          color: AppColors.chemistry,
                          title: '组卷考试',
                          subtitle: '随机抽题限时',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ExamPage()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.handyman_rounded,
                          color: AppColors.primary,
                          title: '自由操作台',
                          subtitle: '随便拼装探索',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const DiyPage()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.calendar_month_rounded,
                          color: AppColors.success,
                          title: '学习计划',
                          subtitle: '按天排任务',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PlanPage()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: SectionTitle(
                    title: '实验室',
                    icon: Icons.science_rounded,
                    color: AppColors.chemistry,
                    subtitle: '按 15 个实验室组织，和课本章节对得上',
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LabsPage()),
                      ),
                      child: const Text('全部实验室'),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: _LabsStrip(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: const SectionTitle(
                    title: '知识模块',
                    icon: Icons.folder_open_rounded,
                    color: AppColors.chemistry,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final m in modules)
                        _ModuleChip(
                          module: m,
                          count: Catalog.experimentsOf(m.id).length,
                        ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textFaint, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 首页上的实验室横滑条
class _LabsStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ContentLabs.all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final lab = ContentLabs.all[i];
          final color = lab.subject.color;
          return InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LabsPage()),
            ),
            child: Container(
              width: 118,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_labIcon(lab.icon), color: color, size: 20),
                  const SizedBox(height: 10),
                  Text(
                    lab.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${Catalog.experimentsOfModules(lab.moduleIds).length} 个实验',
                    style: const TextStyle(
                        color: AppColors.textFaint, fontSize: 11),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

IconData _labIcon(String name) {
  switch (name) {
    case 'push':
      return Icons.fitness_center_rounded;
    case 'bolt':
      return Icons.bolt_rounded;
    case 'chemistry':
      return Icons.science_rounded;
    case 'light':
      return Icons.wb_sunny_rounded;
    case 'thermal':
      return Icons.thermostat_rounded;
    case 'flask':
      return Icons.biotech_rounded;
    case 'organic':
      return Icons.category_rounded;
    case 'history':
      return Icons.history_edu_rounded;
    case 'math':
      return Icons.functions_rounded;
    case 'science':
      return Icons.explore_rounded;
    case 'biology':
      return Icons.biotech_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'run':
      return Icons.directions_run_rounded;
    case 'function':
      return Icons.calculate_rounded;
    case 'chip':
      return Icons.memory_rounded;
    default:
      return Icons.science_rounded;
  }
}

class _ModuleChip extends StatelessWidget {
  const _ModuleChip({required this.module, required this.count});

  final ModuleNode module;
  final int count;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExplorePage(moduleId: module.id),
        ),
      ),
      child: Container(
        width: 158,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SubjectChip(subject: module.subject, compact: true),
            const SizedBox(height: 8),
            Text(
              module.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$count 个实验 · ${module.stage.label}',
              style: const TextStyle(color: AppColors.textFaint, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.keyword});

  final String keyword;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final results = Catalog.search(keyword);
    if (results.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: '没有找到相关实验',
          description: '试试更换关键词，比如「杠杆」「显微镜」「电阻」',
        ),
      );
    }
    return SliverList.builder(
      itemCount: results.length,
      itemBuilder: (context, i) {
        final exp = results[i];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: _ExperimentCard(experiment: exp, progress: state.progressOf(exp.id)),
        );
      },
    );
  }
}

/// 实验卡片
class _ExperimentCard extends StatelessWidget {
  const _ExperimentCard({required this.experiment, required this.progress});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectChip(subject: experiment.subject, compact: true),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.bgPanel,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  experiment.kind.label,
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 10),
                ),
              ),
              const Spacer(),
              if (progress.completed)
                const Icon(Icons.check_circle_rounded,
                    size: 16, color: AppColors.success),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            experiment.title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            experiment.subtitle,
            style: const TextStyle(
              color: AppColors.textDim,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 13, color: AppColors.textFaint),
              const SizedBox(width: 4),
              Text(
                '${experiment.durationMinutes} 分钟',
                style: const TextStyle(
                    color: AppColors.textFaint, fontSize: 11),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.list_alt_rounded,
                  size: 13, color: AppColors.textFaint),
              const SizedBox(width: 4),
              Text(
                '${experiment.steps.length} 步',
                style: const TextStyle(
                    color: AppColors.textFaint, fontSize: 11),
              ),
              const Spacer(),
              SizedBox(
                width: 96,
                child: ProgressRow(
                  ratio: progress.ratio,
                  color: experiment.subject.color,
                  showText: false,
                  height: 4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 教材同步入口
class _TextbookEntry extends StatelessWidget {
  const _TextbookEntry({required this.textbook, required this.onTap});

  final Textbook textbook;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      color: AppColors.primary.withValues(alpha: 0.07),
      borderColor: AppColors.primary.withValues(alpha: 0.25),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.menu_book_rounded,
                size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '教材同步',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '当前：${textbook.label} · 按课本章节找实验',
                  style: const TextStyle(
                      color: AppColors.textDim, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 20, color: AppColors.primary),
        ],
      ),
    );
  }
}
