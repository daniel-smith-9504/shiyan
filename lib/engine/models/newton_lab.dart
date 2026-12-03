import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 探究加速度与力、质量的关系（牛顿第二定律）
///
/// 小车在水平导轨上运动，通过弹簧测力计示数表示合外力，
/// 通过光电门测得加速度。控制变量法：先固定质量改变力，
/// 再固定力改变质量。
class NewtonForceModel extends SimModel {
  double _m = 1.0;
  double _force = 2.0;
  double _v = 0;
  double _t = 0;
  double _s = 0;
  final List<SeriesPoint> _vt = [];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm',
          label: '小车质量 m',
          min: 0.5,
          max: 3,
          value: 1,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'f',
          label: '拉力 F',
          min: 0.5,
          max: 6,
          value: 2,
          unit: 'N',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'm') _m = value;
    if (key == 'f') _force = value;
    reset();
  }

  @override
  void reset() {
    _v = 0;
    _t = 0;
    _s = 0;
    _vt.clear();
  }

  /// 加速度 a = F / m
  double get _a => _force / _m;

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '松开小车',
          icon: Icons.play_arrow,
          primary: true,
          run: () {
            _v = 0;
            _t = 0;
            _s = 0;
            _vt.clear();
          },
        ),
        SimAction(label: '复位', icon: Icons.restart_alt, run: reset),
      ];

  @override
  void step(double dt) {
    _t += dt;
    _v += _a * dt;
    _s += _v * dt;
    SimModel.pushCapped(_vt, SeriesPoint(_t, _v));
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'a': _a,
          'v': _v,
          's': _s,
          't': _t,
          'mass': _m,
          'force': _force,
        },
        texts: {
          'law': 'F = ma ⇒ a = F/m = ${Num.f(_a, digits: 2)} m/s²',
          'note': '质量一定时加速度与合外力成正比；合外力一定时加速度与质量成反比',
          'conclusion': _a > 0
              ? '合外力 ${Num.f(_force, digits: 1)} N 推动 ${Num.f(_m, digits: 1)} kg 的小车，加速度 ${Num.f(_a, digits: 2)} m/s²'
              : '小车静止',
        },
        series: _vt,
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final groundY = size.height * 0.78;
    final carX = size.width * 0.14 + (_s / 30).clamp(0, 1) * size.width * 0.56;

    // 导轨
    LabPaint.line(canvas, Offset(size.width * 0.06, groundY),
        Offset(size.width * 0.94, groundY),
        color: AppColors.chartAxis, width: 3);

    // 小车
    LabPaint.rect(canvas, Rect.fromLTWH(carX, groundY - 28, 52, 22),
        Paint()..color = AppColors.physics, radius: 4);
    LabPaint.label(canvas, 'm = ${Num.f(_m, digits: 1)} kg',
        Offset(carX + 26, groundY - 17),
        color: AppColors.bg, size: 11, weight: FontWeight.w700, center: true);
    LabPaint.circle(canvas, Offset(carX + 13, groundY), 7,
        color: AppColors.textDim, width: 2);
    LabPaint.circle(canvas, Offset(carX + 39, groundY), 7,
        color: AppColors.textDim, width: 2);

    // 弹簧测力计与拉力
    final spX = carX - 62;
    LabPaint.rect(canvas, Rect.fromLTWH(spX, groundY - 48, 58, 20),
        Paint()..color = AppColors.bgElevated, radius: 3);
    LabPaint.label(canvas, '${Num.f(_force, digits: 1)} N',
        Offset(spX + 29, groundY - 38),
        color: AppColors.info, size: 12, weight: FontWeight.w600, center: true);
    LabPaint.arrow(canvas, Offset(carX, groundY - 38),
        Offset(carX + _force * 10, groundY - 38),
        color: AppColors.danger, width: 2.6);

    // 光电门
    final gateX = size.width * 0.86;
    LabPaint.line(canvas, Offset(gateX, groundY - 40), Offset(gateX, groundY),
        color: AppColors.info, width: 2);
    LabPaint.label(canvas, '光电门', Offset(gateX, groundY - 48),
        color: AppColors.info, size: 10, center: true);

    LabPaint.readoutRow(
      canvas,
      [
        ('加速度 a', '${Num.f(_a, digits: 2)} m/s²'),
        ('速度 v', '${Num.f(_v, digits: 2)} m/s'),
        ('时间 t', '${Num.f(_t, digits: 2)} s'),
        ('位移 s', '${Num.f(_s, digits: 2)} m'),
      ],
      area: Rect.fromLTWH(size.width * 0.06, size.height * 0.08, size.width * 0.88, 44),
      accent: AppColors.physics,
    );

    LabPaint.chart(
      canvas,
      Rect.fromLTWH(
          size.width * 0.08, size.height * 0.68, size.width * 0.48, size.height * 0.24),
      _vt,
      color: AppColors.physics,
      xLabel: 't/s',
      yLabel: 'v/(m/s)',
    );

    // F-m 图：同一坐标系下展示 F 与 m 的反比关系
    final chartX = size.width * 0.62;
    final chartY = size.height * 0.68;
    final chartW = size.width * 0.32;
    final chartH = size.height * 0.24;
    LabPaint.gridIn(canvas, Rect.fromLTWH(chartX, chartY, chartW, chartH));
    LabPaint.axes(canvas, Rect.fromLTWH(chartX, chartY, chartW, chartH),
        xLabel: 'F/N', yLabel: 'a');
    // a = F/m 曲线（当前质量下）
    final pts = <Offset>[];
    for (var i = 0; i <= 20; i++) {
      final f = 6.0 * i / 20;
      if (f <= 0.01) continue;
      final a = f / _m;
      final px = chartX + f / 6 * chartW;
      final py = chartY + chartH - (a / 6).clamp(0, 1) * chartH;
      pts.add(Offset(px, py));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.success, width: 2);
    LabPaint.label(canvas, 'a–F 图像（m = ${Num.f(_m, digits: 1)} kg）',
        Offset(chartX + chartW / 2, chartY + chartH + 16),
        color: AppColors.textDim, size: 10, center: true);
  }

  @override
  String get deviceLabel => '气垫导轨';
}

