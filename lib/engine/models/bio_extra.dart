import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 遗传的细胞学基础：减数分裂与配子种类
class MeiosisModel extends SimModel {
  int _stage = 3;

  static const _stageNames = ['间期', '减数第一次分裂', '减数第二次分裂', '受精'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'stage',
          label: '所处阶段',
          min: 0,
          max: 3,
          value: 0,
          divisions: 4,
          optionLabels: _stageNames,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'stage') _stage = value.round().clamp(0, 3);
  }

  /// 每种基因型产生的配子种类数
  int get _kinds => const [4, 2, 1, 1][_stage];

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'cells': _stage == 2 ? 4 : (_stage == 3 ? 1 : 2),
          'kinds': _kinds.toDouble(),
          'stage': _stage.toDouble(),
        },
        texts: {
          'formula': 'Aa 自交 → F₁ 基因型 AA : Aa : aa = 1 : 2 : 1',
          'conclusion': '处于${_stageNames[_stage]}时，可形成 $_kinds 种配子',
          'law': '减数第一次分裂同源染色体分离，等位基因随同源染色体分开而分离',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.height * 0.22;
    final cells = _stage == 2 ? 4 : (_stage == 3 ? 1 : 2);
    final cellR = cells == 4 ? r * 0.42 : (cells == 1 ? r : r * 0.7);
    final positions = <Offset>[];
    if (cells == 4) {
      positions.addAll([
        Offset(cx - cellR * 2.2, cy - cellR * 1.4),
        Offset(cx + cellR * 2.2, cy - cellR * 1.4),
        Offset(cx - cellR * 2.2, cy + cellR * 1.4),
        Offset(cx + cellR * 2.2, cy + cellR * 1.4),
      ]);
    } else if (cells == 2) {
      positions.addAll([Offset(cx - cellR * 1.8, cy), Offset(cx + cellR * 1.8, cy)]);
    } else {
      positions.add(Offset(cx, cy));
    }
    for (var i = 0; i < positions.length; i++) {
      final p = positions[i];
      LabPaint.circle(canvas, p, cellR, color: AppColors.biology.withValues(alpha: 0.16));
      LabPaint.circle(canvas, p, cellR,
          color: AppColors.biology, width: 1.8);
      // 染色体
      final chrom = _stage == 0 ? 4 : (_stage == 1 ? 2 : (_stage == 2 ? 1 : 2));
      for (var c = 0; c < chrom; c++) {
        final ang = c * math.pi / 2 + (i * 0.4);
        final cp = Offset(p.dx + math.cos(ang) * cellR * 0.42,
            p.dy + math.sin(ang) * cellR * 0.42);
        LabPaint.circle(canvas, cp, 4.5, color: AppColors.primary, fill: true);
      }
    }
    LabPaint.label(canvas, _stageNames[_stage], Offset(cx, size.height * 0.88),
        color: AppColors.text, size: 14, center: true, weight: FontWeight.w600);
    LabPaint.readout(canvas, '细胞数目', '$cells',
        at: Offset(size.width * 0.06, size.height * 0.06), accent: AppColors.biology);
    LabPaint.readout(canvas, '配子种类', '$_kinds',
        at: Offset(size.width * 0.5, size.height * 0.06), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '减数分裂';
}

/// 自由组合定律：两对等位基因的遗传
class DihybridModel extends SimModel {
  int _gen = 2;

  static const _combos = ['AaBb', 'AaBB', 'aaBb', 'AAbb'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'gen',
          label: '杂交组合',
          min: 0,
          max: 3,
          value: 2,
          divisions: 4,
          optionLabels: _combos,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'gen') _gen = value.round().clamp(0, 3);
  }

  /// A 与 a 的比例（3:1 或 1:1）
  List<double> get _ratioA => const [
        [3.0, 1.0],
        [1.0, 0.0],
        [1.0, 1.0],
        [0.0, 1.0],
      ][_gen];

  /// B 与 b 的比例
  List<double> get _ratioB => const [
        [3.0, 1.0],
        [1.0, 0.0],
        [1.0, 1.0],
        [1.0, 1.0],
      ][_gen];

  @override
  SimSnapshot get snapshot {
    final a = _ratioA;
    final b = _ratioB;
    return SimSnapshot(
      numbers: {
        'dominant': a[0] * b[0],
        'recessive': a[1] * b[1],
        'aRatio': a[0],
        'bRatio': b[0],
        'gen': _gen.toDouble(),
      },
      texts: {
        'formula': '自由组合定律：9 : 3 : 3 : 1',
        'conclusion': '${_combos[_gen]} 自交，后代性状分离比为 '
            '${Num.f(a[0] * b[0], digits: 0)} : ${Num.f(a[0] * b[1], digits: 0)} : '
            '${Num.f(a[1] * b[0], digits: 0)} : ${Num.f(a[1] * b[1], digits: 0)}',
        'law': '决定两对相对性状的基因位于非同源染色体上，遵循自由组合定律',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final a = _ratioA;
    final b = _ratioB;
    final colors = [
      AppColors.primary,
      AppColors.warning,
      AppColors.info,
      AppColors.chemistry,
    ];
    final labels = ['双显', 'A 显 B 隐', 'A 隐 B 显', '双隐'];
    final counts = [a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1]];
    final total = counts.fold<double>(0, (s, e) => s + e);
    final chart = Rect.fromLTWH(
        size.width * 0.1, size.height * 0.24, size.width * 0.8, size.height * 0.5);
    final bw = chart.width / 4 * 0.56;
    for (var i = 0; i < 4; i++) {
      final h = chart.height * (counts[i] / 16).clamp(0.02, 1.0);
      final x = chart.left + chart.width * (i + 0.5) / 4 - bw / 2;
      canvas.drawRect(Rect.fromLTWH(x, chart.bottom - h, bw, h),
          Paint()..color = colors[i].withValues(alpha: 0.85));
      LabPaint.label(canvas, Num.f(counts[i], digits: 0),
          Offset(x + bw / 2, chart.bottom - h - 10),
          color: colors[i], size: 12, center: true, weight: FontWeight.w600);
      LabPaint.label(canvas, labels[i], Offset(x + bw / 2, chart.bottom + 14),
          color: AppColors.textDim, size: 11, center: true);
    }
    LabPaint.line(canvas, chart.bottomLeft, chart.bottomRight,
        color: AppColors.chartAxis, width: 1.4);
    LabPaint.label(canvas, '${_combos[_gen]} 自交，共 ${Num.f(total, digits: 0)} 份后代',
        Offset(size.width * 0.5, size.height * 0.12),
        color: AppColors.text, size: 13, center: true, weight: FontWeight.w600);
    LabPaint.readout(canvas, '双显性状', '${Num.f(counts[0], digits: 0)} 份',
        at: Offset(size.width * 0.05, size.height * 0.8), accent: AppColors.primary);
    LabPaint.readout(canvas, '双隐性状', '${Num.f(counts[3], digits: 0)} 份',
        at: Offset(size.width * 0.52, size.height * 0.8), accent: AppColors.chemistry);
  }

  @override
  String get deviceLabel => '自由组合定律';
}

/// 种群数量的变化：J 型与 S 型增长曲线
class PopulationModel extends SimModel {
  int _type = 0;
  double _k = 300;
  double _time = 0;
  final List<SeriesPoint> _series = [];
  bool _running = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '增长类型',
          min: 0,
          max: 1,
          value: 1,
          divisions: 2,
          optionLabels: const ['J 型（理想）', 'S 型（现实）'],
          step: 1,
        ),
        SimControl(
          key: 'k',
          label: '环境容纳量 K',
          min: 100,
          max: 2000,
          value: _k,
          unit: '只',
          step: 50,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'type':
        _type = value.round();
        _series.clear();
        _time = 0;
      case 'k':
        _k = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _running ? '暂停' : '开始培养',
          icon: _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
          primary: true,
          run: () {
            _running = !_running;
            if (_running) {
              _time = 0;
              _series.clear();
            }
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_running) return;
    final h = math.min(dt, 0.05);
    _time += h;
    final t = _time;
    final n = _type == 0
        ? 10 * math.exp(0.4 * t)
        : (_k / (1 + 9 * math.exp(-0.5 * t)));
    SimModel.pushCapped(_series, SeriesPoint(t, n));
  }

  @override
  SimSnapshot get snapshot {
    final t = _time;
    final n = _type == 0
        ? 10 * math.exp(0.4 * t)
        : (_k / (1 + 9 * math.exp(-0.5 * t)));
    return SimSnapshot(
      numbers: {
        'population': n,
        'k': _k,
        'time': t,
        'growthRate': n * 0.4,
        'type': _type.toDouble(),
      },
      texts: {
        'formula': 'J 型：N = N0·λ^t；S 型：N = K/(1 + aN0·e^(-kt))',
        'conclusion': 't = ${Num.f(t, digits: 1)} 时种群数量为 '
            '${Num.f(n, digits: 0)} 只',
        'law': '自然状态下种群数量呈 S 型增长，一般不会超过环境容纳量 K',
      },
      series: _series,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.16, size.width * 0.76, size.height * 0.58);
    LabPaint.axes(canvas, chart, xLabel: 't', yLabel: 'N');
    final tMax = 12.0;
    final nMax = _type == 0 ? 1500.0 : _k * 1.2;
    // 理论曲线
    final pts = <Offset>[];
    for (var i = 0; i <= 60; i++) {
      final t = tMax * i / 60;
      final n = _type == 0
          ? 10 * math.exp(0.4 * t)
          : (_k / (1 + 9 * math.exp(-0.5 * t)));
      pts.add(Offset(
        chart.left + chart.width * (t / tMax),
        chart.bottom - chart.height * (n / nMax).clamp(0.0, 1.0),
      ));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.chartAxis, width: 1.4);
    if (_series.length > 1) {
      final p2 = _series
          .map((p) => Offset(
                chart.left + chart.width * (p.x / tMax),
                chart.bottom - chart.height * (p.y / nMax).clamp(0.0, 1.0),
              ))
          .toList();
      LabPaint.polyline(canvas, p2, color: AppColors.primary, width: 2.2);
    }
    if (_type == 1) {
      final ky = chart.bottom - chart.height * (_k / nMax).clamp(0.0, 1.0);
      LabPaint.dashed(canvas, Offset(chart.left, ky), Offset(chart.right, ky),
          color: AppColors.warning);
      LabPaint.label(canvas, 'K = ${Num.f(_k, digits: 0)}', Offset(chart.left + 6, ky - 8),
          color: AppColors.warning, size: 10, left: true);
    }
    LabPaint.readout(canvas, '当前数量', '${Num.f(_snapshotN, digits: 0)} 只',
        at: Offset(size.width * 0.04, size.height * 0.8), accent: AppColors.primary);
    LabPaint.readout(canvas, '增长类型', _type == 0 ? 'J 型' : 'S 型',
        at: Offset(size.width * 0.52, size.height * 0.8), accent: AppColors.biology);
  }

  double get _snapshotN {
    final t = _time;
    return _type == 0
        ? 10 * math.exp(0.4 * t)
        : (_k / (1 + 9 * math.exp(-0.5 * t)));
  }

  @override
  String get deviceLabel => '种群增长';
}

