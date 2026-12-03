import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 化学方程式配平
class EquationBalanceModel extends SimModel {
  int _reaction = 0;

  static const _equations = [
    'H2 + O2 → H2O',
    'C + O2 → CO2',
    'Al + O2 → Al2O3',
    'Fe + O2 → Fe3O4',
    'CH4 + O2 → CO2 + H2O',
  ];
  static const _balanced = [
    '2H2 + O2 → 2H2O',
    'C + O2 → CO2',
    '4Al + 3O2 → 2Al2O3',
    '3Fe + 2O2 → Fe3O4',
    'CH4 + 2O2 → CO2 + 2H2O',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'reaction',
          label: '反应方程式',
          min: 0,
          max: 4,
          value: _reaction.toDouble(),
          divisions: 5,
          optionLabels: const ['氢气燃烧', '碳燃烧', '铝燃烧', '铁燃烧', '甲烷燃烧'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'reaction') _reaction = value.round().clamp(0, 4);
  }

  /// 配平后系数和
  int get _sum => _balanced[_reaction]
      .split(RegExp(r'[A-Za-z0-9]'))
      .where((s) => s.isNotEmpty)
      .fold<int>(0, (a, b) => a + (int.tryParse(b) ?? 1));

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'reaction': _reaction.toDouble(),
          'sum': _sum.toDouble(),
        },
        texts: {
          'equation': _balanced[_reaction],
          'conclusion': '配平后：${_balanced[_reaction]}',
          'law': '配平依据是质量守恒定律，即反应前后各种原子的数目相等',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.4;
    final cx = size.width * 0.5;
    // 方程式卡片
    LabPaint.rect(canvas,
        Rect.fromLTWH(size.width * 0.1, cy - 52, size.width * 0.8, 104),
        Paint()..color = AppColors.bgCard);
    LabPaint.rect(canvas,
        Rect.fromLTWH(size.width * 0.1, cy - 52, size.width * 0.8, 104),
        Paint()
          ..color = AppColors.chemistry
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    LabPaint.label(canvas, '未配平', Offset(size.width * 0.14, cy - 30),
        color: AppColors.textFaint, size: 11, left: true);
    LabPaint.label(canvas, _equations[_reaction], Offset(cx, cy - 12),
        color: AppColors.text, size: 19, center: true);
    LabPaint.label(canvas, '配平后', Offset(size.width * 0.14, cy + 14),
        color: AppColors.chemistry, size: 11, left: true);
    LabPaint.label(canvas, _balanced[_reaction], Offset(cx, cy + 34),
        color: AppColors.chemistry, size: 19, center: true, weight: FontWeight.w600);
    // 原子守恒示意
    final y = size.height * 0.68;
    LabPaint.label(canvas, '两边原子数目相等', Offset(cx, y - 16),
        color: AppColors.textDim, size: 12, center: true);
    for (var i = 0; i < 4; i++) {
      final x = cx - 150 + i * 100;
      LabPaint.circle(canvas, Offset(x, y + 14), 11,
          color: AppColors.chemistry.withValues(alpha: 0.75), fill: true);
    }
    LabPaint.label(canvas, '=', Offset(cx - 50, y + 14),
        color: AppColors.textDim, size: 16, center: true);
    for (var i = 0; i < 4; i++) {
      final x = cx + 50 + i * 30;
      LabPaint.circle(canvas, Offset(x, y + 14), 11,
          color: AppColors.chemistry.withValues(alpha: 0.75), fill: true);
    }
    LabPaint.readout(canvas, '系数之和', '$_sum',
        at: Offset(size.width * 0.06, size.height * 0.84), accent: AppColors.chemistry);
  }

  @override
  String get deviceLabel => '化学方程式配平';
}

