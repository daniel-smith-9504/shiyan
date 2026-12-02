import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 比热容实验：加热相同质量的水与食用油，比较升温快慢
class SpecificHeatModel extends SimModel {
  String _substance = 'water';
  double _mass = 200;
  double _power = 800;
  double _temp = 20;
  double _t = 0;
  final List<SeriesPoint> _series = [];
  bool _heating = false;

  double get _c => _substance == 'water' ? 4200.0 : 1800.0;

  String get _liquidName => _substance == 'water' ? '水' : '食用油';

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'substance',
          label: '液体种类',
          min: 0,
          max: 1,
          value: _substance == 'water' ? 0 : 1,
          divisions: 2,
          optionLabels: const ['水', '食用油'],
          step: 1,
        ),
        SimControl(
          key: 'mass',
          label: '液体质量 m',
          min: 50,
          max: 500,
          value: _mass,
          unit: 'g',
          step: 10,
        ),
        SimControl(
          key: 'power',
          label: '加热功率 P',
          min: 200,
          max: 2000,
          value: _power,
          unit: 'W',
          step: 50,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'substance':
        _substance = value.round() == 0 ? 'water' : 'oil';
        _resetRun();
      case 'mass':
        _mass = value;
        _resetRun();
      case 'power':
        _power = value;
    }
  }

  void _resetRun() {
    _temp = 20;
    _t = 0;
    _series.clear();
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _heating ? '停止加热' : '开始加热',
          icon: _heating ? Icons.pause_rounded : Icons.local_fire_department_rounded,
          primary: true,
          run: () {
            if (_heating) {
              _heating = false;
            } else {
              _heating = true;
              _temp = 20;
              _t = 0;
              _series.clear();
            }
          },
        ),
        SimAction(
          label: '复位',
          icon: Icons.refresh_rounded,
          run: _resetRun,
        ),
      ];

  @override
  void step(double dt) {
    if (!_heating) return;
    final h = math.min(dt, 0.05);
    _t += h;
    // Q = cmΔT → ΔT = Pt/(cm)
    _temp += _power * h / (_c * _mass / 1000);
    SimModel.pushCapped(_series, SeriesPoint(_t, _temp));
  }

  @override
  SimSnapshot get snapshot {
    final tTo60 = (_c * _mass / 1000) * (60 - _temp) / _power;
    return SimSnapshot(
      numbers: {
        'temp': _temp,
        'time': _t,
        'c': _c,
        'mass': _mass,
        'power': _power,
        'timeTo60': tTo60,
      },
      texts: {
        'formula': 'Q = cmΔt，Δt = Q/(cm)',
        'conclusion': _heating
            ? '$_liquidName 已升温到 ${Num.f(_temp, digits: 1)} °C，继续加热观察'
            : '$_liquidName 升温到 60 °C 需要 ${Num.f(tTo60, digits: 1)} s（按当前条件）',
        'law': '相同质量、吸收相同热量时，比热容小的物质升温快',
      },
      series: _series,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final color = _substance == 'water' ? AppColors.info : AppColors.warning;
    // 烧杯
    final beaker = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.2, size.width * 0.2, size.height * 0.5);
    final fill = ((_temp - 20) / 60).clamp(0.0, 1.0);
    LabPaint.beaker(canvas, beaker, fillRatio: 0.2 + fill * 0.6, liquid: color);
    LabPaint.label(canvas, _liquidName, beaker.center + const Offset(0, 40),
        color: color, size: 13, center: true, weight: FontWeight.w600);
    // 温度计
    final tx = beaker.right + 30;
    LabPaint.line(canvas, Offset(tx, beaker.top - 18), Offset(tx, beaker.bottom),
        color: AppColors.textDim, width: 3);
    final mercuryTop = beaker.bottom - ((_temp - 10) / 90).clamp(0.0, 1.0) * (beaker.height + 18);
    LabPaint.line(canvas, Offset(tx, mercuryTop), Offset(tx, beaker.bottom),
        color: AppColors.danger, width: 3);
    LabPaint.circle(canvas, Offset(tx, beaker.bottom), 5,
        color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '${Num.f(_temp, digits: 1)} °C', Offset(tx + 10, mercuryTop),
        color: AppColors.text, size: 12, left: true);
    // 温度曲线
    final chart = Rect.fromLTWH(
        size.width * 0.46, size.height * 0.2, size.width * 0.44, size.height * 0.44);
    LabPaint.axes(canvas, chart, xLabel: 't / s', yLabel: 'T / °C');
    if (_series.length > 1) {
      final tMax = math.max(1.0, _series.last.x);
      final pts = _series
          .map((p) => Offset(
                chart.left + chart.width * (p.x / tMax),
                chart.bottom - chart.height * ((p.y - 20) / 60).clamp(0.0, 1.0),
              ))
          .toList();
      LabPaint.polyline(canvas, pts, color: color, width: 2);
    }
    LabPaint.readout(canvas, '比热容 c', '${Num.f(_c / 1000, digits: 2)} kJ/(kg·°C)',
        at: Offset(size.width * 0.03, size.height * 0.78), accent: color);
    LabPaint.readout(canvas, '加热时间', '${Num.f(_t, digits: 1)} s',
        at: Offset(size.width * 0.3, size.height * 0.78), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '比热容测定';
}

/// 晶体熔化与凝固（海波）
class MeltingModel extends SimModel {
  double _temp = 48;
  double _t = 0;
  bool _heating = true;
  double _heat = 0;
  double _mass = 100;
  final double _latent = 270000;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '晶体质量 m',
          min: 50,
          max: 300,
          value: _mass,
          unit: 'g',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'mass') {
      _mass = value;
      _reset();
    }
  }

  void _reset() {
    _temp = 48;
    _t = 0;
    _heat = 0;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _heating ? '停止加热' : '继续加热',
          icon: _heating ? Icons.pause_rounded : Icons.local_fire_department_rounded,
          primary: true,
          run: () => _heating = !_heating,
        ),
        SimAction(label: '复位', icon: Icons.refresh_rounded, run: _reset),
      ];

  @override
  void step(double dt) {
    final h = math.min(dt, 0.05);
    _t += h;
    if (_heating) {
      const power = 1000.0;
      _heat += power * h;
      if (_temp < 48.3) {
        _temp += power * h / (_mass / 1000 * 2000) * 2;
      } else if (_temp < 48.4) {
        _temp = 48.4;
      } else {
        // 熔化阶段：潜热吸收
        final need = _latent * _mass / 1000;
        if (_heat < need) {
          _temp = 48.4;
        } else {
          _temp = 48.4 + (_heat - need) / (_mass / 1000 * 2000) * 2;
        }
      }
    }
  }

  @override
  SimSnapshot get snapshot {
    final melting = _temp <= 48.5;
    return SimSnapshot(
      numbers: {'temp': _temp, 'time': _t, 'heat': _heat},
      texts: {
        'formula': 'Q吸 = cmΔt + mL',
        'conclusion': melting
            ? '晶体正在熔化，温度保持在熔点 48 °C 不变'
            : '晶体已完全熔化，温度开始上升',
        'law': '晶体熔化过程中继续吸热但温度不变，吸收的热量用于破坏晶体结构',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final beaker = Rect.fromLTWH(
        size.width * 0.1, size.height * 0.25, size.width * 0.26, size.height * 0.42);
    LabPaint.beaker(canvas, beaker,
        fillRatio: _temp > 48.4 ? 0.6 : 0.35,
        liquid: _temp > 48.4 ? AppColors.warning : AppColors.info);
    LabPaint.label(canvas, '海波（硫代硫酸钠）', beaker.center + const Offset(0, 38),
        color: AppColors.textDim, size: 12, center: true);
    // 温度计
    final tx = beaker.right + 24;
    LabPaint.line(canvas, Offset(tx, beaker.top - 14), Offset(tx, beaker.bottom),
        color: AppColors.textDim, width: 3);
    final top = beaker.bottom - ((_temp - 40) / 20).clamp(0.0, 1.0) * (beaker.height + 14);
    LabPaint.line(canvas, Offset(tx, top), Offset(tx, beaker.bottom),
        color: AppColors.danger, width: 3);
    LabPaint.label(canvas, '${Num.f(_temp, digits: 1)} °C', Offset(tx + 8, top),
        color: AppColors.text, size: 12, left: true);
    // 温度曲线
    final chart = Rect.fromLTWH(
        size.width * 0.48, size.height * 0.22, size.width * 0.44, size.height * 0.46);
    LabPaint.axes(canvas, chart, xLabel: 't / s', yLabel: 'T / °C');
    final pts = <Offset>[];
    for (var i = 0; i <= 60; i++) {
      final t = i / 60 * 40;
      final temp = i < 24
          ? 48 + i * 0.1
          : (i < 40 ? 48.4 : 48.4 + (i - 40) * 0.2);
      pts.add(Offset(
        chart.left + chart.width * (t / 40),
        chart.bottom - chart.height * ((temp - 46) / 8).clamp(0.0, 1.0),
      ));
    }
    LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2);
    // 熔点平台标注
    LabPaint.dashed(canvas,
        Offset(chart.left, chart.bottom - chart.height * 0.3),
        Offset(chart.right, chart.bottom - chart.height * 0.3),
        color: AppColors.warning);
    LabPaint.label(canvas, '熔点 48°C 平台', Offset(chart.left + 6, chart.bottom - chart.height * 0.3 - 8),
        color: AppColors.warning, size: 10, left: true);
  }

  @override
  String get deviceLabel => '晶体熔化';
}