/// 生态系统组成与碳循环
class CarbonCycleModel extends SimModel {
  int _pool = 3;

  static const _pools = ['大气 CO2', '生产者', '消费者', '分解者'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'pool',
          label: '观察环节',
          min: 0,
          max: 3,
          value: 0,
          divisions: 4,
          optionLabels: _pools,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'pool') _pool = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {'pool': _pool.toDouble()},
        texts: {
          'formula': '光合作用固定 CO2，呼吸作用释放 CO2',
          'conclusion': '当前观察：${_pools[_pool]}',
          'law': '碳在生物群落与无机环境之间循环流动，物质循环而能量单向流动',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    final r = size.height * 0.28;
    // 四个节点
    final nodes = <Offset>[
      Offset(cx, cy - r),
      Offset(cx + r, cy),
      Offset(cx, cy + r),
      Offset(cx - r, cy),
    ];
    const colors = [AppColors.info, AppColors.biology, AppColors.chemistry, AppColors.warning];
    const names = ['大气 CO2', '生产者', '消费者', '分解者'];
    for (var i = 0; i < 4; i++) {
      final p = nodes[i];
      final sel = i == _pool;
      canvas.drawCircle(p, r * 0.34, Paint()..color = colors[i].withValues(alpha: 0.3));
      canvas.drawCircle(
        p,
        r * 0.34,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = sel ? 3 : 1.6,
      );
      LabPaint.label(canvas, names[i], p, color: AppColors.text, size: 12, center: true);
    }
    // 箭头
    for (var i = 0; i < 4; i++) {
      final a = nodes[i];
      final b = nodes[(i + 1) % 4];
      final dir = (b - a) / (b - a).distance;
      final start = a + dir * (r * 0.38);
      final end = b - dir * (r * 0.38);
      LabPaint.arrow(canvas, start, end, color: AppColors.textFaint, width: 1.6, head: 7);
    }
    LabPaint.readout(canvas, '物质循环', '循环往复',
        at: Offset(size.width * 0.05, size.height * 0.08), accent: AppColors.primary);
    LabPaint.readout(canvas, '能量流动', '单向递减',
        at: Offset(size.width * 0.52, size.height * 0.08), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '碳循环';
}

/// 酶的催化：探究温度、pH 对酶活性的影响
class EnzymeModel extends SimModel {
  double _temp = 20;
  double _ph = 7;
  double _t = 0;

  /// 相对酶活性（温度与 pH 的综合影响）
  double get _activity {
    final tempFactor = math.exp(-math.pow((_temp - 37) / 12, 2));
    final phFactor = math.exp(-math.pow((_ph - 6.5) / 1.6, 2));
    return tempFactor * phFactor;
  }

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'temp',
          label: '反应温度',
          min: 0,
          max: 80,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
        SimControl(
          key: 'ph',
          label: '溶液 pH',
          min: 2,
          max: 12,
          value: _ph,
          unit: '',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'temp') _temp = value;
    if (key == 'ph') _ph = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '加入淀粉酶',
          icon: Icons.science_rounded,
          primary: true,
          run: () => _t = 0,
        ),
      ];

