import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../widgets/common.dart';

/// 帮助页
///
/// 对应原版的「帮助」与「帮助中心」入口。内容全部内置在应用里，
/// 不联网、不跳转外部文档。
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _faqs = <(String, String)>[
    ('这个应用要联网吗？',
        '不需要。开物实验室完全离线运行，所有实验、题目和你的学习记录都存在你自己的设备上，'
            '不会上传到任何服务器。'),
    ('我的学习记录存在哪里？',
        '存在手机本地的应用存储里。在「我的」页可以随时导出成一个备份文件，'
            '也可以把备份文件导回来恢复。'),
    ('实验做完了显示「暂无装置」怎么办？',
        '少数实验是纸笔推导型的，本身没有可交互装置。这类实验照样有知识点和配套练习题，'
            '可以直接做题巩固。'),
    ('题目做错了在哪里看？',
        '「我的」页的错题本会收集所有做错的题，可以一键重做。'),
    ('怎么把实验分享给别人？',
        '在实验页点右上角的分享按钮，会生成一段实验摘要，'
            '由你决定存到本地还是发给同学，应用不会替你上传。'),
    ('字体显示成方框怎么办？',
        '应用内置了中文字体，若个别生僻字缺失，多半是字体本身没收录该字，'
            '不影响其余内容的使用。'),
    ('怎样清空我的记录重新开始？',
        '「我的」页 → 设置 → 清除学习记录。注意这个操作不可撤销，'
            '建议先导出备份。'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('帮助')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const InfoBanner(
            icon: Icons.help_outline_rounded,
            color: AppColors.primary,
            text: '这里汇总了常见问题和使用说明，全部内容离线可用。',
          ),
          const SizedBox(height: 20),
          const SectionTitle(
            title: '常见问题',
            icon: Icons.quiz_outlined,
            color: AppColors.info,
          ),
          const SizedBox(height: 12),
          for (final f in _faqs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LabCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.$1,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f.$2,
                      style: const TextStyle(
                        color: AppColors.textDim,
                        fontSize: 12.5,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          const SectionTitle(
            title: '关于',
            icon: Icons.info_outline_rounded,
            color: AppColors.textDim,
          ),
          const SizedBox(height: 12),
          const LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '开物实验室 v1.0.0',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '一个面向中学生的虚拟实验室：物理、化学、生物、科学、数学与信息技术，'
                  '全部功能永久免费，不设任何付费点。',
                  style: TextStyle(
                    color: AppColors.textDim,
                    fontSize: 12.5,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