/// 焦耳定律：电流热效应
class JouleModel extends SimModel {
  double _r = 10;
  double _i = 1;
  double _t = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r',
          label: '电阻 R',
          min: 1,
          max: 40,
          value: _r,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'i',
          label: '电流 I',
          min: 0.1,
          max: 3,
          value: _i,
          unit: 'A',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'r') _r = value;
    if (key == 'i') _i = value;
  }

  @override
  void step(double dt) {
    _t += math.min(dt, 0.05);
  }

  @override
  SimSnapshot get snapshot {
    final p = _i * _i * _r;
    return SimSnapshot(
      numbers: {
        'power': p,
        'heat': p * _t,
        'u': _i * _r,
        'r': _r,
        'i': _i,
        'time': _t,
      },
      texts: {
        'formula': 'Q = I2Rt，U = IR',
        'conclusion': '电阻 ${Num.f(_r, digits: 0)} Ω、通 ${Num.f(_i, digits: 1)} A 时，'
            '电阻产生的热量功率为 ${Num.f(p, digits: 1)} W',
        'law': '电流通过导体产生的热量跟电流的平方成正比，跟电阻成正比',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.42;
    // 电路
    final w = size.width * 0.3;
    final h = size.height * 0.2;
    final rect = Rect.fromLTWH(cx - w / 2, cy - h / 2, w, h);
    LabPaint.line(canvas, rect.topLeft, rect.topRight, color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, rect.bottomLeft, rect.bottomRight, color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, rect.topLeft, rect.bottomLeft, color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, rect.topRight, rect.bottomRight, color: AppColors.chartAxis, width: 2);
    // 电阻（发热体）
    final ry = rect.top;
    final zig = Path()..moveTo(rect.left + w * 0.3, ry);
    for (var i = 0; i < 6; i++) {
      zig.lineTo(rect.left + w * 0.3 + (i + 0.5) * (w * 0.4 / 6),
          ry + (i.isEven ? -7 : 7));
    }
    zig.lineTo(rect.left + w * 0.7, ry);
    canvas.drawPath(
      zig,
      Paint()
        ..color = AppColors.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 电流方向
    final dir = Offset(rect.left + w * 0.5, rect.bottom - 16);
    LabPaint.arrow(canvas, dir - const Offset(26, 0), dir + const Offset(26, 0),
        color: AppColors.info, width: 2);
    LabPaint.label(canvas, 'I = ${Num.f(_i, digits: 1)} A', dir + const Offset(0, 20),
        color: AppColors.info, size: 11, center: true);
    // 发热光晕
    final heat = (_i * _i * _r / 120).clamp(0.0, 1.0);
    if (heat > 0.02) {
      canvas.drawCircle(
        Offset(rect.left + w * 0.5, ry),
        16 + heat * 14,
        Paint()..color = AppColors.danger.withValues(alpha: heat * 0.28),
      );
    }
    LabPaint.readout(canvas, '电压 U', '${Num.f(_i * _r, digits: 1)} V',
        at: Offset(size.width * 0.04, size.height * 0.06), accent: AppColors.info);
    LabPaint.readout(canvas, '功率 P = I2R', '${Num.f(_i * _i * _r, digits: 1)} W',
        at: Offset(size.width * 0.04, size.height * 0.22), accent: AppColors.danger);
    LabPaint.readout(canvas, '产热 Q', '${Num.f(_i * _i * _r * _t, digits: 1)} J',
        at: Offset(size.width * 0.04, size.height * 0.38), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '焦耳定律';
}
