import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 稳态与调节：人体内环境（高中生物「内环境稳态的调节」核心）。
class HomeostasisModel extends SimModel {
  /// 体温
  double _temp = 37;

  /// 血糖浓度
  double _glucose = 5;

  /// 胰岛素分泌量
  double _insulin = 50;

  /// 运动强度
  double _exercise = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'temp',
          label: '体温',
          min: 34,
          max: 42,
          value: _temp,
          unit: '℃',
          step: 0.1,
        ),
        SimControl(
          key: 'glucose',
          label: '血糖浓度',
          min: 2,
          max: 12,
          unit: 'mmol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'insulin',
          label: '胰岛素分泌',
          min: 0,
          max: 100,
          unit: '%',
          step: 5,
        ),
        SimControl(
          key: 'exercise',
          label: '运动强度',
          min: 0,
          max: 100,
          unit: '%',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'temp') _temp = value;
    if (key == 'glucose') _glucose = value;
    if (key == 'insulin') _insulin = value;
    if (key == 'exercise') _exercise = value;
  }

  /// 体温调节后的稳定值：偏离 37 ℃ 越多，散热与产热的调节作用越强
  double get _stableTemp {
    final deviation = _temp - 37;
    return 37 - deviation * 0.5;
  }

  /// 血糖调节后的稳定值：胰岛素降糖，运动升糖，肝糖原分解保底
  double get _stableGlucose {
    const target = 5.0;
    // 胰岛素与胰高血糖素拮抗，把血糖拉向正常值
    var g = _glucose + (target - _glucose) * 0.4;
    // 胰岛素分泌超过 50% 时额外降糖
    g -= g * ((_insulin - 50) / 100) * 0.4;
    // 运动消耗血糖，肝糖原分解补充
    g += g * (_exercise / 100) * 0.3;
    // 低于 3.9 mmol/L 时胰高血糖素强烈升糖
    if (g < 3.9) g = 3.9 + (3.9 - g) * 0.5;
    return g;
  }

  @override
  SimSnapshot get snapshot {
    final st = _stableTemp;
    final sg = _stableGlucose;
    final tempOk = (st - 37).abs() <= 1;
    final glucoseOk = sg >= 3.9 && sg <= 6.1;
    return SimSnapshot(
      numbers: {
        'temp': _temp,
        'glucose': _glucose,
        'insulin': _insulin,
        'exercise': _exercise,
        'stableTemp': st,
        'stableGlucose': sg,
        'tempDeviation': (st - 37).abs(),
        'glucoseDeviation': sg < 3.9
            ? 3.9 - sg
            : (sg > 6.1 ? sg - 6.1 : 0),
        'deviation': (st - 37).abs() + (sg < 3.9 ? 3.9 - sg : (sg > 6.1 ? sg - 6.1 : 0)),
      },
      texts: {
        'formula': '体温 36 ~ 37 ℃，血糖 3.9 ~ 6.1 mmol/L 为正常范围',
        'conclusion': '调节后体温 ${Num.f(st, digits: 1)} ℃、'
            '血糖 ${Num.f(sg, digits: 1)} mmol/L，'
            '${tempOk && glucoseOk ? '内环境稳态正常' : '偏离正常范围，需要调节'}',
        'law': '稳态的调节机制是神经—体液—免疫调节网络，'
            '内环境的理化性质保持相对稳定而不是恒定不变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.42;
    // 内环境三层：血浆、组织液、细胞内液
    const names = ['血浆', '组织液', '细胞内液'];
    final colors = [AppColors.danger, AppColors.info, AppColors.biology];
    final radii = [size.height * 0.3, size.height * 0.21, size.height * 0.12];
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(cx, cy), radii[i],
          Paint()..color = colors[i].withValues(alpha: 0.16));
      canvas.drawCircle(Offset(cx, cy), radii[i],
          Paint()
            ..color = colors[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
    for (var i = 0; i < 3; i++) {
      LabPaint.label(canvas, names[i],
          Offset(size.width * 0.22 + i * size.width * 0.28, size.height * 0.78),
          color: colors[i], size: 12, center: true);
    }
    // 体温计
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.1, 10, size.height * 0.2),
      Paint()..color = AppColors.chartAxis,
    );
    final mercuryH = size.height * 0.2 * ((_temp - 34) / 8).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.1 + size.height * 0.2 - mercuryH, 10, mercuryH),
      Paint()..color = AppColors.danger,
    );
    LabPaint.label(canvas, '体温 ${Num.f(_temp, digits: 1)} ℃',
        Offset(size.width * 0.16, size.height * 0.13), color: AppColors.danger, size: 12);
    LabPaint.label(canvas, '血糖 ${Num.f(_glucose, digits: 1)} mmol/L',
        Offset(size.width * 0.16, size.height * 0.2), color: AppColors.info, size: 12);
    LabPaint.readoutRow(canvas, [
      ('调节后体温', '${Num.f(_stableTemp, digits: 1)} ℃'),
      ('调节后血糖', '${Num.f(_stableGlucose, digits: 1)}'),
    ], area: Rect.fromLTWH(size.width * 0.1, size.height * 0.86, size.width * 0.8, 44),
        accent: AppColors.biology);
  }

  @override
  String get deviceLabel => '内环境与稳态';
}