  @override
  void step(double dt) {
    _t += math.min(dt, 0.05);
  }

  @override
  SimSnapshot get snapshot {
    final rate = _activity * 2;
    return SimSnapshot(
      numbers: {
        'activity': _activity,
        'rate': rate,
        'temp': _temp,
        'ph': _ph,
        'time': _t,
      },
      texts: {
        'formula': '酶活性在最适温度与最适 pH 下最高',
        'conclusion': '当前条件下酶活性为 ${Num.f(_activity * 100, digits: 0)}%',
        'law': '酶具有高效性、专一性，活性受温度和 pH 影响，过高会失活',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    // 试管中的淀粉糊
    final tube = Rect.fromLTWH(
        size.width * 0.16, size.height * 0.24, size.width * 0.22, size.height * 0.5);
    LabPaint.beaker(canvas, tube, fillRatio: 0.62, liquid: AppColors.chemistry);
    // 淀粉粒减少
    final grains = (18 * (1 - _activity * 0.85)).round().clamp(0, 18);
    for (var i = 0; i < grains; i++) {
      final ph = (i * 37 % 100) / 100;
      final pv = (i * 61 % 100) / 100;
      LabPaint.circle(canvas,
          Offset(tube.left + 14 + ph * (tube.width - 28),
              tube.bottom - 16 - pv * (tube.height * 0.5)),
          3.4, color: AppColors.warning.withValues(alpha: 0.85));
    }
    // 碘液颜色
    final color = Color.lerp(AppColors.info, AppColors.bgPanel, _activity)!
        .withValues(alpha: 0.6);
    canvas.drawRect(
      Rect.fromLTWH(tube.left + 4, tube.bottom - tube.height * 0.58, tube.width - 8,
          tube.height * 0.52),
      Paint()..color = color,
    );
    // 活性曲线
    final chart = Rect.fromLTWH(
        size.width * 0.48, size.height * 0.22, size.width * 0.44, size.height * 0.42);
    LabPaint.axes(canvas, chart, xLabel: '温度 / °C', yLabel: '活性');
    final pts = <Offset>[];
    for (var i = 0; i <= 40; i++) {
      final tt = 80 * i / 40;
      final f = math.exp(-math.pow((tt - 37) / 12, 2));
      pts.add(Offset(
        chart.left + chart.width * (i / 40),
        chart.bottom - chart.height * f,
      ));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2);
    final mx = chart.left + chart.width * (_temp / 80);
    LabPaint.line(canvas, Offset(mx, chart.top), Offset(mx, chart.bottom),
        color: AppColors.warning, width: 1.4);
    LabPaint.readout(canvas, '酶活性', '${Num.f(_activity * 100, digits: 0)}%',
        at: Offset(size.width * 0.5, size.height * 0.72), accent: AppColors.primary);
    LabPaint.readout(canvas, '温度 / pH', '${Num.f(_temp, digits: 0)} °C / ${Num.f(_ph, digits: 1)}',
        at: Offset(size.width * 0.5, size.height * 0.86), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '酶的催化';
}
