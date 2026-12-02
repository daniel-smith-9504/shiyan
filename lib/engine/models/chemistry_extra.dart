import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 物质的量：n = m/M
class MoleModel extends SimModel {
  double _mass = 18;
  double _molar = 36.5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '物质质量 m',
          min: 1,
          max: 200,
          value: _mass,
          unit: 'g',
          step: 1,
        ),
        SimControl(
          key: 'molar',
          label: '摩尔质量 M',
          min: 2,
          max: 200,
          value: _molar,
          unit: 'g/mol',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'mass') _mass = value;
    if (key == 'molar') _molar = value;
  }

  double get _n => _mass / _molar;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'n': _n,
          'mass': _mass,
          'molar': _molar,
          'particles': _n * 6.02e23,
        },
        texts: {
          'formula': 'n = m/M，N = n × NA',
          'conclusion': '物质的量 n = ${Num.f(_n, digits: 3)} mol，'
              '含粒子数约 ${Num.sci(_n * 6.02e23)} 个',
          'law': '摩尔是物质的量单位，1 mol 任何粒子含有 6.02×10²³ 个粒子',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    // 分子群
    final cx = size.width * 0.32;
    final cy = size.height * 0.42;
    final count = (_n * 12).round().clamp(4, 40);
    for (var i = 0; i < count; i++) {
      final ang = i * 2.399;
      final rr = 12 * math.sqrt(i.toDouble());
      final p = Offset(cx + math.cos(ang) * rr * 1.6, cy + math.sin(ang) * rr);
      LabPaint.circle(canvas, p, 7, color: AppColors.chemistry.withValues(alpha: 0.85));
    }
    LabPaint.label(canvas, '$count 个示意粒子', Offset(cx, size.height * 0.76),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '物质的量 n', '${Num.f(_n, digits: 3)} mol',
        at: Offset(size.width * 0.58, size.height * 0.1), accent: AppColors.primary);
    LabPaint.readout(canvas, '质量 m', '${Num.f(_mass, digits: 1)} g',
        at: Offset(size.width * 0.58, size.height * 0.26), accent: AppColors.warning);
    LabPaint.readout(canvas, '摩尔质量 M', '${Num.f(_molar, digits: 1)} g/mol',
        at: Offset(size.width * 0.58, size.height * 0.42), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '物质的量';
}

/// 溶液浓度换算：质量分数与物质的量浓度
class ConcentrationModel extends SimModel {
  double _c = 0.5;
  double _v = 0.5;
  double _molarMass = 58.5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'c',
          label: '物质的量浓度 c',
          min: 0.1,
          max: 5,
          value: _c,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'v',
          label: '溶液体积 V',
          min: 0.1,
          max: 2,
          value: _v,
          unit: 'L',
          step: 0.1,
        ),
        SimControl(
          key: 'molarMass',
          label: '溶质摩尔质量 M',
          min: 10,
          max: 200,
          value: _molarMass,
          unit: 'g/mol',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'c':
        _c = value;
      case 'v':
        _v = value;
      case 'molarMass':
        _molarMass = value;
    }
  }

  double get _n => _c * _v;

  double get _mass => _n * _molarMass;

  double get _fraction => _mass / (_mass + _v * 1000) * 100;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'n': _n,
          'mass': _mass,
          'fraction': _fraction,
          'c': _c,
          'v': _v,
        },
        texts: {
          'formula': 'c = n/V，n = m/M，w = m(溶质)/m(溶液)',
          'conclusion': '溶质质量 ${Num.f(_mass, digits: 1)} g，'
              '质量分数 ${Num.f(_fraction, digits: 2)}%',
          'law': '物质的量浓度与质量分数可以互相换算',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final beaker = Rect.fromLTWH(
        size.width * 0.14, size.height * 0.24, size.width * 0.28, size.height * 0.46);
    LabPaint.beaker(canvas, beaker, fillRatio: 0.7, liquid: AppColors.chemistry);
    // 溶质颗粒
    final n = (_c * 14).round().clamp(6, 40);
    for (var i = 0; i < n; i++) {
      final ang = i * 2.399;
      final rr = 10 * math.sqrt(i.toDouble());
      final p = Offset(beaker.center.dx + math.cos(ang) * rr * 1.5,
          beaker.center.dy + math.sin(ang) * rr);
      LabPaint.circle(canvas, p, 5, color: AppColors.danger.withValues(alpha: 0.8));
    }
    LabPaint.label(canvas, '溶液 ${Num.f(_v, digits: 1)} L', beaker.center + const Offset(0, 40),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '溶质的量 n', '${Num.f(_n, digits: 3)} mol',
        at: Offset(size.width * 0.56, size.height * 0.1), accent: AppColors.primary);
    LabPaint.readout(canvas, '溶质质量', '${Num.f(_mass, digits: 1)} g',
        at: Offset(size.width * 0.56, size.height * 0.26), accent: AppColors.warning);
    LabPaint.readout(canvas, '质量分数 w', '${Num.f(_fraction, digits: 2)}%',
        at: Offset(size.width * 0.56, size.height * 0.42), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '溶液浓度';
}

/// 氧化还原反应：判断化合价变化与电子转移
class RedoxModel extends SimModel {
  int _reaction = 1;

  static const _reactions = [
    ('Fe + CuSO₄ → FeSO₄ + Cu', 'Fe: 0 → +2', 'Cu: +2 → 0'),
    ('2Na + Cl₂ → 2NaCl', 'Na: 0 → +1', 'Cl: 0 → −1'),
    ('2H₂O → 2H₂ + O₂', 'H: +1 → 0', 'O: −2 → 0'),
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'reaction',
          label: '反应类型',
          min: 0,
          max: 2,
          value: 0,
          divisions: 3,
          optionLabels: const ['Fe + CuCl₂', 'Na + Cl₂', 'H₂O 通电'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'reaction') _reaction = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'electrons': 2,
          'reaction': _reaction.toDouble(),
        },
        texts: {
          'formula': '化合价升降总数 = 转移电子数',
          'conclusion': '${_reactions[_reaction].$1}：${_reactions[_reaction].$2}，'
              '${_reactions[_reaction].$3}',
          'law': '失电子化合价升高被氧化，作还原剂；得电子化合价降低被还原，作氧化剂',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.34;
    // 反应式
    LabPaint.label(canvas, _reactions[_reaction].$1, Offset(size.width * 0.5, cy),
        color: AppColors.text, size: 15, center: true, weight: FontWeight.w600);
    // 氧化还原两边
    LabPaint.rect(canvas, Rect.fromLTWH(size.width * 0.08, size.height * 0.46,
        size.width * 0.38, size.height * 0.3),
        Paint()..color = AppColors.bgElevated);
    LabPaint.rect(canvas, Rect.fromLTWH(size.width * 0.54, size.height * 0.46,
        size.width * 0.38, size.height * 0.3),
        Paint()..color = AppColors.bgElevated);
    LabPaint.label(canvas, '被氧化（升价）', Offset(size.width * 0.27, size.height * 0.52),
        color: AppColors.warning, size: 12, center: true);
    LabPaint.label(canvas, '被还原（降价）', Offset(size.width * 0.73, size.height * 0.52),
        color: AppColors.info, size: 12, center: true);
    LabPaint.label(canvas, _reactions[_reaction].$2, Offset(size.width * 0.27, size.height * 0.62),
        color: AppColors.text, size: 13, center: true);
    LabPaint.label(canvas, _reactions[_reaction].$3, Offset(size.width * 0.73, size.height * 0.62),
        color: AppColors.text, size: 13, center: true);
    // 电子转移
    LabPaint.arrow(canvas, Offset(size.width * 0.46, size.height * 0.66),
        Offset(size.width * 0.54, size.height * 0.66), color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '转移 2 个电子', Offset(size.width * 0.5, size.height * 0.58),
        color: AppColors.danger, size: 11, center: true);
    LabPaint.readout(canvas, '判断依据', '化合价升降',
        at: Offset(size.width * 0.08, size.height * 0.06), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '氧化还原反应';
}

/// 化学平衡：浓度对平衡移动的影响
class EquilibriumModel extends SimModel {
  double _concentration = 1.0;
  bool _shifted = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'concentration',
          label: '反应物浓度',
          min: 0.2,
          max: 3.0,
          value: _concentration,
          unit: 'mol/L',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'concentration') {
      _concentration = value;
      _shifted = true;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '加入催化剂',
          icon: Icons.speed_rounded,
          primary: true,
          run: () => _shifted = true,
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final forward = _concentration;
    final backward = 1.0;
    final total = forward + backward;
    final forwardPct = forward / total * 100;
    return SimSnapshot(
      numbers: {
        'forward': forward,
        'backward': backward,
        'forwardPct': forwardPct,
        'concentration': _concentration,
      },
      texts: {
        'formula': '增大反应物浓度，平衡向正反应方向移动',
        'conclusion': _shifted
            ? '正反应方向产物占比 ${Num.f(forwardPct, digits: 1)}%'
            : '点击「加入催化剂」或改变浓度，观察平衡移动',
        'law': '催化剂同等程度改变正逆反应速率，不改变平衡状态',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final rx = size.width * 0.16;
    // 反应箭头
    LabPaint.arrow(canvas, Offset(cx - rx, cy), Offset(cx - 26, cy),
        color: AppColors.primary, width: 2.4);
    LabPaint.arrow(canvas, Offset(cx + rx, cy), Offset(cx + 26, cy),
        color: AppColors.info, width: 2.4);
    LabPaint.label(canvas, '正反应', Offset(cx - rx - 24, cy - 20),
        color: AppColors.primary, size: 11, center: true);
    LabPaint.label(canvas, '逆反应', Offset(cx + rx + 24, cy - 20),
        color: AppColors.info, size: 11, center: true);
    // 分子数量
    final fwd = (_concentration * 8).round().clamp(3, 22);
    final bwd = 8;
    for (var i = 0; i < fwd; i++) {
      final ang = i * 2.399;
      final rr = 9 * math.sqrt(i.toDouble());
      LabPaint.circle(canvas,
          Offset(cx - rx - 16 + math.cos(ang) * rr * 1.6, cy + 26 + math.sin(ang) * rr),
          6, color: AppColors.primary.withValues(alpha: 0.85));
    }
    for (var i = 0; i < bwd; i++) {
      final ang = i * 2.399 + 1.1;
      final rr = 9 * math.sqrt(i.toDouble());
      LabPaint.circle(canvas,
          Offset(cx + rx + 16 + math.cos(ang) * rr * 1.6, cy + 26 + math.sin(ang) * rr),
          6, color: AppColors.info.withValues(alpha: 0.85));
    }
    LabPaint.label(canvas, '反应物', Offset(cx - rx - 16, cy + 72),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.label(canvas, '生成物', Offset(cx + rx + 16, cy + 72),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '反应物浓度', '${Num.f(_concentration, digits: 1)} mol/L',
        at: Offset(size.width * 0.05, size.height * 0.06), accent: AppColors.primary);
    LabPaint.readout(canvas, '平衡移动', _shifted ? '向正反应方向' : '未移动',
        at: Offset(size.width * 0.52, size.height * 0.06), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '化学平衡';
}

/// 反应速率：浓度、温度、催化剂的影响
class RateModel extends SimModel {
  double _concentration = 0.5;
  double _temp = 20;
  bool _catalyst = false;
  double _time = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'concentration',
          label: '反应物浓度',
          min: 0.2,
          max: 3.0,
          value: _concentration,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'temp',
          label: '反应温度',
          min: 10,
          max: 90,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'concentration':
        _concentration = value;
      case 'temp':
        _temp = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _catalyst ? '取出催化剂' : '加入催化剂',
          icon: Icons.speed_rounded,
          primary: true,
          run: () {
            _catalyst = !_catalyst;
            _time = 0;
          },
        ),
      ];

  /// 反应速率（相对值）
  double get _rate =>
      _concentration * math.pow(2, (_temp - 25) / 10) * (_catalyst ? 5 : 1);

  @override
  void step(double dt) {
    _time += math.min(dt, 0.05);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'rate': _rate,
          'concentration': _concentration,
          'temp': _temp,
          'time': _time,
        },
        texts: {
          'formula': 'v ∝ c，升温 10 °C 速率约增大 2 倍',
          'conclusion': '当前相对反应速率为 ${Num.f(_rate, digits: 2)}',
          'law': '增大反应物浓度、升高温度、加入催化剂都能加快反应速率',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    // 试管
    final tube = Rect.fromLTWH(
        size.width * 0.3, size.height * 0.2, size.width * 0.18, size.height * 0.56);
    LabPaint.beaker(canvas, tube, fillRatio: 0.6, liquid: AppColors.chemistry);
    // 气泡
    final n = (_rate * 1.6).round().clamp(0, 18);
    for (var i = 0; i < n; i++) {
      final ph = (i * 37 % 100) / 100;
      final t = (_time * 0.7 + ph) % 1.0;
      final p = Offset(
        tube.left + 18 + (i * 23 % 60) / 60 * (tube.width - 36),
        tube.bottom - 16 - t * (tube.height - 60),
      );
      LabPaint.circle(canvas, p, 2.8, color: AppColors.text.withValues(alpha: 0.75));
    }
    if (_catalyst) {
      LabPaint.circle(canvas, Offset(tube.center.dx, tube.bottom - 22), 8,
          color: AppColors.success, fill: true);
      LabPaint.label(canvas, '催化剂', Offset(tube.center.dx, tube.bottom + 18),
          color: AppColors.success, size: 11, center: true);
    }
    LabPaint.readout(canvas, '相对反应速率', Num.f(_rate, digits: 2),
        at: Offset(size.width * 0.58, size.height * 0.1), accent: AppColors.primary);
    LabPaint.readout(canvas, '浓度', '${Num.f(_concentration, digits: 1)} mol/L',
        at: Offset(size.width * 0.58, size.height * 0.26), accent: AppColors.info);
    LabPaint.readout(canvas, '温度', '${Num.f(_temp, digits: 0)} °C',
        at: Offset(size.width * 0.58, size.height * 0.42), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '反应速率';
}