/// 溶液配制：稀释与配制的区别
class SolutionPrepModel extends SimModel {
  int _mode = 0;
  double _volume = 100;
  double _concentration = 1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mode',
          label: '操作',
          min: 0,
          max: 1,
          value: _mode.toDouble(),
          divisions: 2,
          optionLabels: const ['稀释', '配制'],
          step: 1,
        ),
        SimControl(
          key: 'volume',
          label: '溶液体积',
          min: 50,
          max: 1000,
          value: _volume,
          unit: 'mL',
          step: 50,
        ),
        SimControl(
          key: 'concentration',
          label: '目标浓度',
          min: 0.1,
          max: 5,
          value: _concentration,
          unit: 'mol/L',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mode':
        _mode = value.round().clamp(0, 1);
      case 'volume':
        _volume = value;
      case 'concentration':
        _concentration = value;
    }
  }

  /// 稀释时溶质的量不变；配制时需要溶质的质量
  double get _soluteAmount => _volume / 1000 * _concentration;
  double get _neededMass => _soluteAmount * 40;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'mode': _mode.toDouble(),
          'volume': _volume,
          'concentration': _concentration,
          'soluteAmount': _soluteAmount,
          'neededMass': _neededMass,
        },
        texts: {
          'conclusion': _mode == 0
              ? '稀释后溶质的物质的量保持 ${Num.f(_soluteAmount, digits: 3)} mol 不变'
              : '配制需要溶质 ${Num.f(_neededMass, digits: 1)} g',
          'law': '稀释时加水，溶质的量不变；配制由溶质的量和溶剂的量共同决定',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.76;
    final x0 = size.width * 0.12;
    final x1 = size.width * 0.56;
    // 容量瓶
    LabPaint.beaker(canvas, Rect.fromLTWH(x0, size.height * 0.34, 90, baseY - size.height * 0.34),
        fillRatio: _mode == 0 ? 0.7 : 0.45, liquid: AppColors.chemistry);
    LabPaint.label(canvas, _mode == 0 ? '原溶液' : '定容',
        Offset(x0 + 45, baseY + 16), color: AppColors.textDim, size: 11, center: true);
    // 转移
    if (_mode == 0) {
      LabPaint.arrow(canvas, Offset(x0 + 100, size.height * 0.55),
          Offset(x1 - 100, size.height * 0.55), color: AppColors.info, width: 3);
      LabPaint.label(canvas, '加水稀释', Offset((x0 + x1) / 2, size.height * 0.5),
          color: AppColors.info, size: 12, center: true);
      LabPaint.beaker(canvas, Rect.fromLTWH(x1 - 90, size.height * 0.34, 90, baseY - size.height * 0.34),
          fillRatio: 0.3, liquid: AppColors.info);
    } else {
      LabPaint.arrow(canvas, Offset(x0 + 100, size.height * 0.5),
          Offset(x1 - 100, size.height * 0.5), color: AppColors.warning, width: 3);
      LabPaint.label(canvas, '加溶质', Offset((x0 + x1) / 2, size.height * 0.45),
          color: AppColors.warning, size: 12, center: true);
      // 药匙里的固体
      LabPaint.rect(canvas, Rect.fromLTWH(x0 + 104, size.height * 0.42, 18, 12),
          Paint()..color = AppColors.warning);
    }
    LabPaint.readout(canvas, '目标浓度', '${Num.f(_concentration, digits: 1)} mol/L',
        at: Offset(size.width * 0.66, size.height * 0.16), accent: AppColors.chemistry);
    LabPaint.readout(canvas,
        _mode == 0 ? '溶质的量' : '需加溶质',
        _mode == 0
            ? '${Num.f(_soluteAmount, digits: 3)} mol'
            : '${Num.f(_neededMass, digits: 1)} g',
        at: Offset(size.width * 0.66, size.height * 0.32), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '溶液的稀释与配制';
}

/// 空气中各成分的体积分数
class AirComponentModel extends SimModel {
  int _focus = 0;

  static const _names = ['氮气', '氧气', '稀有气体', '二氧化碳'];
  static const _percents = [78, 21, 0.94, 0.03];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'focus',
          label: '成分',
          min: 0,
          max: 3,
          value: _focus.toDouble(),
          divisions: 4,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'focus') _focus = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'focus': _focus.toDouble(),
          'percent': _percents[_focus].toDouble(),
        },
        texts: {
          'conclusion': '${_names[_focus]}占空气体积的 ${_percents[_focus]}%',
          'law': '空气的成分按体积计算，氮气约占四分之三，氧气约占五分之一',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.46;
    // 分层展示：用一个方块按比例切成若干条
    final total = 100.0;
    var y = cy - 120;
    for (var i = 0; i < 4; i++) {
      final h = 240 * _percents[i] / total;
      final selected = i == _focus;
      canvas.drawRect(
        Rect.fromLTWH(cx - 110, y, 220, h),
        Paint()
          ..color = AppColors.chemistry
              .withValues(alpha: selected ? 0.85 : 0.28),
      );
      if (h > 10) {
        LabPaint.label(canvas, '${_names[i]} ${_percents[i]}%',
            Offset(cx, y + h / 2),
            color: selected ? AppColors.bg : AppColors.textDim,
            size: 11, center: true);
      }
      y += h;
    }
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 110, cy - 120, 220, 240),
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6);
    LabPaint.readout(canvas, '成分', _names[_focus],
        at: Offset(size.width * 0.68, size.height * 0.2), accent: AppColors.chemistry);
    LabPaint.readout(canvas, '体积分数', '${_percents[_focus]}%',
        at: Offset(size.width * 0.68, size.height * 0.36), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '空气的成分';
}

/// 金属与酸的反应速率
class MetalAcidModel extends SimModel {
  int _metal = 0;
  double _acid = 2;
  double _temp = 20;

  static const _names = ['镁', '锌', '铁'];
  static const _rates = [1.0, 0.6, 0.2];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'metal',
          label: '金属',
          min: 0,
          max: 2,
          value: _metal.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'acid',
          label: '盐酸浓度',
          min: 0.5,
          max: 6,
          value: _acid,
          unit: 'mol/L',
          step: 0.5,
        ),
        SimControl(
          key: 'temp',
          label: '温度',
          min: 10,
          max: 60,
          value: _temp,
          unit: '°C',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'metal':
        _metal = value.round().clamp(0, 2);
      case 'acid':
        _acid = value;
      case 'temp':
        _temp = value;
    }
  }

  /// 速率随浓度与温度升高而加快
  double get _rate =>
      _rates[_metal] * _acid * math.pow((_temp + 273) / 293, 2).toDouble();

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'metal': _metal.toDouble(),
          'acid': _acid,
          'temp': _temp,
          'rate': _rate,
        },
        texts: {
          'formula': 'v ∝ 浓度 × 温度系数',
          'conclusion': '${_names[_metal]}与盐酸的反应速率为 ${Num.f(_rate, digits: 2)}',
          'law': '金属越活泼反应越快，浓度越大、温度越高反应速率越快',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.4;
    final cy = size.height * 0.46;
    // 试管
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 34, cy - 50, 68, 150),
        fillRatio: 0.55, liquid: AppColors.info);
    // 金属片
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 8, cy + 16, 16, 44),
        Paint()..color = AppColors.warning);
    // 气泡
    final n = (_rate * 4).round().clamp(0, 18);
    for (var i = 0; i < n; i++) {
      final x = cx - 14 + (i * 13 % 28);
      final y = cy + 12 - (i * 17 % 56);
      LabPaint.circle(canvas, Offset(x, y), 3.4,
          color: AppColors.text.withValues(alpha: 0.85), fill: true);
    }
    LabPaint.label(canvas, _names[_metal], Offset(cx, cy + 62),
        color: AppColors.bg, size: 11, center: true);
    LabPaint.readout(canvas, '反应速率', Num.f(_rate, digits: 2),
        at: Offset(size.width * 0.66, size.height * 0.2), accent: AppColors.primary);
    LabPaint.readout(canvas, '盐酸浓度', '${Num.f(_acid, digits: 1)} mol/L',
        at: Offset(size.width * 0.66, size.height * 0.36), accent: AppColors.info);
    LabPaint.readout(canvas, '温度', '${Num.f(_temp, digits: 0)} °C',
        at: Offset(size.width * 0.66, size.height * 0.52), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '金属与酸反应';
}

