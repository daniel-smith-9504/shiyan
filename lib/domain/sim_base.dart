import 'package:material_ui/material_ui.dart';

import 'models.dart';

export 'models.dart';

/// 一个可交互动作（按钮）
class SimAction {
  const SimAction({
    required this.label,
    required this.run,
    this.icon,
    this.tip,
    this.primary = false,
  });

  /// 按钮文案
  final String label;

  /// 点击行为
  final VoidCallback run;

  final IconData? icon;

  /// 悬停 / 长按提示
  final String? tip;

  /// 是否为主操作（用实心按钮强调）
  final bool primary;
}

/// 一个参数控件
class SimControl {
  const SimControl({
    required this.key,
    required this.label,
    required this.min,
    required this.max,
    required this.value,
    this.unit = '',
    this.step = 0.1,
    this.divisions,
    this.optionLabels,
    this.hint,
  });

  final String key;
  final String label;
  final double min;
  final double max;
  final double value;
  final String unit;
  final double step;

  /// 分段档位数量（用于「档位选择」型控件，如量程、档位）
  final int? divisions;

  /// 分段档位对应的显示文本（如目镜 5×/10×/15×）
  final List<String>? optionLabels;
  final String? hint;

  /// 当前档位对应的显示文本
  String get displayValue {
    final labels = optionLabels;
    if (labels == null || labels.isEmpty) {
      return unit.isEmpty ? '$value' : '$value $unit';
    }
    final i = value.round().clamp(0, labels.length - 1);
    return labels[i];
  }
}

/// 仿真模型基类
abstract class SimModel {
  /// 可调参数
  List<SimControl> get controls => const [];

  /// 当前快照
  SimSnapshot get snapshot => const SimSnapshot();

  /// 推进仿真
  void step(double dt) {}

  /// 推进仿真时钟（用于计时类读数）
  void stepTime(double dt) {}

  /// 绘制装置
  void paint(Canvas canvas, Size size) {}

  /// 设置参数
  void setParam(String key, double value) {}

  /// 复位
  void reset() {}

  /// 可交互动作
  List<SimAction> get actions => const [];

  /// 用户点击装置
  void onTap(Offset point, Size size) {}

  /// 仿真是否在运行
  bool get running => true;

  /// 装置标题
  String get deviceLabel => '';

  /// 数据序列的最大点数：仿真长时间运行时丢弃最旧的点，避免无限增长
  static const int maxSeriesPoints = 400;

  /// 追加一个数据点并维持上限
  static void pushCapped(List<SeriesPoint> list, SeriesPoint point) {
    list.add(point);
    if (list.length > maxSeriesPoints) {
      list.removeRange(0, list.length - maxSeriesPoints);
    }
  }
}
