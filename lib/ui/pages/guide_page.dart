import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../state/app_state.dart';

/// 首次引导页
///
/// 对应原版的 `tryGuide` 首次引导：第一次打开应用时依次介绍四大入口，
/// 看完后不再自动出现（可在「我的」页重新查看）。
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.onFinished});

  /// 引导结束后的回调；不传则直接返回上一页
  final VoidCallback? onFinished;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _controller = PageController();
  int _index = 0;

  static const _pages = <_GuideStep>[
    _GuideStep(
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
      title: '实验室',
      description: '每个实验都有可交互的装置，分步骤引导你完成，'
          '读数会随操作实时变化。',
    ),
    _GuideStep(
      icon: Icons.handyman_rounded,
      color: AppColors.chemistry,
      title: '自由操作台',
      description: '自己挑器材拼一个装置，调参数、存下来，'
          '像在真实实验室里一样随便试。',
    ),
    _GuideStep(
      icon: Icons.description_rounded,
      color: AppColors.info,
      title: '题库与考试',
      description: '每个实验都配了练习题，可以随机抽题限时组卷，'
          '做错的题自动进错题本。',
    ),
    _GuideStep(
      icon: Icons.lightbulb_rounded,
      color: AppColors.warning,
      title: '学习建议',
      description: '根据你的答题情况给出下一步该练什么的建议，'
          '所有计算都在本地完成。',
    ),
  ];

  void _finish() {
    context.read<AppState>().markGuideSeen();
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _GuideBody(step: _pages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    Container(
                      width: i == _index ? 20 : 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.primary
                            : AppColors.divider,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (last) {
                        _finish();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(last ? '开始使用' : '下一步'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideStep {
  const _GuideStep({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
}

class _GuideBody extends StatelessWidget {
  const _GuideBody({required this.step});

  final _GuideStep step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: step.color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: step.color.withValues(alpha: 0.4)),
            ),
            child: Icon(step.icon, color: step.color, size: 44),
          ),
          const SizedBox(height: 28),
          Text(
            step.title,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            step.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textDim,
              fontSize: 14,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