/// 晶体的溶解度随温度变化
class SolubilityModel extends SimModel {
  int _substance = 0;
  double _temp = 40;

  static const _names = ['硝酸钾', '氯化钠', '氢氧化钙'];
  /// 20 °C 时的溶解度（g/100 g 水）
  static const _base = [31.6, 36.0, 0.17];
  /// 溶解度对温度的敏感度
  static const _slope = [1.9, 0.036, -0.008];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'substance',
          label: '溶质',
          min: 0,
          max: 2,
          value: _substance.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'temp',
          label: '温度',
          min: 0,
          max: 100,
          value: _temp,
          unit: '°C',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'substance':
        _substance = value.round().clamp(0, 2);
      case 'temp':
        _temp = value;
    }
  }

  double get _solubility =>
      math.max(0, _base[_substance] + _slope[_substance] * (_temp - 20));

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'substance': _substance.toDouble(),
          'temp': _temp,
          'solubility': _solubility,
        },
        texts: {
          'conclusion': '${_temp.toInt()} °C 时 ${_names[_substance]}的溶解度为 '
              '${Num.f(_solubility, digits: 2)} g',
          'law': '大多数固体物质的溶解度随温度升高而增大，氢氧化钙则随温度升高而减小',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(size.width * 0.12, size.height * 0.16,
        size.width * 0.5, size.height * 0.6);
    LabPaint.axes(canvas, area, xLabel: '温度 / °C', yLabel: '溶解度 / g');
    // 曲线
    final pts = <Offset>[];
    for (var t = 0; t <= 100; t += 5) {
      final s = math.max(0, _base[_substance] + _slope[_substance] * (t - 20));
      pts.add(Offset(area.left + area.width * t / 100,
          area.bottom - area.height * (s / 80).clamp(0.0, 1.0)));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.chemistry, width: 2.4);
    // 标记当前点
    final s = _solubility;
    final cur = Offset(area.left + area.width * _temp / 100,
        area.bottom - area.height * (s / 80).clamp(0.0, 1.0));
    LabPaint.dots(canvas, [cur], color: AppColors.danger, r: 5);
    LabPaint.readout(canvas, '溶质', _names[_substance],
        at: Offset(size.width * 0.68, size.height * 0.18), accent: AppColors.chemistry);
    LabPaint.readout(canvas, '溶解度', '${Num.f(s, digits: 2)} g',
        at: Offset(size.width * 0.68, size.height * 0.34), accent: AppColors.danger);
    LabPaint.readout(canvas, '温度', '${Num.f(_temp, digits: 0)} °C',
        at: Offset(size.width * 0.68, size.height * 0.5), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '溶解度曲线';
}

/// 质量守恒定律的微观解释
class MassConservationDetailModel extends SimModel {
  int _view = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'view',
          label: '观察角度',
          min: 0,
          max: 1,
          value: _view.toDouble(),
          divisions: 2,
          optionLabels: const ['宏观', '微观'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'view') _view = value.round().clamp(0, 1);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {'view': _view.toDouble()},
        texts: {
          'conclusion': _view == 0
              ? '反应前后物质的总质量保持 52 g 不变'
              : '反应前后分子的种类和数目都没有改变',
          'law': '化学反应前后原子的种类、数目和质量都没有改变',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.46;
    if (_view == 0) {
      // 天平
      final cx = size.width * 0.44;
      LabPaint.rect(canvas, Rect.fromLTWH(cx - 10, cy - 40, 20, 110),
          Paint()..color = AppColors.chartAxis);
      LabPaint.rect(canvas, Rect.fromLTWH(cx - 110, cy + 70, 220, 12),
          Paint()..color = AppColors.chartAxis);
      // 两边托盘
      for (final side in [-1.0, 1.0]) {
        final px = cx + side * 90;
        LabPaint.rect(canvas, Rect.fromLTWH(px - 52, cy - 44, 104, 14),
            Paint()..color = AppColors.bgCard);
        final n = side < 0 ? 4 : 3;
        for (var i = 0; i < n; i++) {
          final x = px - 34 + i * 22;
          LabPaint.circle(canvas, Offset(x, cy - 54), 8,
              color: side < 0 ? AppColors.info : AppColors.chemistry, fill: true);
        }
        LabPaint.label(canvas, side < 0 ? '26 g' : '26 g',
            Offset(px, cy - 78), color: AppColors.textDim, size: 12, center: true);
      }
      LabPaint.label(canvas, '反应前', Offset(cx, cy - 104),
          color: AppColors.textDim, size: 12, center: true);
      LabPaint.readout(canvas, '总质量', '52 g',
          at: Offset(size.width * 0.72, size.height * 0.24), accent: AppColors.success);
    } else {
      // 微观粒子
      final cx = size.width * 0.44;
      final y = cy - 40;
      for (var i = 0; i < 3; i++) {
        final x = cx - 90 + i * 55;
        // 分子：一个红原子两个蓝原子
        LabPaint.circle(canvas, Offset(x - 8, y), 8,
            color: AppColors.chemistry, fill: true);
        LabPaint.circle(canvas, Offset(x + 8, y), 8,
            color: AppColors.info, fill: true);
        LabPaint.circle(canvas, Offset(x, y - 10), 8,
            color: AppColors.info, fill: true);
      }
      LabPaint.label(canvas, '反应前', Offset(cx, y - 34),
          color: AppColors.textDim, size: 12, center: true);
      LabPaint.arrow(canvas, Offset(cx, y + 30), Offset(cx, y + 66),
          color: AppColors.warning, width: 2.4);
      LabPaint.label(canvas, '反应', Offset(cx + 12, y + 48),
          color: AppColors.warning, size: 11, left: true);
      for (var i = 0; i < 3; i++) {
        final x = cx - 90 + i * 55;
        LabPaint.circle(canvas, Offset(x - 8, y + 96), 8,
            color: AppColors.chemistry, fill: true);
        LabPaint.circle(canvas, Offset(x + 8, y + 96), 8,
            color: AppColors.info, fill: true);
        LabPaint.circle(canvas, Offset(x, y + 86), 8,
            color: AppColors.info, fill: true);
      }
      LabPaint.label(canvas, '反应后', Offset(cx, y + 126),
          color: AppColors.textDim, size: 12, center: true);
      LabPaint.readout(canvas, '原子总数', '9 个',
          at: Offset(size.width * 0.72, size.height * 0.3), accent: AppColors.success);
    }
  }

  @override
  String get deviceLabel => '质量守恒';
}

/// 细胞呼吸：葡萄糖在酶的作用下分解
class CellRespirationDetailModel extends SimModel {
  int _stage = 0;
  double _oxygen = 100;

  static const _stages = ['糖酵解', '柠檬酸循环', '电子传递链'];
  static const _atpPerGlucose = [2, 2, 26];
  static const _desc = [
    '细胞质中，把葡萄糖分解成丙酮酸',
    '线粒体基质中，把丙酮酸彻底分解成二氧化碳',
    '线粒体内膜上，氧与还原氢结合生成水并合成大量 ATP',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'stage',
          label: '阶段',
          min: 0,
          max: 2,
          value: _stage.toDouble(),
          divisions: 3,
          optionLabels: _stages,
          step: 1,
        ),
        SimControl(
          key: 'oxygen',
          label: '氧气供应',
          min: 0,
          max: 100,
          value: _oxygen,
          unit: '%',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'stage':
        _stage = value.round().clamp(0, 2);
      case 'oxygen':
        _oxygen = value;
    }
  }

  /// 无氧时只有糖酵解能进行
  double get _atp =>
      _stage == 2 && _oxygen < 20 ? 0 : _atpPerGlucose[_stage].toDouble();

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'stage': _stage.toDouble(),
          'oxygen': _oxygen,
          'atp': _atp,
        },
        texts: {
          'conclusion':
              '${_stages[_stage]}阶段每分子葡萄糖产生 ${Num.f(_atp, digits: 0)} 个 ATP',
          'detail': _desc[_stage],
          'law': '有氧呼吸在线粒体中释放的能量远多于无氧呼吸',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.36;
    final cy = size.height * 0.48;
    // 细胞
    canvas.drawCircle(Offset(cx, cy), 74,
        Paint()..color = AppColors.biology.withValues(alpha: 0.12));
    LabPaint.circle(canvas, Offset(cx, cy), 74, color: AppColors.chartAxis, width: 2);
    // 线粒体
    for (var i = 0; i < 2; i++) {
      final p = Offset(cx - 26 + i * 52, cy - 18);
      LabPaint.ellipse(canvas, p, 20, 11, AppColors.danger, fill: false, width: 1.8);
      LabPaint.label(canvas, '线粒体', Offset(p.dx, p.dy + 24),
          color: AppColors.danger, size: 9, center: true);
    }
    // 葡萄糖与 ATP
    LabPaint.circle(canvas, Offset(cx, cy + 46), 9,
        color: AppColors.warning, fill: true);
    LabPaint.label(canvas, '葡萄糖', Offset(cx, cy + 66),
        color: AppColors.textDim, size: 10, center: true);
    // 氧分子
    final ox = cx + 66;
    if (_oxygen > 0) {
      for (var i = 0; i < (_oxygen / 25).round(); i++) {
        LabPaint.circle(canvas, Offset(ox + i * 12, cy + 30), 5,
            color: AppColors.info, fill: true);
      }
      LabPaint.label(canvas, 'O₂', Offset(ox + 14, cy + 46),
          color: AppColors.info, size: 10, center: true);
    }
    LabPaint.readout(canvas, '阶段', _stages[_stage],
        at: Offset(size.width * 0.64, size.height * 0.16), accent: AppColors.biology);
    LabPaint.readout(canvas, '产生 ATP', '${Num.f(_atp, digits: 0)} 个',
        at: Offset(size.width * 0.64, size.height * 0.32), accent: AppColors.warning);
    LabPaint.readout(canvas, '场所', _stage == 0 ? '细胞质基质' : '线粒体',
        at: Offset(size.width * 0.64, size.height * 0.48), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '细胞呼吸过程';
}

/// 遗传病的概率计算
class InheritanceProbabilityModel extends SimModel {
  int _mode = 0;
  double _p = 0.25;

  static const _modes = ['常染色体显性', '常染色体隐性', '伴 X 显性', '伴 X 隐性'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mode',
          label: '遗传方式',
          min: 0,
          max: 3,
          value: _mode.toDouble(),
          divisions: 4,
          optionLabels: _modes,
          step: 1,
        ),
        SimControl(
          key: 'p',
          label: '相关基因频率',
          min: 0.01,
          max: 0.99,
          value: _p,
          step: 0.01,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mode':
        _mode = value.round().clamp(0, 3);
      case 'p':
        _p = value;
    }
  }

  /// 患病概率
  double get _risk {
    switch (_mode) {
      case 0:
        return _p;
      case 1:
        return _p * _p;
      case 2:
        return _p;
      default:
        return _p * _p;
    }
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'mode': _mode.toDouble(),
          'p': _p,
          'risk': _risk,
        },
        texts: {
          'conclusion': '${_modes[_mode]}遗传的患病概率为 '
              '${Num.f(_risk * 100, digits: 1)}%',
          'law': '伴 X 隐性遗传中男性患者多于女性，常染色体隐性遗传需两个隐性基因同时出现',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.46;
    // 父母与子女
    final parents = [_mode == 2 || _mode == 3 ? 'Aa' : 'Aa', 'aa'];
    for (var i = 0; i < 2; i++) {
      final x = cx - 70 + i * 140;
      LabPaint.circle(canvas, Offset(x, cy - 70), 20,
          color: AppColors.biology.withValues(alpha: 0.25), fill: true);
      LabPaint.label(canvas, parents[i], Offset(x, cy - 70),
          color: AppColors.text, size: 13, center: true);
      LabPaint.label(canvas, i == 0 ? '父' : '母', Offset(x, cy - 100),
          color: AppColors.textDim, size: 11, center: true);
    }
    // 子女
    final risk = _risk;
    final sick = risk > 0.5 ? 1 : 0;
    for (var i = 0; i < 4; i++) {
      final x = cx - 90 + i * 60;
      final isSick = sick == 1 && i == 0;
      LabPaint.circle(canvas, Offset(x, cy + 50), 16,
          color: isSick ? AppColors.danger : AppColors.biology.withValues(alpha: 0.25),
          fill: true);
      LabPaint.label(canvas, isSick ? '患' : '正',
          Offset(x, cy + 50), color: AppColors.bg, size: 11, center: true);
    }
    LabPaint.label(canvas, '子代', Offset(cx, cy + 88),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '遗传方式', _modes[_mode],
        at: Offset(size.width * 0.66, size.height * 0.16), accent: AppColors.biology);
    LabPaint.readout(canvas, '患病概率', '${Num.f(_risk * 100, digits: 1)}%',
        at: Offset(size.width * 0.66, size.height * 0.32), accent: AppColors.danger);
    LabPaint.readout(canvas, '相关基因频率', Num.f(_p, digits: 2),
        at: Offset(size.width * 0.66, size.height * 0.48), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '遗传概率';
}

/// 生态系统的能量流动
class EnergyFlowDetailModel extends SimModel {
  int _level = 0;

  static const _levels = ['生产者', '初级消费者', '次级消费者'];
  static const _energy = [10000.0, 1000.0, 100.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'level',
          label: '营养级',
          min: 0,
          max: 2,
          value: _level.toDouble(),
          divisions: 3,
          optionLabels: _levels,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'level') _level = value.round().clamp(0, 2);
  }

  /// 相邻营养级传递效率约 10%~20%
  double get _efficiency => _level == 0 ? 100 : _energy[_level] / _energy[_level - 1] * 100;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'level': _level.toDouble(),
          'energy': _energy[_level],
          'efficiency': _efficiency,
        },
        texts: {
          'conclusion': '${_levels[_level]}获得的能量为 ${Num.f(_energy[_level], digits: 0)}，'
              '传递效率 ${Num.f(_efficiency, digits: 1)}%',
          'law': '能量沿食物链逐级递减，传递效率一般为 10%~20%',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.34;
    // 三级金字塔
    final widths = [size.width * 0.46, size.width * 0.3, size.width * 0.15];
    for (var i = 0; i < 3; i++) {
      final y = cy + i * 78;
      final w = widths[i];
      final selected = i == _level;
      LabPaint.rect(canvas, Rect.fromLTWH(cx - w / 2, y, w, 56),
          Paint()
            ..color = AppColors.biology
                .withValues(alpha: selected ? 0.75 : 0.25));
      LabPaint.label(canvas,
          '${_levels[i]}  ${Num.f(_energy[i], digits: 0)}',
          Offset(cx, y + 28),
          color: selected ? AppColors.bg : AppColors.textDim,
          size: 12,
          center: true);
    }
    // 箭头
    for (var i = 0; i < 2; i++) {
      LabPaint.arrow(canvas, Offset(cx + widths[i] / 2 + 10, cy + i * 78 + 28),
          Offset(cx + widths[i + 1] / 2 + 10, cy + (i + 1) * 78 + 28),
          color: AppColors.warning, width: 2);
    }
    LabPaint.readout(canvas, '营养级', _levels[_level],
        at: Offset(size.width * 0.72, size.height * 0.2), accent: AppColors.biology);
    LabPaint.readout(canvas, '获得能量', Num.f(_energy[_level], digits: 0),
        at: Offset(size.width * 0.72, size.height * 0.36), accent: AppColors.warning);
    LabPaint.readout(canvas, '传递效率', '${Num.f(_efficiency, digits: 1)} %',
        at: Offset(size.width * 0.72, size.height * 0.52), accent: AppColors.success);
  }

  @override
  String get deviceLabel => '生态系统的能量流动';
}

