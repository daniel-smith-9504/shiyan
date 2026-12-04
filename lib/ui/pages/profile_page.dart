import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../content/catalog.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../domain/textbook.dart';
import '../../state/app_state.dart';
import '../../state/tutor.dart';
import '../widgets/common.dart';
import 'diy_page.dart';
import 'experiment_page.dart';
import 'guide_page.dart';
import 'help_page.dart';
import 'homework_page.dart';
import 'plan_page.dart';
import 'practice_page.dart';

/// 我的
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.profile.nickname,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.profile.stage.label}'
                        '${state.profile.grade > 0 ? ' · ${state.profile.grade} 年级' : ''}',
                        style: const TextStyle(
                            color: AppColors.textDim, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const FreeBadge(label: '全部功能免费'),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    label: '已完成',
                    value: '${state.completedCount}',
                    icon: Icons.task_alt_rounded,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: '进行中',
                    value: '${state.startedCount}',
                    icon: Icons.play_circle_rounded,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: '正确率',
                    value: state.attempts.isEmpty
                        ? '—'
                        : '${(state.accuracy * 100).round()}%',
                    icon: Icons.trending_up_rounded,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '学习偏好',
              icon: Icons.tune_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            LabCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '昵称',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: state.profile.nickname,
                    onFieldSubmitted: (v) => context
                        .read<AppState>()
                        .updateProfile(nickname: v.trim().isEmpty ? '同学' : v.trim()),
                    decoration: const InputDecoration(hintText: '给自己起个名字'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '学段',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in GradeStage.values)
                        ChoiceChip(
                          label: Text(s.label),
                          selected: state.profile.stage == s,
                          onSelected: (_) => context
                              .read<AppState>()
                              .updateProfile(stage: s),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '教材版本',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in Textbook.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: state.textbook == t,
                          onSelected: (_) => context
                              .read<AppState>()
                              .setTextbook(t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '感兴趣的学科',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in Subject.values)
                        FilterChip(
                          label: Text(s.label),
                          selected: state.profile.subjects.contains(s),
                          onSelected: (sel) {
                            final set = {...state.profile.subjects};
                            if (sel) {
                              set.add(s);
                            } else {
                              set.remove(s);
                            }
                            context.read<AppState>().updateProfile(subjects: set);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionTitle(
              title: '全部功能 · 永久免费',
              subtitle: '开物实验室不设付费点，功能全部开放',
              icon: Icons.card_giftcard_rounded,
              color: AppColors.success,
            ),
            const SizedBox(height: 12),
            for (final e in state.entitlements)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LabCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(e.icon ?? Icons.check_rounded,
                          color: AppColors.success, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.title,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              e.description,
                              style: const TextStyle(
                                  color: AppColors.textDim,
                                  fontSize: 12,
                                  height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        '¥0',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '我的收藏',
              icon: Icons.bookmark_rounded,
              color: AppColors.warning,
            ),
            const SizedBox(height: 12),
            if (state.bookmarks.isEmpty)
              const LabCard(
                child: Text(
                  '还没有收藏的实验。点击实验页右上角的书签图标即可收藏。',
                  style: TextStyle(color: AppColors.textDim, fontSize: 12.5, height: 1.6),
                ),
              )
            else
              for (final b in state.bookmarks)
                if (Catalog.byId(b.experimentId) != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LabCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ExperimentPage(
                              experimentId: b.experimentId),
                        ),
                      ),
                      child: Row(
                        children: [
                          SubjectChip(
                              subject: Catalog.byId(b.experimentId)!.subject,
                              compact: true),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              Catalog.byId(b.experimentId)!.title,
                              style: const TextStyle(
                                  color: AppColors.text, fontSize: 14),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                size: 16, color: AppColors.textFaint),
                            onPressed: () => context
                                .read<AppState>()
                                .toggleBookmark(b.experimentId),
                          ),
                        ],
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '自由操作台',
              icon: Icons.handyman_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            LabCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DiyPage()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline,
                      size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.diyExperiments.isEmpty
                          ? '还没有保存过装置，去自由拼装一个吧'
                          : '已保存 ${state.diyExperiments.length} 个装置',
                      style: const TextStyle(
                          color: AppColors.textDim, fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.textFaint),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '学习计划',
              icon: Icons.calendar_month_rounded,
              color: AppColors.success,
            ),
            const SizedBox(height: 12),
            LabCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlanPage()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_note_rounded,
                      size: 20, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.plans.isEmpty
                          ? '还没有学习计划，去排一份吧'
                          : '共 ${state.plans.length} 份计划，'
                              '已完成 ${state.plans.fold<int>(0, (a, p) => a + p.doneCount)} 个任务',
                      style: const TextStyle(
                          color: AppColors.textDim, fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.textFaint),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '我的作业',
              icon: Icons.assignment_rounded,
              color: AppColors.info,
            ),
            const SizedBox(height: 12),
            LabCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HomeworkPage()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.assignment_outlined,
                      size: 20, color: AppColors.info),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.homeworks.isEmpty
                          ? '还没有作业，去组建一份自己的作业单'
                          : '共 ${state.homeworks.length} 份作业，'
                              '已完成 ${state.homeworks.fold<int>(0, (a, h) => a + h.doneCount)} 道题',
                      style: const TextStyle(
                          color: AppColors.textDim, fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.textFaint),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '错题本',
              icon: Icons.error_outline_rounded,
              color: AppColors.danger,
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final wrong = state.wrongQuestions;
                if (wrong.isEmpty) {
                  return const LabCard(
                    child: Text(
                      '错题本是空的，继续保持！',
                      style:
                          TextStyle(color: AppColors.textDim, fontSize: 12.5),
                    ),
                  );
                }
                return LabCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '共 ${wrong.length} 道错题',
                        style: const TextStyle(
                            color: AppColors.text, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Tutor.encourage(state.accuracy),
                        style: const TextStyle(
                            color: AppColors.textDim,
                            fontSize: 12.5,
                            height: 1.6),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PracticePage(
                              questionIds: wrong.map((q) => q.id).toList(),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.replay_rounded, size: 18),
                        label: const Text('重做错题'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '学习记录备份',
              subtitle: '数据只存在你自己的设备上，可随时导出 / 导入',
              icon: Icons.backup_rounded,
              color: AppColors.info,
            ),
            const SizedBox(height: 12),
            LabCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '把实验进度、答题记录、收藏与自定义装置打包成一个文件，'
                    '换设备或清理数据前记得先备份。',
                    style: TextStyle(
                        color: AppColors.textDim, fontSize: 12.5, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  if (!state.backupSupported)
                    const Text(
                      '当前环境不支持文件读写，暂无法导出 / 导入。',
                      style: TextStyle(
                          color: AppColors.warning, fontSize: 12.5),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _export(context),
                            icon: const Icon(Icons.file_upload_rounded,
                                size: 18),
                            label: const Text('导出备份'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _import(context),
                            icon: const Icon(Icons.file_download_rounded,
                                size: 18),
                            label: const Text('导入备份'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '分享与帮助',
              icon: Icons.ios_share_rounded,
              color: AppColors.chemistry,
            ),
            const SizedBox(height: 12),
            LabCard(
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.share_rounded,
                          color: AppColors.chemistry, size: 20),
                      title: const Text('分享学习小结',
                          style: TextStyle(color: AppColors.text, fontSize: 14)),
                      subtitle: Text(
                        state.shareSupported
                            ? '生成一段文字摘要，保存或发给你的同学'
                            : '当前环境不支持分享',
                        style: const TextStyle(
                            color: AppColors.textDim, fontSize: 12),
                      ),
                      onTap: () => _shareSummary(context),
                    ),
                    const Divider(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.help_outline_rounded,
                          color: AppColors.info, size: 20),
                      title: const Text('帮助',
                          style: TextStyle(color: AppColors.text, fontSize: 14)),
                      subtitle: const Text(
                        '常见问题与使用说明',
                        style:
                            TextStyle(color: AppColors.textDim, fontSize: 12),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const HelpPage()),
                      ),
                    ),
                    const Divider(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.warning, size: 20),
                      title: const Text('重新查看引导页',
                          style: TextStyle(color: AppColors.text, fontSize: 14)),
                      subtitle: const Text(
                        '回顾一下四大入口怎么用',
                        style:
                            TextStyle(color: AppColors.textDim, fontSize: 12),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const GuidePage()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionTitle(
              title: '设置',
              icon: Icons.settings_rounded,
              color: AppColors.textDim,
            ),
            const SizedBox(height: 12),
            LabCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: state.soundEnabled,
                    activeThumbColor: AppColors.primary,
                    title: const Text('音效与提示',
                        style:
                            TextStyle(color: AppColors.text, fontSize: 14)),
                    subtitle: const Text('操作反馈提示音',
                        style:
                            TextStyle(color: AppColors.textDim, fontSize: 12)),
                    onChanged: (v) => context.read<AppState>().setSound(v),
                  ),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.danger, size: 20),
                    title: const Text('清除学习记录',
                        style:
                            TextStyle(color: AppColors.danger, fontSize: 14)),
                    onTap: () => _confirmReset(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                '开物实验室 v1.0.0 · 全部功能永久免费',
                style: TextStyle(color: AppColors.textFaint, fontSize: 11.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 分享学习小结：把本地统计拼成一段文字，交给系统分享面板。
  Future<void> _shareSummary(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final minutes = (state.totalSimSeconds / 60).round();
    final text = StringBuffer()
      ..writeln('【开物实验室 · 学习小结】')
      ..writeln('已完成实验：${state.completedCount} 个')
      ..writeln('进行中实验：${state.startedCount} 个')
      ..writeln('答题正确率：'
          '${state.attempts.isEmpty ? '暂无记录' : '${(state.accuracy * 100).round()}%'}')
      ..writeln('收藏实验：${state.bookmarks.length} 个')
      ..writeln('实验操作时长：约 $minutes 分钟');
    try {
      final result = await state.shareText(text.toString(),
          filename: 'kaiwu_lab_summary.txt');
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

  Future<void> _export(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final location = await state.exportBackup();
      messenger.showSnackBar(SnackBar(
        content: Text('备份已保存：$location'),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('导出失败：$e'),
        backgroundColor: AppColors.danger,
      ));
    }
  }

  Future<void> _import(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('导入备份',
            style: TextStyle(color: AppColors.text, fontSize: 16)),
        content: const Text(
          '导入会用备份文件里的数据覆盖当前的学习记录。确定要继续吗？',
          style:
              TextStyle(color: AppColors.textDim, fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('确定导入'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final result = await state.importBackup();
      if (result == null) return; // 用户取消了文件选择
      messenger.showSnackBar(SnackBar(
        content: Text(result),
        backgroundColor: AppColors.success,
      ));
    } on FormatException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('无法导入：${e.message}'),
        backgroundColor: AppColors.danger,
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('导入失败：$e'),
        backgroundColor: AppColors.danger,
      ));
    }
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('清除学习记录',
            style: TextStyle(color: AppColors.text, fontSize: 16)),
        content: const Text(
          '会清除你的实验进度、答题记录与收藏，且无法恢复。确定要继续吗？',
          style: TextStyle(color: AppColors.textDim, fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<AppState>().resetAll();
              Navigator.of(ctx).pop();
            },
            child: const Text('确定清除'),
          ),
        ],
      ),
    );
  }
}