/// 元素周期律：高中化学「物质结构与性质」核心。
class PeriodicTrendModel extends SimModel {
  /// 选中的元素序号
  int _index = 0;

  /// 周期
  int _period = 1;

  /// 族
  int _group = 1;

  static const _elements = [
    '氢 H', '锂 Li', '铍 Be', '硼 B', '碳 C', '氮 N', '氧 O', '氟 F', '氖 Ne',
    '钠 Na', '镁 Mg', '铝 Al', '硅 Si', '磷 P', '硫 S', '氯 Cl', '氩 Ar',
  ];

  /// 原子序数
  static const _z = [1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'index',
          label: '选择元素',
          min: 0,
          max: 16,
          value: _index.toDouble(),
          divisions: 17,
          optionLabels: _elements,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'index') _index = value.round().clamp(0, 16);
  }

  /// 由原子序数推断周期与族
  int get _period {
    final z = _z[_index];
    if (z <= 2) return 1;
    if (z <= 10) return 2;
    if (z <= 18) return 3;
    return 4;
  }

  int get _group {
    final z = _z[_index];
    if (z == 1) return 1;
    if (z == 2) return 18;
    if (z <= 10) return z - 2;
    if (z <= 18) return z - 10;
    return 1;
  }

  /// 原子半径（相对值，pm）
  double get _radius {
    final p = _period;
    final g = _group;
    // 同周期从左到右减小，同主族从上到下增大
    return (140 - g * 3.6) + (p - 1) * 18;
  }

  /// 第一电离能（相对值）
  double get _ionization {
    final g = _group;
    final p = _period;
    var e = 700 + (18 - g) * 22 - (p - 1) * 45;
    // 氮、氧、氟的半充满/全充满稳定结构
    if (_index == 6 || _index == 8 || _index == 9) e += 90;
    if (_index == 7) e += 30;
    return e;
  }

  /// 非金属性（相对值）
  double get _nonmetal {
    final g = _group;
    return (19 - g) / 17 * 100;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'index': _index.toDouble(),
        'period': _period.toDouble(),
        'group': _group.toDouble(),
        'z': _z[_index].toDouble(),
        'radius': _radius,
        'ionization': _ionization,
        'nonmetal': _nonmetal,
      },
      texts: {
        'name': _elements[_index],
        'conclusion': '${_elements[_index]}：第 $_period 周期，第 $_group 族，'
            '原子半径约 ${Num.f(_radius, digits: 0)} pm，'
            '第一电离能约 ${Num.f(_ionization, digits: 0)} kJ/mol',
        'law': '同周期从左到右原子半径减小、第一电离能与非金属性增大；'
            '同主族从上到下原子半径增大、第一电离能减小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    // 简化周期表：3 行 8 列
    final cellW = size.width * 0.78 / 8;
    final cellH = size.height * 0.14;
    final left = size.width * 0.11;
    final top = size.height * 0.28;
    for (var i = 0; i < 17; i++) {
      final p = _periodOf(_z[i]);
      final g = _groupOf(_z[i]);
      final x = left + (g - 1) * cellW;
      final y = top + (p - 1) * cellH;
      final isSel = i == _index;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, cellW - 3, cellH - 3),
          const Radius.circular(4),
        ),
        Paint()..color = isSel ? AppColors.primary : AppColors.chartAxis.withValues(alpha: 0.5),
      );
      if (isSel) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, cellW - 3, cellH - 3),
            const Radius.circular(4),
          ),
          Paint()
            ..color = AppColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
      LabPaint.label(canvas, _elements[i].split(' ').first,
          Offset(x + (cellW - 3) / 2, y + (cellH - 3) / 2),
          color: isSel ? AppColors.bg : AppColors.textDim,
          size: 10,
          center: true);
    }
    // 趋势箭头
    LabPaint.arrow(canvas, Offset(left, top - 16), Offset(left + cellW * 7, top - 16),
        color: AppColors.info, width: 1.6);
    LabPaint.label(canvas, '原子半径减小、第一电离能增大',
        Offset(left + cellW * 3.5, top - 30), color: AppColors.info, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('周期', '$_period'),
      ('族', '$_group'),
      ('电离能', '${Num.f(_ionization, digits: 0)}'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.76, size.width * 0.84, 44),
        accent: AppColors.primary);
  }

  int _periodOf(int z) {
    if (z <= 2) return 1;
    if (z <= 10) return 2;
    if (z <= 18) return 3;
    return 4;
  }

  int _groupOf(int z) {
    if (z == 1) return 1;
    if (z == 2) return 18;
    if (z <= 10) return z - 2;
    if (z <= 18) return z - 10;
    return 1;
  }

  @override
  String get deviceLabel => '元素周期律';
}