/// 生态系统中的物质循环（碳循环）
class CarbonCycleDetailModel extends SimModel {
  int _focus = 0;

  static const _nodes = ['大气 CO₂', '绿色植物', '动物', '微生物'];
  static const _paths = [
    '光合作用',
    '呼吸作用',
    '分解作用',
    '燃烧',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'focus',
          label: '环节',
          min: 0,
          max: 3,
          value: _focus.toDouble(),
          divisions: 4,
          optionLabels: _paths,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'focus') _focus = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {'focus': _focus.toDouble()},
        texts: {
          'conclusion': '碳在生物群落与无机环境之间通过${_paths[_focus]}不断循环',
          'law': '碳循环在生物群落与无机环境之间进行，是全球性的循环',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.44;
    final pos = [
      Offset(cx, cy - 96),
      Offset(cx - 110, cy + 10),
      Offset(cx + 110, cy + 10),
      Offset(cx, cy + 106),
    ];
    final colors = [
      AppColors.info,
      AppColors.success,
      AppColors.warning,
      AppColors.chemistry,
    ];
    for (var i = 0; i < pos.length; i++) {
      final selected = i == _focus;
      LabPaint.circle(canvas, pos[i], 30,
          color: colors[i].withValues(alpha: selected ? 0.85 : 0.28), fill: true);
      LabPaint.label(canvas, _nodes[i], pos[i],
          color: selected ? AppColors.bg : AppColors.textDim,
          size: 11,
          center: true);
    }
    // 循环箭头
    for (var i = 0; i < pos.length; i++) {
      final a = pos[i];
      final b = pos[(i + 1) % pos.length];
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
      LabPaint.arrow(canvas, a + (mid - a) * 0.75, b + (mid - b) * 0.75,
          color: AppColors.textFaint, width: 1.8);
    }
    LabPaint.readout(canvas, '当前环节', _paths[_focus],
        at: Offset(size.width * 0.72, size.height * 0.2), accent: AppColors.success);
    LabPaint.readout(canvas, '循环类型', '全球性循环',
        at: Offset(size.width * 0.72, size.height * 0.36), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '碳循环';
}

/// 动脉血与静脉血的成分差异
class BloodGasModel extends SimModel {
  int _site = 0;

  static const _sites = ['肺泡处', '组织处'];
  static const _oxy = [98, 20];
  static const _carb = [5, 44];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'site',
          label: '气体交换部位',
          min: 0,
          max: 1,
          value: _site.toDouble(),
          divisions: 2,
          optionLabels: _sites,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'site') _site = value.round().clamp(0, 1);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'site': _site.toDouble(),
          'oxygen': _oxy[_site].toDouble(),
          'co2': _carb[_site].toDouble(),
        },
        texts: {
          'conclusion': '${_sites[_site]}血液中氧气体积分数约 ${_oxy[_site]}%，'
              '二氧化碳约 ${_carb[_site]}%',
          'law': '氧气由肺泡进入血液，二氧化碳由血液进入组织细胞',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.46;
    final cx = size.width * 0.5;
    // 肺泡或组织细胞
    final isLung = _site == 0;
    for (var i = 0; i < 4; i++) {
      final x = cx - 130 + i * 40;
      LabPaint.circle(canvas, Offset(x, cy - 90), 20,
          color: (isLung ? AppColors.info : AppColors.warning)
              .withValues(alpha: 0.35),
          fill: true);
    }
    LabPaint.label(canvas, isLung ? '肺泡' : '组织细胞',
        Offset(cx - 70, cy - 90), color: AppColors.textDim, size: 11, center: true);
    // 毛细血管
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 60, cy, 200, 40),
        Paint()..color = AppColors.danger.withValues(alpha: 0.2));
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 60, cy, 200, 40),
        Paint()
          ..color = AppColors.danger
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6);
    // 红细胞
    for (var i = 0; i < 6; i++) {
      LabPaint.circle(canvas, Offset(cx - 40 + i * 30, cy + 20), 9,
          color: AppColors.danger, fill: true);
    }
    // 气体交换箭头
    if (isLung) {
      LabPaint.arrow(canvas, Offset(cx - 110, cy - 60), Offset(cx - 40, cy + 8),
          color: AppColors.info, width: 2.4);
      LabPaint.label(canvas, 'O₂ 进入血液', Offset(cx - 118, cy - 34),
          color: AppColors.info, size: 11, right: true);
    } else {
      LabPaint.arrow(canvas, Offset(cx - 40, cy + 8), Offset(cx - 110, cy - 60),
          color: AppColors.warning, width: 2.4);
      LabPaint.label(canvas, 'O₂ 扩散进组织', Offset(cx - 40, cy - 34),
          color: AppColors.warning, size: 11, left: true);
    }
    LabPaint.readout(canvas, '氧气', '${_oxy[_site]} %',
        at: Offset(size.width * 0.06, size.height * 0.76), accent: AppColors.info);
    LabPaint.readout(canvas, '二氧化碳', '${_carb[_site]} %',
        at: Offset(size.width * 0.36, size.height * 0.76), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '血液的气体运输';
}

