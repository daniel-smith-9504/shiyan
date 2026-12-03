import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/models.dart';

/// 题目标签（题型 / 知识点 / 难度）
class QuestionMeta extends StatelessWidget {
  const QuestionMeta({super.key, required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        MetaTag(text: question.type.label, color: AppColors.info),
        const SizedBox(width: 8),
        if (question.knowledgeTag.isNotEmpty)
          MetaTag(text: question.knowledgeTag, color: AppColors.chemistry),
        const Spacer(),
        for (var i = 1; i <= 3; i++)
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Icon(
              i <= question.difficulty
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              size: 15,
              color: i <= question.difficulty
                  ? AppColors.warning
                  : AppColors.textFaint,
            ),
          ),
      ],
    );
  }
}

/// 小标签
class MetaTag extends StatelessWidget {
  const MetaTag({
    super.key,
    required this.text,
    required this.color,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// 答题区：选择题用选项卡片，填空/计算题用输入框
class QuestionAnswerArea extends StatelessWidget {
  const QuestionAnswerArea({
    super.key,
    required this.question,
    required this.selected,
    required this.textAnswer,
    required this.enabled,
    required this.onToggleOption,
    required this.onTextChanged,
  });

  final Question question;
  final Set<int> selected;
  final String textAnswer;
  final bool enabled;
  final void Function(int index) onToggleOption;
  final void Function(String value) onTextChanged;

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
      case QuestionType.multipleChoice:
        return Column(
          children: [
            for (var i = 0; i < question.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OptionTile(
                  index: i,
                  text: question.options[i],
                  selected: selected.contains(i),
                  multiple: question.type == QuestionType.multipleChoice,
                  enabled: enabled,
                  onTap: () => onToggleOption(i),
                ),
              ),
          ],
        );
      case QuestionType.fillBlank:
      case QuestionType.numeric:
        return TextField(
          enabled: enabled,
          onChanged: onTextChanged,
          keyboardType: question.type == QuestionType.numeric
              ? const TextInputType.numberWithOptions(decimal: true, signed: true)
              : TextInputType.text,
          decoration: InputDecoration(
            hintText: question.type == QuestionType.numeric
                ? '输入数值'
                : '输入答案',
            suffixText:
                question.type == QuestionType.numeric ? '（可含单位）' : null,
          ),
        );
    }
  }
}

/// 选项卡片
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.selected,
    required this.multiple,
    required this.enabled,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool selected;
  final bool multiple;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: multiple ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: multiple ? BorderRadius.circular(6) : null,
                  color: selected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.chartAxis,
                    width: 1.4,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded,
                        size: 13, color: AppColors.onPrimary)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                      color: AppColors.text, fontSize: 13.5, height: 1.5),
                ),
              ),
              Text(
                String.fromCharCode(65 + index),
                style: const TextStyle(
                    color: AppColors.textFaint,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
