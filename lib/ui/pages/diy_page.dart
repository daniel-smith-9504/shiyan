import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../domain/diy.dart';
import '../../state/app_state.dart';
import '../widgets/common.dart';

/// DIY 实验室：自己拼装实验装置
///
/// 左侧是器材库，右侧是已拼装的装置与推导出的读数。
/// 拼好的装置可以保存下来，在「我的」页面查看和继续编辑。
class DiyPage extends StatefulWidget {
  const DiyPage({super.key});

  @override
  State<DiyPage> createState() => _DiyPageState();
}

class _DiyPageState extends State<DiyPage> {
  PartCategory _category = PartCategory.source;
  final List<String> _placed = [];
  String _name = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final result = DiyCalculator.compute(_placed);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的实验室'),
        actions: [
          IconButton(
            tooltip: '保存装置',
            onPressed: _placed.isEmpty ? null : _save,
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final library = _buildLibrary(context);
          final workbench = _buildWorkbench(context, result, state);

          if (!wide) {
            return Column(
              children: [
                Expanded(child: workbench),
                const Divider(height: 1),
                SizedBox(height: 220, child: library),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 300, child: library),
              const VerticalDivider(width: 1),
              Expanded(child: workbench),
            ],
          );
        },
      ),
    );
  }

  // ───────────────────────── 器材库 ─────────────────────────
  Widget _buildLibrary(BuildContext context) {
    final parts = PartLibrary.byCategory(_category);
    return Container(
      color: AppColors.bg,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('器材库',
              style: TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in PartCategory.values)
                ChoiceChip(
                  label: Text(c.label),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: _category == c ? AppColors.bg : AppColors.textDim,
                  ),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.bgPanel,
                  side: BorderSide.none,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                for (final p in parts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LabCard(
                      onTap: () => setState(() => _placed.add(p.id)),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(p.category.icon,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        color: AppColors.text, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(p.description,
                                    style: const TextStyle(
                                        color: AppColors.textFaint,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                          const Icon(Icons.add_circle_outline,
                              size: 18, color: AppColors.textFaint),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 工作台 ─────────────────────────
  Widget _buildWorkbench(BuildContext context, DiyResult result, AppState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.handyman_outlined,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text('我的装置',
                      style: TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${_placed.length} 件器材',
                      style: const TextStyle(
                          color: AppColors.textFaint, fontSize: 12)),
                  if (_placed.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(_placed.clear),
                      child: const Text('清空'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_placed.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    '从左侧器材库中点选器材，拼装出你自己的实验装置',
                    style: TextStyle(color: AppColors.textFaint, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _placed.length; i++)
                      InputChip(
                        label: Text(PartLibrary.byId(_placed[i])?.name ?? _placed[i]),
                        onDeleted: () => setState(() => _placed.removeAt(i)),
                        deleteIcon: const Icon(Icons.close, size: 15),
                        backgroundColor: AppColors.bgPanel,
                        labelStyle: const TextStyle(
                            color: AppColors.text, fontSize: 12),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(color: AppColors.text, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: '给装置起个名字',
                        hintStyle: const TextStyle(
                            color: AppColors.textFaint, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.bgPanel,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(color: AppColors.divider),
                        ),
                      ),
                      onChanged: (v) => _name = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: _placed.isEmpty ? null : _save,
                    icon: const Icon(Icons.save_outlined, size: 16),
                    label: const Text('保存'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (result.readings.isNotEmpty) ...[
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle(
                  title: '装置读数',
                  icon: Icons.speed_rounded,
                  subtitle: '由拼装的器材推导得到',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final r in result.readings.entries)
                      Container(
                        width: 150,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.bgPanel,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.value.name,
                                style: const TextStyle(
                                    color: AppColors.textFaint, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(r.value.display,
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (result.equations.isNotEmpty)
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle(
                  title: '推导过程',
                  icon: Icons.calculate_outlined,
                  subtitle: '每一步都可以追溯到所用公式',
                ),
                const SizedBox(height: 10),
                for (final e in result.equations)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(e,
                        style: const TextStyle(
                            color: AppColors.textDim,
                            fontSize: 12,
                            fontFamily: 'KaiwuSans')),
                  ),
              ],
            ),
          ),
        if (result.warnings.isNotEmpty) ...[
          const SizedBox(height: 14),
          for (final w in result.warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      size: 15, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(w,
                        style: const TextStyle(
                            color: AppColors.warning, fontSize: 12)),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 14),
        LabCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle(
                title: '快速示例',
                icon: Icons.auto_awesome_outlined,
                subtitle: '一键装好一个典型装置',
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in PartCategory.values)
                    ActionChip(
                      label: Text(c.label),
                      onPressed: () => setState(
                          () => _placed.addAll(DiyCalculator.presets(c))),
                      backgroundColor: AppColors.bgPanel,
                      labelStyle: const TextStyle(
                          color: AppColors.textDim, fontSize: 12),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildSaved(context, state),
      ],
    );
  }

  Widget _buildSaved(BuildContext context, AppState state) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle(
            title: '我保存的装置',
            icon: Icons.bookmark_outline_rounded,
            subtitle: '保存在本机，可随时继续编辑',
          ),
          const SizedBox(height: 10),
          if (state.diyExperiments.isEmpty)
            const Text('还没有保存过装置',
                style: TextStyle(color: AppColors.textFaint, fontSize: 12))
          else
            for (final e in state.diyExperiments)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(e.name,
                    style: const TextStyle(
                        color: AppColors.text, fontSize: 13)),
                subtitle: Text(
                    '${e.parts.length} 件器材 · '
                    '${e.parts.map((p) => PartLibrary.byId(p)?.name ?? p).join("、")}',
                    style: const TextStyle(
                        color: AppColors.textFaint, fontSize: 11)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '载入',
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      color: AppColors.textDim,
                      onPressed: () => setState(() {
                        _placed
                          ..clear()
                          ..addAll(e.parts);
                        _name = e.name;
                      }),
                    ),
                    IconButton(
                      tooltip: '删除',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: AppColors.danger,
                      onPressed: () => context.read<AppState>().removeDiy(e.id),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.trim().isEmpty
        ? '我的装置 ${DateTime.now().month}/${DateTime.now().day}'
        : _name.trim();
    await context.read<AppState>().addDiy(
          DiyExperiment(
            id: 'diy-${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            parts: List.of(_placed),
            createdAt: DateTime.now(),
          ),
        );
    if (!mounted) return;
    setState(() => _name = '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已保存「$name」')),
    );
  }
}