/// 神经冲动沿神经元传导
class NerveImpulseModel extends SimModel {
  double _time = 0;
  int _direction = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'time',
          label: '刺激后时间',
          min: 0,
          max: 100,
          value: _time,
          unit: 'ms',
          step: 1,
        ),
        SimControl(
          key: 'direction',
          label: '传导方向',
          min: 0,
          max: 1,
          value: _direction.toDouble(),
          divisions: 2,
          optionLabels: const ['正向', '反向'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'time':
        _time = value;
      case 'direction':
        _direction = value.round().clamp(0, 1);
    }
  }

  /// 神经冲动位置（0~1 表示轴突上的相对位置）
  double get _position {
    final p = _time / 100;
    return _direction == 0 ? p : 1 - p;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'time': _time,
          'position': _position,
        },
        texts: {
          'conclusion': _direction == 0
              ? '兴奋沿神经纤维正向传导'
              : '人工刺激时兴奋可双向传导',
          'law': '兴奋在神经纤维上以电信号形式双向传导，在突触处单向传递',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.46;
    final x0 = size.width * 0.14;
    final x1 = size.width * 0.86;
    // 轴突
    LabPaint.rect(canvas, Rect.fromLTWH(x0, cy - 12, x1 - x0, 24),
        Paint()..color = AppColors.biology.withValues(alpha: 0.2));
    LabPaint.rect(canvas, Rect.fromLTWH(x0, cy - 12, x1 - x0, 24),
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    // 髓鞘
    for (var i = 0; i < 10; i++) {
      final x = x0 + 20 + i * (x1 - x0 - 40) / 10;
      LabPaint.rect(canvas, Rect.fromLTWH(x, cy - 18, 18, 36),
          Paint()..color = AppColors.biology.withValues(alpha: 0.35));
    }
    // 兴奋点
    final ex = x0 + (x1 - x0) * _position;
    canvas.drawCircle(Offset(ex, cy), 12,
        Paint()..color = AppColors.warning.withValues(alpha: 0.9));
    LabPaint.label(canvas, '兴奋', Offset(ex, cy - 26),
        color: AppColors.warning, size: 11, center: true);
    // 刺激点
    LabPaint.arrow(canvas, Offset(x0 - 40, cy - 60), Offset(x0 - 8, cy - 20),
        color: AppColors.danger, width: 2.2);
    LabPaint.label(canvas, '刺激', Offset(x0 - 42, cy - 66),
        color: AppColors.danger, size: 11, center: true);
    LabPaint.label(canvas, '轴突末梢', Offset(x1 + 6, cy),
        color: AppColors.textDim, size: 11, left: true);
    LabPaint.readout(canvas, '传导时间', '${Num.f(_time, digits: 0)} ms',
        at: Offset(size.width * 0.06, size.height * 0.76), accent: AppColors.primary);
    LabPaint.readout(canvas, '传导方向', _direction == 0 ? '正向' : '反向',
        at: Offset(size.width * 0.36, size.height * 0.76), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '神经冲动的传导';
}

/// 桥梁结构的受力分析
class BridgeStructureModel extends SimModel {
  int _type = 0;
  double _span = 20;
  double _load = 10;

  static const _names = ['平桥', '拱桥', '悬索桥'];
  static const _capacity = [1.0, 2.4, 4.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '桥型',
          min: 0,
          max: 2,
          value: _type.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'span',
          label: '跨度',
          min: 10,
          max: 60,
          value: _span,
          unit: 'm',
          step: 5,
        ),
        SimControl(
          key: 'load',
          label: '桥上载重',
          min: 0,
          max: 40,
          value: _load,
          unit: 't',
          step: 2,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'type':
        _type = value.round().clamp(0, 2);
      case 'span':
        _span = value;
      case 'load':
        _load = value;
    }
  }

  /// 承载能力随跨度增大而下降
  double get _capacityLoad => _capacity[_type] * (30 / _span) * 20;

  bool get _safe => _load <= _capacityLoad;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'type': _type.toDouble(),
          'span': _span,
          'load': _load,
          'capacity': _capacityLoad,
        },
        texts: {
          'conclusion': '${_names[_type]}的承载能力约 ${Num.f(_capacityLoad, digits: 1)} t，'
              '当前${_safe ? '安全' : '超出承载能力'}',
          'law': '跨度越大，桥梁的承载能力越弱，拱形与悬索结构能有效减小弯矩',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    final half = size.width * 0.32;
    final path = Path();
    if (_type == 0) {
      path
        ..moveTo(cx - half, cy)
        ..lineTo(cx + half, cy);
    } else if (_type == 1) {
      path
        ..moveTo(cx - half, cy)
        ..quadraticBezierTo(cx, cy - 90, cx + half, cy);
    } else {
      path
        ..moveTo(cx - half, cy + 40)
        ..quadraticBezierTo(cx, cy - 110, cx + half, cy + 40);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    // 桥墩
    for (final x in [cx - half, cx + half]) {
      LabPaint.rect(canvas, Rect.fromLTWH(x - 12, cy, 24, 50),
          Paint()..color = AppColors.chartAxis);
    }
    // 载重
    if (_load > 0) {
      final truckX = cx + half * 0.3;
      LabPaint.rect(canvas, Rect.fromLTWH(truckX - 20, cy - 24, 40, 24),
          Paint()..color = _safe ? AppColors.success : AppColors.danger);
      LabPaint.label(canvas, '${Num.f(_load, digits: 0)} t',
          Offset(truckX, cy - 36), color: AppColors.textDim, size: 10, center: true);
    }
    LabPaint.readout(canvas, '桥型', _names[_type],
        at: Offset(size.width * 0.7, size.height * 0.16), accent: AppColors.primary);
    LabPaint.readout(canvas, '承载能力', '${Num.f(_capacityLoad, digits: 1)} t',
        at: Offset(size.width * 0.7, size.height * 0.32), accent: AppColors.info);
    LabPaint.readout(canvas, '状态', _safe ? '安全' : '结构受损',
        at: Offset(size.width * 0.7, size.height * 0.48),
        accent: _safe ? AppColors.success : AppColors.danger);
  }

  @override
  String get deviceLabel => '桥梁结构';
}

/// 结构稳定性：重心与支撑面
class StabilityModel extends SimModel {
  double _lean = 0;
  double _width = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'lean',
          label: '倾斜角度',
          min: 0,
          max: 50,
          value: _lean,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'width',
          label: '底面宽度',
          min: 5,
          max: 60,
          value: _width,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'lean':
        _lean = value;
      case 'width':
        _width = value;
    }
  }

  /// 临界倾角随底面宽度增大而增大
  double get _criticalAngle => math.atan(_width / 60) * 180 / math.pi;

  bool get _stable => _lean <= _criticalAngle;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'lean': _lean,
          'width': _width,
          'critical': _criticalAngle,
        },
        texts: {
          'conclusion': '底面宽 ${Num.f(_width, digits: 0)} cm 时临界倾角为 '
              '${Num.f(_criticalAngle, digits: 1)}°，当前${_stable ? '稳定' : '倾倒'}',
          'law': '物体的重心越低、支撑面越大，稳定性越好',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final baseY = size.height * 0.68;
    // 底面
    final halfW = _width * 2.2;
    LabPaint.rect(canvas, Rect.fromLTWH(cx - halfW, baseY, halfW * 2, 16),
        Paint()..color = AppColors.chartAxis);
    // 物体
    final a = _lean * math.pi / 180;
    canvas.save();
    canvas.translate(cx, baseY);
    canvas.rotate(-a);
    final bodyH = size.height * 0.3;
    LabPaint.rect(canvas, Rect.fromLTWH(-32, -bodyH, 64, bodyH),
        Paint()..color = AppColors.warning);
    // 重心
    LabPaint.circle(canvas, Offset(0, -bodyH * 0.45), 6,
        color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '重心', Offset(0, -bodyH * 0.45 - 14),
        color: AppColors.danger, size: 10, center: true);
    canvas.restore();
    // 重力作用线
    final gx = cx + math.sin(a) * bodyH * 0.45;
    LabPaint.dashed(canvas, Offset(gx, baseY - bodyH * 0.45), Offset(gx, baseY + 40),
        color: AppColors.danger, width: 1.4);
    // 临界角标注
    LabPaint.readout(canvas, '临界倾角', '${Num.f(_criticalAngle, digits: 1)}°',
        at: Offset(size.width * 0.7, size.height * 0.18), accent: AppColors.info);
    LabPaint.readout(canvas, '状态', _stable ? '稳定' : '倾倒',
        at: Offset(size.width * 0.7, size.height * 0.34),
        accent: _stable ? AppColors.success : AppColors.danger);
  }

  @override
  String get deviceLabel => '结构的稳定性';
}