/// 电磁感应中的能量转化：高中物理「电磁感应」综合实验。
class InductionEnergyModel extends SimModel {
  /// 线圈匝数
  double _turns = 100;

  /// 磁通量变化率
  double _dPhi = 2;

  /// 电阻
  double _resistance = 10;

  /// 运动速度
  double _speed = 1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'turns',
          label: '线圈匝数',
          min: 10,
          max: 500,
          value: _turns,
          unit: '匝',
          step: 10,
        ),
        SimControl(
          key: 'dPhi',
          label: '磁通量变化率',
          min: 0.1,
          max: 10,
          value: _dPhi,
          unit: 'Wb/s',
          step: 0.1,
        ),
        SimControl(
          key: 'resistance',
          label: '线圈电阻',
          min: 1,
          max: 50,
          value: _resistance,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'speed',
          label: '切割速度',
          min: 0.2,
          max: 5,
          value: _speed,
          unit: 'm/s',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'turns') _turns = value;
    if (key == 'dPhi') _dPhi = value;
    if (key == 'resistance') _resistance = value;
    if (key == 'speed') _speed = value;
  }

  @override
  SimSnapshot get snapshot {
    final emf = _turns * _dPhi * _speed;
    final current = emf / _resistance;
    final power = emf * current;
    return SimSnapshot(
      numbers: {
        'turns': _turns,
        'dPhi': _dPhi,
        'resistance': _resistance,
        'speed': _speed,
        'emf': emf,
        'current': current,
        'power': power,
      },
      texts: {
        'formula': 'E = n ΔΦ/Δt，I = E / R，P = EI',
        'conclusion': '感应电动势 ${Num.f(emf, digits: 2)} V，'
            '电流 ${Num.f(current, digits: 3)} A，'
            '电阻发热功率 ${Num.f(power, digits: 2)} W',
        'law': '感应电动势的大小与线圈匝数、磁通量变化率成正比；'
            '楞次定律决定感应电流的方向总是阻碍引起它的原因',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    // 磁场（竖直磁感线）
    for (var i = 0; i < 9; i++) {
      final x = size.width * 0.12 + i * size.width * 0.085;
      LabPaint.arrow(canvas, Offset(x, cy - 90), Offset(x, cy + 90),
          color: AppColors.chartAxis, width: 1.2, head: 6);
    }
    // 线圈（矩形）
    final w = size.width * 0.34;
    final h = size.height * 0.24;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.42, cy - h / 2, w, h),
      Paint()
        ..color = AppColors.warning
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // 切割方向
    LabPaint.arrow(canvas, Offset(size.width * 0.42 - 34, cy), Offset(size.width * 0.42 - 6, cy),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, 'v', Offset(size.width * 0.42 - 40, cy),
        color: AppColors.danger, size: 13);
    LabPaint.label(canvas, '线圈 ${Num.f(_turns, digits: 0)} 匝',
        Offset(size.width * 0.42 + w / 2, cy - h / 2 - 18),
        color: AppColors.warning, size: 12, center: true);
    LabPaint.readoutRow(canvas, [
      ('电动势', '${Num.f(_turns * _dPhi * _speed, digits: 2)} V'),
      ('电流', '${Num.f(_turns * _dPhi * _speed / _resistance, digits: 3)} A'),
      ('功率', '${Num.f(_turns * _dPhi * _speed * _turns * _dPhi * _speed / _resistance, digits: 2)} W'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '电磁感应与能量转化';
}

/// 化学平衡常数：高中化学「化学反应原理」核心。
///
/// K 由温度唯一确定，Q 由当前各物质浓度决定；两者比较即可判断反应方向。
class EquilibriumConstantModel extends SimModel {
  /// 反应物 A 的浓度
  double _a = 1;

  /// 反应物 B 的浓度
  double _b = 1;

  /// 生成物 C 的浓度
  double _c = 0.5;

  /// 生成物 D 的浓度
  double _d = 0.5;

  /// 反应级数（决定分母中反应物的次数）
  int _order = 2;

  /// 温度
  double _temp = 100;

  static const _orderNames = ['一级反应', '二级反应', '零级反应'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'a',
          label: 'c(A)',
          min: 0.1,
          max: 5,
          value: _a,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'b',
          label: 'c(B)',
          min: 0.1,
          max: 5,
          value: _b,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'c',
          label: 'c(C)',
          min: 0.1,
          max: 5,
          value: _c,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'd',
          label: 'c(D)',
          min: 0.1,
          max: 5,
          value: _d,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'order',
          label: '反应级数',
          min: 0,
          max: 2,
          value: _order.toDouble(),
          divisions: 3,
          optionLabels: _orderNames,
          step: 1,
        ),
        SimControl(
          key: 'temp',
          label: '温度',
          min: 20,
          max: 300,
          value: _temp,
          unit: '℃',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'a') _a = value;
    if (key == 'b') _b = value;
    if (key == 'c') _c = value;
    if (key == 'd') _d = value;
    if (key == 'order') _order = value.round().clamp(0, 2);
    if (key == 'temp') _temp = value;
  }

  /// 平衡常数只与温度有关：吸热反应升温 K 增大，这里按吸热反应建模
  double get _k => 0.2 * (1 + (_temp - 100) / 400);

  @override
  SimSnapshot get snapshot {
    final numerator = _c * _d;
    final denominator = switch (_order) {
      0 => 1.0,
      1 => _a,
      _ => _a * _b,
    };
    final k = _k;
    final q = numerator / denominator;
    final forward = q < k;
    return SimSnapshot(
      numbers: {
        'a': _a,
        'b': _b,
        'c': _c,
        'd': _d,
        'order': _order.toDouble(),
        'temp': _temp,
        'k': k,
        'q': q,
        'ratio': k == 0 ? 0 : q / k,
      },
      texts: {
        'formula': 'K = c(C)^c · c(D)^d / (c(A)^a · c(B)^b)',
        'conclusion': 'K = ${Num.f(k, digits: 3)}，'
            '当前浓度商 Q = ${Num.f(q, digits: 3)}，'
            '${forward ? '反应正向进行' : '反应逆向进行'}',
        'law': '平衡常数只与温度有关，温度升高 K 增大（吸热反应）或减小（放热反应），'
            '浓度和压强的改变不改变 K',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    // 反应物与生成物方块
    final w = size.width * 0.22;
    final h = size.height * 0.2;
    _box(canvas, Rect.fromLTWH(size.width * 0.1, cy - h / 2, w, h),
        'A + B', AppColors.info);
    _box(canvas, Rect.fromLTWH(size.width * 0.68, cy - h / 2, w, h),
        'C + D', AppColors.warning);
    LabPaint.arrow(canvas, Offset(size.width * 0.34, cy - 12),
        Offset(size.width * 0.66, cy - 12), color: AppColors.success, width: 2.4);
    LabPaint.arrow(canvas, Offset(size.width * 0.66, cy + 12),
        Offset(size.width * 0.34, cy + 12), color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '${_orderNames[_order]}',
        Offset(size.width * 0.5, cy - 40), color: AppColors.primary, size: 13, center: true);
    LabPaint.readoutRow(canvas, [
      ('K', Num.f(_k, digits: 3)),
      ('Q', Num.f(_c * _d / _switchDenom(), digits: 3)),
    ], area: Rect.fromLTWH(size.width * 0.12, size.height * 0.72, size.width * 0.76, 44),
        accent: AppColors.primary);
  }

  double _switchDenom() {
    if (_order == 0) return 1;
    if (_order == 1) return _a;
    return _a * _b;
  }

  void _box(Canvas canvas, Rect area, String text, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(8)),
      Paint()..color = color.withValues(alpha: 0.16),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(8)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    LabPaint.label(canvas, text, area.center, color: color, size: 15, center: true);
  }

  @override
  String get deviceLabel => '化学平衡常数';
}

/// 简谐运动：高中物理「机械振动」核心实验。
///
/// 频率由弹簧振子的固有属性决定：f = (1/2π)√(k/m)，与振幅无关。
class SimpleHarmonicModel extends SimModel {
  /// 振幅
  double _amplitude = 10;

  /// 弹簧劲度系数
  double _k = 20;

  /// 振子质量
  double _mass = 0.5;

  double _phase = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'amplitude',
          label: '振幅 A',
          min: 2,
          max: 20,
          value: _amplitude,
          unit: 'cm',
          step: 0.5,
        ),
        SimControl(
          key: 'k',
          label: '劲度系数 k',
          min: 5,
          max: 60,
          value: _k,
          unit: 'N/m',
          step: 1,
        ),
        SimControl(
          key: 'mass',
          label: '质量 m',
          min: 0.1,
          max: 2,
          value: _mass,
          unit: 'kg',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'amplitude') _amplitude = value;
    if (key == 'k') _k = value;
    if (key == 'mass') _mass = value;
  }

  /// 固有频率：f = (1/2π)√(k/m)
  double get _frequency => math.sqrt(_k / _mass) / (2 * math.pi);

  @override
  SimSnapshot get snapshot {
    final frequency = _frequency;
    final period = 1 / frequency;
    final x = _amplitude * math.sin(2 * math.pi * frequency * _phase);
    final v = _amplitude * 2 * math.pi * frequency * math.cos(2 * math.pi * frequency * _phase);
    return SimSnapshot(
      numbers: {
        'amplitude': _amplitude,
        'frequency': frequency,
        'k': _k,
        'mass': _mass,
        'period': period,
        'x': x,
        'v': v,
        'naturalFrequency': frequency,
        'energy': 0.5 * _k * _amplitude * _amplitude,
      },
      texts: {
        'formula': 'T = 2π√(m/k)，x = A sin(ωt)',
        'conclusion': '周期 ${Num.f(period, digits: 2)} s，'
            '频率 ${Num.f(frequency, digits: 2)} Hz，'
            '弹簧弹能 ${Num.f(0.5 * _k * _amplitude * _amplitude, digits: 1)} J',
        'law': '简谐运动中位移和速度都是时间的正弦或余弦函数，'
            '回复力 F = -kx 始终与位移方向相反',
      },
    );
  }

  @override
  void step(double dt) {
    _phase += dt;
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.44;
    final midX = size.width * 0.5;
    final scale = size.width * 0.3 / 20;
    // 平衡位置
    LabPaint.dashed(canvas, Offset(size.width * 0.12, cy), Offset(size.width * 0.88, cy),
        color: AppColors.chartAxis, dash: 6, gap: 5);
    // 正弦曲线
    final path = Path();
    for (double px = size.width * 0.12; px <= size.width * 0.88; px += 2) {
      final t = (px - size.width * 0.12) / (size.width * 0.76) * (2 / _frequency);
      final y = cy - _amplitude * scale * math.sin(2 * math.pi * _frequency * t);
      if (px == size.width * 0.12) {
        path.moveTo(px, y);
      } else {
        path.lineTo(px, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // 当前振子位置
    final x = _amplitude * scale * math.sin(2 * math.pi * _frequency * _phase);
    canvas.drawCircle(Offset(midX + x, cy), 9, Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '平衡位置', Offset(midX, cy + 26),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('周期', '${Num.f(1 / _frequency, digits: 2)} s'),
      ('位移', '${Num.f(x / scale, digits: 1)} cm'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '简谐运动';
}

/// 神经系统的分级调节（人教版七年级下「神经系统的分级调节」）。
class HierarchyModel extends SimModel {
  /// 刺激强度
  double _stimulus = 40;

  /// 是否存在高级中枢（大脑皮层）
  bool _cortex = true;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'stimulus',
          label: '刺激强度',
          min: 5,
          max: 100,
          unit: '%',
          step: 5,
        ),
        SimControl(
          key: 'cortex',
          label: '大脑皮层',
          min: 0,
          max: 1,
          value: _cortex ? 1 : 0,
          divisions: 2,
          optionLabels: ['有', '已损毁'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'stimulus') _stimulus = value;
    if (key == 'cortex') _cortex = value.round() == 1;
  }

  @override
  SimSnapshot get snapshot {
    // 有大脑皮层：能形成条件反射并有分级调节；损毁后只剩脊髓反射
    final reflex = _cortex ? 100.0 : _stimulus;
    final voluntary = _cortex ? _stimulus : 0.0;
    return SimSnapshot(
      numbers: {
        'stimulus': _stimulus,
        'cortex': _cortex ? 1 : 0,
        'reflex': reflex,
        'voluntary': voluntary,
        'level': _cortex ? 3 : 1,
      },
      texts: {
        'formula': '反射弧：感受器 → 传入神经 → 神经中枢 → 传出神经 → 效应器',
        'conclusion': _cortex
            ? '大脑皮层完整，可以形成条件反射，躯体运动受大脑皮层支配'
            : '大脑皮层损毁，只能完成非条件反射，躯体运动失去高级中枢的调控',
        'law': '脊髓是反射中枢，脑干调节呼吸心跳，大脑皮层是最高级中枢；'
            '低级中枢受高级中枢的调控',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    // 脑的三级
    final levels = [
      ('大脑皮层', _cortex ? AppColors.primary : AppColors.chartAxis, size.height * 0.3),
      ('脑干', AppColors.warning, size.height * 0.24),
      ('脊髓', AppColors.info, size.height * 0.18),
    ];
    for (var i = 0; i < levels.length; i++) {
      final y = size.height * 0.2 + i * size.height * 0.14;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, y), width: size.width * 0.5, height: size.height * 0.11),
          const Radius.circular(8),
        ),
        Paint()..color = levels[i].$2.withValues(alpha: 0.22),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, y), width: size.width * 0.5, height: size.height * 0.11),
          const Radius.circular(8),
        ),
        Paint()
          ..color = levels[i].$2
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      LabPaint.label(canvas, levels[i].$1, Offset(cx, y),
          color: levels[i].$2, size: 13, center: true);
      // 调控箭头（向下）
      if (i < levels.length - 1) {
        LabPaint.arrow(canvas, Offset(cx, y + size.height * 0.06),
            Offset(cx, y + size.height * 0.13),
            color: _cortex ? AppColors.danger : AppColors.chartAxis, width: 1.6, head: 6);
      }
    }
    LabPaint.label(canvas,
        _cortex ? '高级中枢调控低级中枢' : '皮层损毁，只剩低级中枢',
        Offset(cx, size.height * 0.66), color: AppColors.textDim, size: 12, center: true);
    LabPaint.readoutRow(canvas, [
      ('反射完成率', '${Num.f(_cortex ? 100 : _stimulus, digits: 0)}%'),
      ('自主运动', '${Num.f(_cortex ? _stimulus : 0, digits: 0)}%'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '神经系统的分级调节';
}
