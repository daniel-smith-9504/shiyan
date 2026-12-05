import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 简谐运动：高中物理「机械振动」核心实验。
///
/// 周期由弹簧振子的固有属性决定：T = 2π√(m/k)，与振幅无关。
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

  /// 固有周期 T = 2π√(m/k)
  double get _period => 2 * math.pi * math.sqrt(_mass / _k);

  @override
  SimSnapshot get snapshot {
    final period = _period;
    final frequency = 1 / period;
    final omega = 2 * math.pi * frequency;
    final x = _amplitude * math.sin(omega * _phase);
    final v = _amplitude * omega * math.cos(omega * _phase);
    return SimSnapshot(
      numbers: {
        'amplitude': _amplitude,
        'k': _k,
        'mass': _mass,
        'period': period,
        'frequency': frequency,
        'x': x,
        'v': v,
        'energy': 0.5 * _k * _amplitude * _amplitude,
      },
      texts: {
        'formula': 'T = 2π√(m/k)，x = A sin(ωt)',
        'conclusion': '周期 ${Num.f(period, digits: 2)} s，'
            '频率 ${Num.f(frequency, digits: 2)} Hz，'
            '弹簧弹能 ${Num.f(0.5 * _k * _amplitude * _amplitude, digits: 1)} J',
        'law': '简谐运动的周期只由振子的质量与弹簧的劲度系数决定，与振幅无关；'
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
    final period = _period;
    final frequency = 1 / period;

    LabPaint.dashed(canvas, Offset(size.width * 0.12, cy), Offset(size.width * 0.88, cy),
        color: AppColors.chartAxis, dash: 6);

    final path = Path();
    for (double px = size.width * 0.12; px <= size.width * 0.88; px += 2) {
      final t = (px - size.width * 0.12) / (size.width * 0.76) * period;
      final y = cy - _amplitude * scale * math.sin(2 * math.pi * t / period);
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

    final x = _amplitude * scale * math.sin(2 * math.pi * frequency * _phase);
    canvas.drawCircle(Offset(midX + x, cy), 9, Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '平衡位置', Offset(midX, cy + 26),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('周期', '${Num.f(period, digits: 2)} s'),
      ('位移', '${Num.f(x / scale, digits: 1)} cm'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '简谐运动';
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
    for (var i = 0; i < 9; i++) {
      final x = size.width * 0.12 + i * size.width * 0.085;
      LabPaint.arrow(canvas, Offset(x, cy - 90), Offset(x, cy + 90),
          color: AppColors.chartAxis, width: 1.2, head: 6);
    }
    final w = size.width * 0.34;
    final h = size.height * 0.24;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.42, cy - h / 2, w, h),
      Paint()
        ..color = AppColors.warning
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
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

/// 元素周期律：高中化学「物质结构与性质」核心。
class PeriodicTrendModel extends SimModel {
  /// 选中的元素序号
  int _index = 0;

  static const _elements = [
    '氢', '锂', '铍', '硼', '碳', '氮', '氧', '氟', '氖',
    '钠', '镁', '铝', '硅', '磷', '硫', '氯', '氩',
  ];

  static const _symbols = [
    'H', 'Li', 'Be', 'B', 'C', 'N', 'O', 'F', 'Ne',
    'Na', 'Mg', 'Al', 'Si', 'P', 'S', 'Cl', 'Ar',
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

  /// 所属周期
  int get _period {
    final z = _z[_index];
    if (z <= 2) return 1;
    if (z <= 10) return 2;
    if (z <= 18) return 3;
    return 4;
  }

  /// 所属族
  int get _group {
    final z = _z[_index];
    if (z == 1) return 1;
    if (z == 2) return 18;
    if (z <= 10) return z - 2;
    if (z <= 18) return z - 10;
    return 1;
  }

  /// 原子半径（相对值，pm）
  double get _radius => (140 - _group * 3.6) + (_period - 1) * 18;

  /// 第一电离能（相对值，kJ/mol）
  double get _ionization {
    var e = 700.0 + (18 - _group) * 22 - (_period - 1) * 45;
    // 氮（半充满）、氧与氟（全充满）结构更稳定，第一电离能反常偏高
    if (_index == 6) e += 90;
    if (_index == 8 || _index == 9) e += 110;
    if (_index == 7) e += 30;
    return e;
  }

  /// 非金属性（相对值）
  double get _nonmetal => (19 - _group) / 17 * 100;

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
        'name': '${_elements[_index]} ${_symbols[_index]}',
        'conclusion': '${_elements[_index]}（${_symbols[_index]}）：'
            '第 $_period 周期，第 $_group 族，'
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
    final cellW = size.width * 0.78 / 8;
    final cellH = size.height * 0.14;
    final left = size.width * 0.11;
    final top = size.height * 0.3;
    for (var i = 0; i < _z.length; i++) {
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
      LabPaint.label(canvas, _symbols[i], Offset(x + (cellW - 3) / 2, y + (cellH - 3) / 2),
          color: isSel ? AppColors.bg : AppColors.textDim,
          size: 10,
          center: true);
    }
    LabPaint.arrow(canvas, Offset(left, top - 14), Offset(left + cellW * 7, top - 14),
        color: AppColors.info, width: 1.6);
    LabPaint.label(canvas, '原子半径减小、第一电离能增大',
        Offset(left + cellW * 3.5, top - 28), color: AppColors.info, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('周期', '$_period'),
      ('族', '$_group'),
      ('电离能', Num.f(_ionization, digits: 0)),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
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

/// 化学平衡常数：高中化学「化学反应原理」核心。
///
/// K 只与温度有关；Q 是当前浓度商，二者比较即可判断反应方向。
class EquilibriumConstantModel extends SimModel {
  /// 温度
  double _temp = 100;

  /// 反应物 A 的浓度
  double _a = 1;

  /// 反应物 B 的浓度
  double _b = 1;

  /// 生成物 C 的浓度
  double _c = 0.5;

  /// 生成物 D 的浓度
  double _d = 0.5;

  /// 反应级数
  int _order = 2;

  static const _orderNames = ['一级反应', '二级反应', '三级反应'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'temp',
          label: '温度',
          min: 20,
          max: 400,
          value: _temp,
          unit: '℃',
          step: 10,
        ),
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
          label: '总反应级数',
          min: 0,
          max: 2,
          value: _order.toDouble(),
          divisions: 3,
          optionLabels: _orderNames,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'temp') _temp = value;
    if (key == 'a') _a = value;
    if (key == 'b') _b = value;
    if (key == 'c') _c = value;
    if (key == 'd') _d = value;
    if (key == 'order') _order = value.round().clamp(0, 2);
  }

  /// 平衡常数：只随温度变化（这里设定为吸热反应，升温 K 增大）
  double get _k => 0.2 * (1 + (_temp - 100) / 400);

  /// 当前浓度商
  double get _q {
    final numerator = _c * _d;
    final denominator = switch (_order) {
      0 => 1.0,
      1 => _a,
      _ => _a * _b,
    };
    return numerator / denominator;
  }

  @override
  SimSnapshot get snapshot {
    final k = _k;
    final q = _q;
    return SimSnapshot(
      numbers: {
        'temp': _temp,
        'a': _a,
        'b': _b,
        'c': _c,
        'd': _d,
        'order': _order.toDouble(),
        'k': k,
        'q': q,
        'ratio': k == 0 ? 0 : q / k,
      },
      texts: {
        'formula': 'K = c(C)·c(D) / (c(A)·c(B))',
        'conclusion': 'K = ${Num.f(k, digits: 3)}，'
            '当前浓度商 Q = ${Num.f(q, digits: 3)}，'
            '${q < k ? '反应正向进行' : (q > k ? '反应逆向进行' : '处于平衡状态')}',
        'law': '平衡常数只与温度有关；改变浓度或压强不改变 K，'
            '但会改变浓度商 Q 从而改变反应方向',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    final w = size.width * 0.22;
    final h = size.height * 0.2;
    _box(canvas, Rect.fromLTWH(size.width * 0.1, cy - h / 2, w, h), 'A + B', AppColors.info);
    _box(canvas, Rect.fromLTWH(size.width * 0.68, cy - h / 2, w, h), 'C + D', AppColors.warning);
    LabPaint.arrow(canvas, Offset(size.width * 0.34, cy - 12),
        Offset(size.width * 0.66, cy - 12), color: AppColors.success, width: 2.4);
    LabPaint.arrow(canvas, Offset(size.width * 0.66, cy + 12),
        Offset(size.width * 0.34, cy + 12), color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '${_orderNames[_order]}  ${Num.f(_temp, digits: 0)} ℃',
        Offset(size.width * 0.5, cy - 40), color: AppColors.primary, size: 13, center: true);
    LabPaint.readoutRow(canvas, [
      ('K', Num.f(_k, digits: 3)),
      ('Q', Num.f(_q, digits: 3)),
    ], area: Rect.fromLTWH(size.width * 0.12, size.height * 0.74, size.width * 0.76, 44),
        accent: AppColors.primary);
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

/// 稳态与调节：高中生物「内环境稳态的调节」核心。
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
          value: _glucose,
          unit: 'mmol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'insulin',
          label: '胰岛素分泌',
          min: 0,
          max: 100,
          value: _insulin,
          unit: '%',
          step: 5,
        ),
        SimControl(
          key: 'exercise',
          label: '运动强度',
          min: 0,
          max: 100,
          value: _exercise,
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

  /// 体温调节后的稳定值：偏离越多，调节作用越强
  double get _stableTemp => 37 - (_temp - 37) * 0.5;

  /// 血糖调节后的稳定值
  double get _stableGlucose {
    var g = _glucose + (5.0 - _glucose) * 0.4;
    g -= g * ((_insulin - 50) / 100) * 0.4;
    g += g * (_exercise / 100) * 0.3;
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
        'glucoseDeviation':
            sg < 3.9 ? 3.9 - sg : (sg > 6.1 ? sg - 6.1 : 0),
        'deviation': (st - 37).abs() +
            (sg < 3.9 ? 3.9 - sg : (sg > 6.1 ? sg - 6.1 : 0)),
      },
      texts: {
        'formula': '正常体温 36 ~ 37 ℃，正常血糖 3.9 ~ 6.1 mmol/L',
        'conclusion': '调节后体温 ${Num.f(st, digits: 1)} ℃、'
            '血糖 ${Num.f(sg, digits: 1)} mmol/L，'
            '${tempOk && glucoseOk ? '内环境稳态正常' : '偏离正常范围，需要调节'}',
        'law': '稳态的调节机制是神经—体液—免疫调节网络；'
            '内环境的理化性质保持相对稳定，而不是恒定不变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.44;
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
          Offset(size.width * 0.22 + i * size.width * 0.28, size.height * 0.8),
          color: colors[i], size: 12, center: true);
    }
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.1, 10, size.height * 0.2),
      Paint()..color = AppColors.chartAxis,
    );
    final mercuryH = size.height * 0.2 * ((_temp - 34) / 8).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(
          size.width * 0.08, size.height * 0.1 + size.height * 0.2 - mercuryH, 10, mercuryH),
      Paint()..color = AppColors.danger,
    );
    LabPaint.label(canvas, '体温 ${Num.f(_temp, digits: 1)} ℃',
        Offset(size.width * 0.16, size.height * 0.13), color: AppColors.danger, size: 12);
    LabPaint.label(canvas, '血糖 ${Num.f(_glucose, digits: 1)} mmol/L',
        Offset(size.width * 0.16, size.height * 0.2), color: AppColors.info, size: 12);
    LabPaint.readoutRow(canvas, [
      ('调节后体温', '${Num.f(_stableTemp, digits: 1)} ℃'),
      ('调节后血糖', Num.f(_stableGlucose, digits: 1)),
    ], area: Rect.fromLTWH(size.width * 0.1, size.height * 0.88, size.width * 0.8, 44),
        accent: AppColors.biology);
  }

  @override
  String get deviceLabel => '内环境与稳态';
}

/// 神经系统的分级调节（初中生物「神经系统的分级调节」）。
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
          value: _stimulus,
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
    // 有大脑皮层：能形成条件反射，躯体运动受高级中枢调控；损毁后只剩非条件反射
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
    final levels = [
      ('大脑皮层', _cortex ? AppColors.primary : AppColors.chartAxis),
      ('脑干', AppColors.warning),
      ('脊髓', AppColors.info),
    ];
    for (var i = 0; i < levels.length; i++) {
      final y = size.height * 0.2 + i * size.height * 0.14;
      final rect = Rect.fromCenter(
          center: Offset(cx, y), width: size.width * 0.5, height: size.height * 0.11);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = levels[i].$2.withValues(alpha: 0.22),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()
          ..color = levels[i].$2
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      LabPaint.label(canvas, levels[i].$1, Offset(cx, y),
          color: levels[i].$2, size: 13, center: true);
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