/// 太阳能电池的光电转换
class SolarCellModel extends SimModel {
  double _light = 800;
  double _angle = 90;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'light',
          label: '光照强度',
          min: 100,
          max: 1000,
          value: _light,
          unit: 'W/m²',
          step: 50,
        ),
        SimControl(
          key: 'angle',
          label: '入射角',
          min: 0,
          max: 90,
          value: _angle,
          unit: '°',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'light':
        _light = value;
      case 'angle':
        _angle = value;
    }
  }

  /// 输出功率随入射角余弦下降
  double get _power => _light * 0.2 * math.cos(_angle * math.pi / 180);

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'light': _light,
          'angle': _angle,
          'power': _power,
        },
        texts: {
          'conclusion': '太阳能电池的输出功率为 ${Num.f(_power, digits: 1)} W',
          'law': '光电流的大小与光照强度和入射角的余弦成正比',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.44;
    final cy = size.height * 0.58;
    // 电池板
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 130, cy, 260, 20),
        Paint()..color = AppColors.technology);
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 130, cy, 260, 20),
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    // 电池片
    for (var i = 0; i < 6; i++) {
      LabPaint.line(canvas, Offset(cx - 120 + i * 40, cy),
          Offset(cx - 120 + i * 40, cy + 20), color: AppColors.bg, width: 1);
    }
    // 太阳光
    final a = _angle * math.pi / 180;
    final sunX = cx - 130 * math.cos(a);
    final sunY = cy - 130 * math.sin(a);
    for (var i = 0; i < 4; i++) {
      final sx = sunX - 20 + i * 26;
      final sy = sunY + i * 10;
      LabPaint.arrow(canvas, Offset(sx, sy), Offset(cx - 110 + i * 44, cy - 4),
          color: AppColors.warning.withValues(alpha: 0.8), width: 1.8, head: 7);
    }
    LabPaint.label(canvas, '太阳光', Offset(sunX - 20, sunY - 14),
        color: AppColors.warning, size: 11, center: true);
    // 电表
    final meter = Offset(size.width * 0.76, size.height * 0.34);
    LabPaint.circle(canvas, meter, 34, color: AppColors.chartAxis, width: 2);
    LabPaint.circle(canvas, meter, 29, color: AppColors.bgElevated, fill: true);
    LabPaint.label(canvas, '${Num.f(_power, digits: 1)} W', meter,
        color: AppColors.technology, size: 12, center: true);
    LabPaint.readout(canvas, '光照强度', '${Num.f(_light, digits: 0)} W/m²',
        at: Offset(size.width * 0.06, size.height * 0.78), accent: AppColors.warning);
    LabPaint.readout(canvas, '入射角', '${Num.f(_angle, digits: 0)}°',
        at: Offset(size.width * 0.4, size.height * 0.78), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '太阳能电池';
}
