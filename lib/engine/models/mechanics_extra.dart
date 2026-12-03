import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 液体压强：探究 p = ρgh
class PressureModel extends SimModel {
  double _h = 0.3;
  double _rho = 1000;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'h',
          label: '液体深度 h',
          min: 0.05,
          max: 2.0,
          value: _h,
          unit: 'm',
          step: 0.05,
        ),
        SimControl(
          key: 'rho',
          label: '液体密度 ρ',
          min: 600,
          max: 13600,
          value: _rho,
          unit: 'kg/m³',
          step: 100,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'h') _h = value;
    if (key == 'rho') _rho = value;
  }

  double get _p => _rho * 9.8 * _h;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'pressure': _p,
          'depth': _h,
          'density': _rho,
          'force': _p * 0.01,
        },
        texts: {
          'formula': 'p = ρgh',
          'conclusion': '深度 ${Num.f(_h, digits: 2)} m 处水的压强为 '
              '${Num.f(_p, digits: 0)} Pa',
          'law': '液体内部向各个方向的压强相等，深度越深压强越大',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final tank = Rect.fromLTWH(
        size.width * 0.24, size.height * 0.16, size.width * 0.34, size.height * 0.66);
    // 液面高度与深度 h 对应：容器满高代表 2 m
    final fill = (_h / 2.0).clamp(0.03, 1.0);
    LabPaint.beaker(canvas, tank, fillRatio: fill, liquid: AppColors.info);
    // 水面与容器底
    final topY = tank.bottom - tank.height * fill;
    final botY = tank.bottom;
    LabPaint.dashed(canvas, Offset(tank.left - 8, topY), Offset(tank.right + 8, topY),
        color: AppColors.warning);
    LabPaint.dashed(canvas, Offset(tank.left - 8, botY), Offset(tank.right + 8, botY),
        color: AppColors.warning);
    // 深度标尺：画在容器内左侧，避免与壁面压强箭头重叠
    final dimX = tank.left + 13;
    LabPaint.line(canvas, Offset(dimX, topY), Offset(dimX, botY),
        color: AppColors.warning, width: 1.6);
    for (final y in [topY, botY]) {
      LabPaint.line(canvas, Offset(dimX - 5, y), Offset(dimX + 5, y),
          color: AppColors.warning, width: 1.6);
    }
    LabPaint.label(canvas, '深度 h', Offset(dimX + 9, (topY + botY) / 2),
        color: AppColors.warning, size: 11, left: true);
    // 壁面压强箭头
    final strength = (_p / 20000).clamp(0.05, 1.0);
    final len = 14 + strength * 12;
    for (var i = 0; i < 4; i++) {
      final y = topY + (botY - topY) * (i + 1) / 5;
      LabPaint.arrow(canvas, Offset(tank.left - 2, y), Offset(tank.left - 2 - len, y),
          color: AppColors.danger.withValues(alpha: 0.35 + strength * 0.5),
          width: 1.8);
      LabPaint.arrow(canvas, Offset(tank.right + 2, y), Offset(tank.right + 2 + len, y),
          color: AppColors.danger.withValues(alpha: 0.35 + strength * 0.5),
          width: 1.8);
    }
    LabPaint.readout(canvas, '液体压强 p', '${Num.f(_p, digits: 0)} Pa',
        at: Offset(size.width * 0.04, size.height * 0.08), accent: AppColors.danger);
    LabPaint.readout(canvas, '深度 h', '${Num.f(_h, digits: 2)} m',
        at: Offset(size.width * 0.64, size.height * 0.08), accent: AppColors.warning);
    LabPaint.readout(canvas, '密度 ρ', '${Num.f(_rho, digits: 0)} kg/m³',
        at: Offset(size.width * 0.64, size.height * 0.24), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '液体压强';
}

/// 滑动摩擦力：探究 f = μN
class FrictionModel extends SimModel {
  double _n = 10;
  double _mu = 0.25;
  bool _moving = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'n',
          label: '压力 N',
          min: 5,
          max: 100,
          value: _n,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'mu',
          label: '动摩擦因数 μ',
          min: 0,
          max: 0.8,
          value: _mu,
          step: 0.01,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'n') _n = value;
    if (key == 'mu') _mu = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _moving ? '停止拉动' : '水平拉动木块',
          icon: Icons.play_arrow_rounded,
          primary: true,
          run: () => _moving = !_moving,
        ),
      ];

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'friction': _mu * _n,
          'normal': _n,
          'mu': _mu,
        },
        texts: {
          'formula': 'f = μN',
          'conclusion': _moving
              ? '木块匀速滑动时拉力等于摩擦力 ${Num.f(_mu * _n, digits: 1)} N'
              : '木块还没被拉动',
          'law': '滑动摩擦力的大小与压力成正比，与接触面粗糙程度有关',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final floorY = size.height * 0.68;
    LabPaint.line(canvas, Offset(size.width * 0.06, floorY), Offset(size.width * 0.62, floorY),
        color: AppColors.chartAxis, width: 2);
    // 粗糙面纹理
    for (var i = 0; i < 24; i++) {
      final x = size.width * 0.07 + i * (size.width * 0.54 / 24);
      LabPaint.line(canvas, Offset(x, floorY), Offset(x + 5, floorY + 6),
          color: AppColors.textFaint, width: 1);
    }
    final bx = size.width * 0.3 + (_moving ? 12 : 0);
    final bw = 66.0;
    final bh = 40.0;
    LabPaint.rect(canvas, Rect.fromLTWH(bx - bw / 2, floorY - bh, bw, bh),
        Paint()..color = AppColors.chemistry.withValues(alpha: 0.85));
    // 压力
    LabPaint.arrow(canvas, Offset(bx, floorY - bh - 30), Offset(bx, floorY - bh),
        color: AppColors.info, width: 2.4);
    LabPaint.label(canvas, 'N=${Num.f(_n, digits: 0)}N', Offset(bx + 6, floorY - bh - 24),
        color: AppColors.info, size: 11, left: true);
    // 摩擦力
    final f = _mu * _n;
    final flen = (f / 100 * 60).clamp(8.0, 70.0);
    LabPaint.arrow(canvas, Offset(bx - bw / 2 + 6, floorY - bh / 2),
        Offset(bx - bw / 2 + 6 - flen, floorY - bh / 2),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, 'f=${Num.f(f, digits: 1)}N', Offset(bx - bw / 2 - flen - 6, floorY - bh / 2),
        color: AppColors.danger, size: 11, right: true);
    // 拉力
    if (_moving) {
      LabPaint.arrow(canvas, Offset(bx + bw / 2 - 6, floorY - bh / 2),
          Offset(bx + bw / 2 - 6 + flen, floorY - bh / 2),
          color: AppColors.primary, width: 2.4);
      LabPaint.label(canvas, 'F拉', Offset(bx + bw / 2 + flen - 4, floorY - bh / 2),
          color: AppColors.primary, size: 11, left: true);
    }
    LabPaint.readout(canvas, '摩擦力 f', '${Num.f(f, digits: 2)} N',
        at: Offset(size.width * 0.66, size.height * 0.08), accent: AppColors.danger);
    LabPaint.readout(canvas, '动摩擦因数', Num.f(_mu, digits: 2),
        at: Offset(size.width * 0.66, size.height * 0.24), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '滑动摩擦力';
}

/// 斜面：功与机械效率
class InclineModel extends SimModel {
  double _g = 10;
  double _h = 0.4;
  double _l = 1.0;
  double _mu = 0.05;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'h',
          label: '斜面高度 h',
          min: 0.1,
          max: 1.5,
          value: _h,
          unit: 'm',
          step: 0.05,
        ),
        SimControl(
          key: 'l',
          label: '斜面长度 s',
          min: 0.3,
          max: 3.0,
          value: _l,
          unit: 'm',
          step: 0.05,
        ),
        SimControl(
          key: 'g',
          label: '物重 G',
          min: 5,
          max: 100,
          value: _g,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'mu',
          label: '动摩擦因数 μ',
          min: 0,
          max: 0.6,
          value: _mu,
          step: 0.01,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'h':
        _h = value;
      case 'l':
        _l = value;
      case 'g':
        _g = value;
      case 'mu':
        _mu = value;
    }
  }

  double get _sin => (_h / _l).clamp(0.0, 1.0);

  double get _cos => math.sqrt(math.max(0.0, 1 - _sin * _sin));

  /// 沿斜面向上的拉力
  double get _pull => _g * _sin + _mu * _g * _cos;

  double get _efficiency => (_g * _h) / (_pull * _l);

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'pull': _pull,
          'useful': _g * _h,
          'total': _pull * _l,
          'efficiency': _efficiency * 100,
          'angle': math.asin(_sin) * 180 / math.pi,
          'mu': _mu,
          'h': _h,
          'l': _l,
          'g': _g,
        },
        texts: {
          'formula': 'W有用 = Gh，W总 = Fs，η = W有用/W总',
          'conclusion': '拉力 ${Num.f(_pull, digits: 1)} N，机械效率 '
              '${Num.f(_efficiency * 100, digits: 1)}%',
          'law': '斜面越光滑越省力，机械效率总是小于 1',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseX = size.width * 0.16;
    final baseY = size.height * 0.78;
    final scale = size.height * 0.5 / 1.6;
    final topX = baseX + _l * scale;
    final topY = baseY - _h * scale;
    // 斜面
    LabPaint.line(canvas, Offset(baseX, baseY), Offset(topX, topY),
        color: AppColors.chartAxis, width: 4);
    LabPaint.line(canvas, Offset(baseX, baseY), Offset(topX, baseY),
        color: AppColors.chartAxis, width: 1.6);
    // 物块
    final t = 0.55;
    final bx = baseX + (topX - baseX) * t;
    final by = baseY + (topY - baseY) * t;
    LabPaint.rect(canvas, Rect.fromLTWH(bx - 14, by - 26, 28, 22),
        Paint()..color = AppColors.chemistry.withValues(alpha: 0.9));
    // 拉力方向
    final dir = Offset((topX - baseX), (topY - baseY));
    final len = dir.distance;
    final u = dir / len;
    LabPaint.arrow(canvas, Offset(bx, by - 18), Offset(bx + u.dx * 44, by - 18 + u.dy * 44),
        color: AppColors.primary, width: 2.4);
    LabPaint.label(canvas, 'F=${Num.f(_pull, digits: 1)}N', Offset(bx + u.dx * 50, by - 18 + u.dy * 50),
        color: AppColors.primary, size: 11, left: true);
    // 标注
    LabPaint.label(canvas, 'h = ${Num.f(_h, digits: 2)} m', Offset(baseX - 8, (baseY + topY) / 2),
        color: AppColors.warning, size: 11, right: true);
    LabPaint.label(canvas, 's = ${Num.f(_l, digits: 2)} m', Offset((baseX + topX) / 2, baseY + 18),
        color: AppColors.info, size: 11, center: true);
    LabPaint.readout(canvas, '有用功', '${Num.f(_g * _h, digits: 1)} J',
        at: Offset(size.width * 0.66, size.height * 0.1), accent: AppColors.success);
    LabPaint.readout(canvas, '总功', '${Num.f(_pull * _l, digits: 1)} J',
        at: Offset(size.width * 0.66, size.height * 0.26), accent: AppColors.warning);
    LabPaint.readout(canvas, '机械效率 η', '${Num.f(_efficiency * 100, digits: 1)}%',
        at: Offset(size.width * 0.66, size.height * 0.42), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '斜面与机械效率';
}

/// 追及相遇问题：两车在同一直线上运动
class ChaseModel extends SimModel {
  double _v1 = 20;
  double _v2 = 15;
  double _gap = 50;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v1',
          label: '前车速度 v₁',
          min: 0,
          max: 40,
          value: _v1,
          unit: 'm/s',
          step: 1,
        ),
        SimControl(
          key: 'v2',
          label: '后车速度 v₂',
          min: 0,
          max: 40,
          value: _v2,
          unit: 'm/s',
          step: 1,
        ),
        SimControl(
          key: 'gap',
          label: '初始距离 Δx',
          min: 20,
          max: 300,
          value: _gap,
          unit: 'm',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'v1':
        _v1 = value;
      case 'v2':
        _v2 = value;
      case 'gap':
        _gap = value;
    }
  }

  bool get _catches => _v2 > _v1;

  double get _time => _catches ? _gap / (_v2 - _v1) : 0;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'time': _time,
          'distance': _time * _v2,
          'v1': _v1,
          'v2': _v2,
          'gap': _gap,
        },
        texts: {
          'formula': 'Δx = (v₂ − v₁)t',
          'conclusion': _catches
              ? '后车追上前车需要 ${Num.f(_time, digits: 1)} s'
              : '后车速度不大于前车，永远追不上',
          'law': '追及问题中相对速度为两者速度之差',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.56;
    LabPaint.line(canvas, Offset(size.width * 0.05, y), Offset(size.width * 0.95, y),
        color: AppColors.chartAxis, width: 2);
    final scale = size.width * 0.8 / 500;
    // 前车
    final x1 = size.width * 0.12;
    LabPaint.rect(canvas, Rect.fromLTWH(x1 - 18, y - 26, 36, 20),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, 'v₁=${Num.f(_v1, digits: 0)} m/s', Offset(x1, y - 38),
        color: AppColors.info, size: 11, center: true);
    // 后车
    final x2 = x1 - _gap * scale;
    LabPaint.rect(canvas, Rect.fromLTWH(x2 - 18, y + 8, 36, 20),
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, 'v₂=${Num.f(_v2, digits: 0)} m/s', Offset(x2, y + 38),
        color: AppColors.warning, size: 11, center: true);
    // 距离标注
    LabPaint.dashed(canvas, Offset(x2, y + 4), Offset(x1, y + 4), color: AppColors.textFaint);
    LabPaint.label(canvas, 'Δx = ${Num.f(_gap, digits: 0)} m', Offset((x1 + x2) / 2, y - 8),
        color: AppColors.textDim, size: 11, center: true);
    // 速度箭头
    LabPaint.arrow(canvas, Offset(x1, y - 12), Offset(x1 + _v1 * 2.4, y - 12),
        color: AppColors.info, width: 2);
    LabPaint.arrow(canvas, Offset(x2, y + 22), Offset(x2 + _v2 * 2.4, y + 22),
        color: AppColors.warning, width: 2);
    LabPaint.readout(canvas, '追上所需时间', _catches ? '${Num.f(_time, digits: 1)} s' : '追不上',
        at: Offset(size.width * 0.05, size.height * 0.08), accent: AppColors.primary);
    LabPaint.readout(canvas, '相对速度', '${Num.f((_v2 - _v1).abs(), digits: 1)} m/s',
        at: Offset(size.width * 0.52, size.height * 0.08), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '追及相遇';
}

/// 匀变速直线运动：v-t 图像与位移
class UniformMotionModel extends SimModel {
  double _v0 = 0;
  double _a = 1;
  double _t = 0;
  final List<SeriesPoint> _series = [];
  bool _running = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v0',
          label: '初速度 v0',
          min: 0,
          max: 30,
          value: _v0,
          unit: 'm/s',
          step: 1,
        ),
        SimControl(
          key: 'a',
          label: '加速度 a',
          min: 0,
          max: 10,
          value: _a,
          unit: 'm/s²',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'v0':
        _v0 = value;
      case 'a':
        _a = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _running ? '暂停' : '开始运动',
          icon: _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
          primary: true,
          run: () {
            _running = !_running;
            if (_running) {
              _t = 0;
              _series.clear();
            }
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_running) return;
    final h = math.min(dt, 0.05);
    _t += h;
    SimModel.pushCapped(_series, SeriesPoint(_t, _v0 + _a * _t));
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'v': _v0 + _a * _t,
          'x': _v0 * _t + 0.5 * _a * _t * _t,
          'time': _t,
          'a': _a,
          'v0': _v0,
        },
        texts: {
          'formula': 'v = v0 + at，x = v0t + ½at²',
          'conclusion': 't = ${Num.f(_t, digits: 1)} s 时，速度 '
              '${Num.f(_v0 + _a * _t, digits: 1)} m/s，位移 '
              '${Num.f(_v0 * _t + 0.5 * _a * _t * _t, digits: 1)} m',
          'law': 'v-t 图像的斜率表示加速度，图像与时间轴围成的面积表示位移',
        },
        series: _series,
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.18, size.width * 0.76, size.height * 0.56);
    LabPaint.axes(canvas, chart, xLabel: 't / s', yLabel: 'v / (m/s)');
    // 理论直线
    final tMax = 10.0;
    final vMax = 30.0;
    final pts = <Offset>[];
    for (var i = 0; i <= 40; i++) {
      final t = tMax * i / 40;
      pts.add(Offset(
        chart.left + chart.width * (t / tMax),
        chart.bottom - chart.height * ((_v0 + _a * t) / vMax).clamp(0.0, 1.0),
      ));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.chartAxis, width: 1.4);
    // 实测点
    if (_series.length > 1) {
      final p2 = _series
          .map((p) => Offset(
                chart.left + chart.width * (p.x / tMax),
                chart.bottom - chart.height * (p.y / vMax).clamp(0.0, 1.0),
              ))
          .toList();
      LabPaint.polyline(canvas, p2, color: AppColors.primary, width: 2.2);
    }
    LabPaint.readout(canvas, '速度 v', '${Num.f(_v0 + _a * _t, digits: 1)} m/s',
        at: Offset(size.width * 0.04, size.height * 0.04), accent: AppColors.primary);
    LabPaint.readout(canvas, '位移 x',
        '${Num.f(_v0 * _t + 0.5 * _a * _t * _t, digits: 1)} m',
        at: Offset(size.width * 0.04, size.height * 0.78), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '匀变速直线运动';
}