/// 探究功与速度变化的关系（功与能）
///
/// 小车受恒力做功，通过位移与速度的关系验证「功是改变动能的量」。
class WorkEnergyModel extends SimModel {
  double _m = 1.0;
  double _f = 5.0;

  /// 小车已经走过的位移
  double _s = 0;

  /// 目标位移（由控件设定，小车走到该位置即停止）
  double _target = 3.0;
  double _v = 0;
  final List<SeriesPoint> _sv = [];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm',
          label: '小车质量 m',
          min: 0.5,
          max: 3,
          value: 1,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'f',
          label: '恒力 F',
          min: 1,
          max: 10,
          value: 5,
          unit: 'N',
          step: 0.5,
        ),
        SimControl(
          key: 's',
          label: '位移 s',
          min: 0.5,
          max: 10,
          value: 3,
          unit: 'm',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'm') _m = value;
    if (key == 'f') _f = value;
    if (key == 's') _target = value;
    reset();
  }

  @override
  void reset() {
    _s = 0;
    _v = 0;
    _sv.clear();
  }

  /// 功 W = Fs（按已走过的位移计算）
  double get _work => _f * _s;

  /// 加速度 a = F/m
  double get _a => _f / _m;

  /// 若走到目标位移时的末速度 v = √(2Fs/m)
  double get _vEnd => math.sqrt(2 * _f * _target / _m);

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '推小车',
          icon: Icons.play_arrow,
          primary: true,
          run: () {
            _s = 0;
            _v = 0;
            _sv.clear();
          },
        ),
        SimAction(label: '复位', icon: Icons.restart_alt, run: reset),
      ];

  @override
  void step(double dt) {
    if (_s >= _target) return;
    // 恒力作用下的匀加速直线运动：a = F/m
    _v += _a * dt;
    _s += _v * dt;
    if (_s > _target) {
      _s = _target;
      _v = _vEnd;
    }
    SimModel.pushCapped(_sv, SeriesPoint(_s, _v));
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'work': _work,
          'v': _v,
          'vEnd': _vEnd,
          'a': _a,
          'mass': _m,
          'force': _f,
          'displacement': _s,
          'target': _target,
        },
        texts: {
          'law': 'W = Fs = ${Num.f(_work, digits: 1)} J；Ek = ½mv² = ${Num.f(0.5 * _m * _v * _v, digits: 1)} J',
          'note': '合外力对物体所做的功等于物体动能的变化量',
          'conclusion': '位移越大，做的功越多，小车的动能越大',
        },
        series: _sv,
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final groundY = size.height * 0.72;
    final carX = size.width * 0.12 + (_s / 10).clamp(0, 1) * size.width * 0.5;

    LabPaint.line(canvas, Offset(size.width * 0.06, groundY),
        Offset(size.width * 0.94, groundY),
        color: AppColors.chartAxis, width: 3);

    LabPaint.rect(canvas, Rect.fromLTWH(carX, groundY - 26, 48, 20),
        Paint()..color = AppColors.physics, radius: 4);
    LabPaint.circle(canvas, Offset(carX + 12, groundY), 6,
        color: AppColors.textDim, width: 2);
    LabPaint.circle(canvas, Offset(carX + 36, groundY), 6,
        color: AppColors.textDim, width: 2);

    LabPaint.arrow(canvas, Offset(carX, groundY - 36),
        Offset(carX + _f * 7, groundY - 36),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, 'F = ${Num.f(_f, digits: 1)} N',
        Offset(carX + 22, groundY - 50),
        color: AppColors.danger, size: 11, center: true);

    // 橡皮筋做的功示意
    LabPaint.label(canvas, '位移 s = ${Num.f(_s, digits: 1)} m',
        Offset(carX + 24, groundY + 22),
        color: AppColors.textDim, size: 11, center: true);

    LabPaint.readoutRow(
      canvas,
      [
        ('做功 W', '${Num.f(_work, digits: 1)} J'),
        ('末速度 v', '${Num.f(_v, digits: 2)} m/s'),
        ('动能 Ek', '${Num.f(0.5 * _m * _v * _v, digits: 1)} J'),
      ],
      area: Rect.fromLTWH(size.width * 0.06, size.height * 0.08, size.width * 0.88, 44),
      accent: AppColors.physics,
    );

    LabPaint.chart(
      canvas,
      Rect.fromLTWH(
          size.width * 0.08, size.height * 0.7, size.width * 0.5, size.height * 0.22),
      _sv,
      color: AppColors.success,
      xLabel: 's/m',
      yLabel: 'v/(m/s)',
    );

    // W-Ek 对比柱
    final barX = size.width * 0.66;
    final barY = size.height * 0.7;
    final barW = size.width * 0.3;
    final barH = size.height * 0.22;
    LabPaint.gridIn(canvas, Rect.fromLTWH(barX, barY, barW, barH));
    LabPaint.axes(canvas, Rect.fromLTWH(barX, barY, barW, barH),
        xLabel: '功 / 动能', yLabel: 'J');
    final maxV = math.max(_work, 0.5 * _m * _v * _v);
    if (maxV > 0) {
      final wH = barH * (_work / maxV).clamp(0, 1);
      LabPaint.rect(canvas, Rect.fromLTWH(barX + barW * 0.2, barY + barH - wH, barW * 0.2, wH),
          Paint()..color = AppColors.danger);
      final eH = barH * (0.5 * _m * _v * _v / maxV).clamp(0, 1);
      LabPaint.rect(canvas, Rect.fromLTWH(barX + barW * 0.58, barY + barH - eH, barW * 0.2, eH),
          Paint()..color = AppColors.success);
    }
    LabPaint.label(canvas, 'W 与 Ek 对比', Offset(barX + barW / 2, barY + barH + 16),
        color: AppColors.textDim, size: 10, center: true);
  }

  @override
  String get deviceLabel => '小车-橡皮筋';
}
