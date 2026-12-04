import 'package:material_ui/material_ui.dart';

import '../../content/catalog.dart';
import '../../content/labs.dart';
import '../../content/modules.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../widgets/common.dart';
import 'explore_page.dart';

/// 实验室首页
///
/// 对应原版的 15 个实验室入口：每个实验室是一个知识领域，
/// 里面挂着若干知识模块，点进去可以看到该实验室下的全部实验。
class LabsPage extends StatelessWidget {
  const LabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('实验室')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const InfoBanner(
            icon: Icons.science_rounded,
            color: AppColors.primary,
            text: '按实验室来组织实验，和课本章节对得上；'
                '每个实验室下还有更细的知识模块。',
          ),
          const SizedBox(height: 16),
          for (final lab in ContentLabs.all)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _LabCard(lab: lab),
            ),
        ],
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  const _LabCard({required this.lab});

  final LabNode lab;

  @override
  Widget build(BuildContext context) {
    final modules = lab.moduleIds
        .map(ContentModules.byId)
        .whereType<ModuleNode>()
        .toList();
    final total = Catalog.experimentsOfModules(lab.moduleIds).length;
    final color = lab.subject.color;

    return LabCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => _LabDetailPage(lab: lab)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(_iconFor(lab), color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lab.title,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      lab.description,
                      style: const TextStyle(
                          color: AppColors.textDim, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textFaint, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in modules)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.bgPanel,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    m.title,
                    style: const TextStyle(
                        color: AppColors.textDim, fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$total 个实验 · ${modules.length} 个知识模块',
            style: const TextStyle(color: AppColors.textFaint, fontSize: 11),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(LabNode lab) {
    switch (lab.icon) {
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
}

class _LabDetailPage extends StatelessWidget {
  const _LabDetailPage({required this.lab});

  final LabNode lab;

  @override
  Widget build(BuildContext context) {
    final modules = lab.moduleIds
        .map(ContentModules.byId)
        .whereType<ModuleNode>()
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(lab.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          InfoBanner(
            icon: Icons.science_rounded,
            color: lab.subject.color,
            text: lab.description,
          ),
          const SizedBox(height: 18),
          for (final m in modules)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LabCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ExplorePage(moduleId: m.id),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            m.description,
                            style: const TextStyle(
                                color: AppColors.textDim, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${Catalog.experimentsOf(m.id).length} 个实验',
                      style: const TextStyle(
                          color: AppColors.textFaint, fontSize: 11.5),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textFaint, size: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
