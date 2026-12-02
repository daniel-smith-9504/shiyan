import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 欧姆定律与串并联电路
class CircuitModel extends SimModel {
  bool _series = true;
  double _r1 = 10;
  double _r2 = 20;
  double _v = 12;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '电源电压 U',
          min: 3,
          max: 24,
          value: _v,
          unit: 'V',
          step: 0.5,
        ),
        SimControl(
          key: 'r1',
          label: 'R₁',
          min: 1,
          max: 50,
          value: _r1,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'r2',
          label: 'R₂',
          min: 1,
          max: 50,
          value: _r2,
          unit: 'Ω',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'v':
        _v = value;
      case 'r1':
        _r1 = value;
      case 'r2':
        _r2 = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _series ? '改为并联' : '改为串联',
          icon: _series ? Icons.call_split_rounded : Icons.linear_scale_rounded,
          primary: true,
          run: () => _series = !_series,
        ),
      ];

  double get _rTotal => _series ? _r1 + _r2 : _r1 * _r2 / (_r1 + _r2);

  @override
  SimSnapshot get snapshot {
    final i = _v / _rTotal;
    final u1 = _series ? i * _r1 : _v;
    final u2 = _series ? i * _r2 : _v;
    return SimSnapshot(
      numbers: {
        'rTotal': _rTotal,
        'current': i,
        'u1': u1,
        'u2': u2,
        'p': _v * i,
        'r1': _r1,
        'r2': _r2,
        'v': _v,
      },
      texts: {
        'formula': _series ? '串联 R = R₁ + R₂，I 相同' : '并联 R = R₁R₂/(R₁+R₂)，U 相同',
        'conclusion': _series
            ? '串联电路电流处处相等，总电阻等于各电阻之和'
            : '并联电路各支路电压相等，总电阻小于任一支路电阻',
        'law': '串联分压，并联分流',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final w = size.width * 0.42;
    final h = size.height * 0.26;
    final left = cx - w / 2;
    final right = cx + w / 2;
    final top = cy - h / 2;
    final bottom = cy + h / 2;
    // 外电路
    LabPaint.line(canvas, Offset(left, top), Offset(right, top),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(left, bottom), Offset(right, bottom),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(left, top), Offset(left, bottom),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(right, top), Offset(right, bottom),
        color: AppColors.chartAxis, width: 2);
    // 电源
    canvas.drawRect(Rect.fromLTWH(cx - 22, bottom - 8, 14, 16),
        Paint()..color = AppColors.warning);
    canvas.drawRect(Rect.fromLTWH(cx + 8, bottom - 4, 14, 8),
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '${Num.f(_v, digits: 1)} V', Offset(cx, bottom + 22),
        color: AppColors.warning, size: 11, center: true);
    // 电阻
    void resistor(double x, double y, bool vertical) {
      final p = Path();
      if (vertical) {
        p.moveTo(x, y - 16);
        for (var i = 0; i < 6; i++) {
          p.lineTo(x + (i.isEven ? 8 : -8), y - 16 + (i + 0.5) * 32 / 6);
        }
        p.lineTo(x, y + 16);
      } else {
        p.moveTo(x - 16, y);
        for (var i = 0; i < 6; i++) {
          p.lineTo(x - 16 + (i + 0.5) * 32 / 6, y + (i.isEven ? 8 : -8));
        }
        p.lineTo(x + 16, y);
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = AppColors.info
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    if (_series) {
      resistor(cx - w * 0.25, top, false);
      resistor(cx + w * 0.25, top, false);
      LabPaint.label(canvas, 'R₁=${Num.f(_r1, digits: 0)}Ω', Offset(cx - w * 0.25, top - 26),
          color: AppColors.info, size: 11, center: true);
      LabPaint.label(canvas, 'R₂=${Num.f(_r2, digits: 0)}Ω', Offset(cx + w * 0.25, top - 26),
          color: AppColors.info, size: 11, center: true);
    } else {
      // 并联：中间加一条横支路
      final midY = cy + h * 0.62;
      LabPaint.line(canvas, Offset(left, midY), Offset(right, midY),
          color: AppColors.chartAxis, width: 2);
      LabPaint.line(canvas, Offset(left, bottom), Offset(left, midY),
          color: AppColors.chartAxis, width: 2);
      LabPaint.line(canvas, Offset(right, bottom), Offset(right, midY),
          color: AppColors.chartAxis, width: 2);
      resistor(cx - w * 0.25, top, false);
      resistor(cx - w * 0.25, midY, false);
      LabPaint.label(canvas, 'R₁=${Num.f(_r1, digits: 0)}Ω', Offset(cx - w * 0.25, top - 26),
          color: AppColors.info, size: 11, center: true);
      LabPaint.label(canvas, 'R₂=${Num.f(_r2, digits: 0)}Ω', Offset(cx - w * 0.25, midY + 26),
          color: AppColors.chemistry, size: 11, center: true);
    }
    LabPaint.readout(canvas, '总电阻 R', '${Num.f(_rTotal, digits: 2)} Ω',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.chartAxis);
    LabPaint.readout(canvas, '电流 I', '${Num.f(_v / _rTotal, digits: 3)} A',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.primary);
    LabPaint.readout(canvas, '总功率 P', '${Num.f(_v * _v / _rTotal, digits: 2)} W',
        at: Offset(size.width * 0.03, size.height * 0.38), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '串并联电路';
}

/// 欧姆定律：I-U 图像测定
class OhmModel extends SimModel {
  double _u = 0;
  double _r = 10;
  final List<SeriesPoint> _points = [];
  bool _sweeping = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r',
          label: '待测电阻 R',
          min: 2,
          max: 40,
          value: _r,
          unit: 'Ω',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'r') {
      _r = value;
      _points.clear();
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _sweeping ? '停止扫描' : '扫描电压',
          icon: Icons.swipe_rounded,
          primary: true,
          run: () {
            if (_sweeping) {
              _sweeping = false;
            } else {
              _sweeping = true;
              _u = 0;
              _points.clear();
            }
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_sweeping) return;
    _u += dt * 6;
    if (_u > 12) {
      _sweeping = false;
      _u = 12;
      return;
    }
    final i = _u / _r;
    if (_points.isEmpty || (_points.last.x - _u).abs() > 0.3) {
      SimModel.pushCapped(_points, SeriesPoint(_u, i));
    }
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'u': _u, 'i': _u / _r, 'r': _r},
      texts: {
        'formula': 'I = U / R，图像斜率 k = 1/R',
        'conclusion': 'I-U 图像是一条过原点的直线，斜率越大电阻越小',
        'law': '导体电阻是导体本身的一种性质，与导体两端电压和通过电流无关',
      },
      series: _points,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.14, size.width * 0.6, size.height * 0.7);
    LabPaint.axes(canvas, chart, xLabel: 'U / V', yLabel: 'I / A');
    // 网格
    for (var i = 1; i < 6; i++) {
      final x = chart.left + chart.width * i / 6;
      LabPaint.dashed(canvas, Offset(x, chart.top), Offset(x, chart.bottom),
          color: AppColors.divider, dash: 3);
    }
    for (var i = 1; i < 5; i++) {
      final y = chart.bottom - chart.height * i / 5;
      LabPaint.dashed(canvas, Offset(chart.left, y), Offset(chart.right, y),
          color: AppColors.divider, dash: 3);
    }
    // 理论直线
    final end = Offset(chart.left + chart.width * (12 / 12),
        chart.bottom - chart.height * ((12 / _r) / 0.9));
    LabPaint.dashed(canvas, chart.bottomLeft, end, color: AppColors.chartAxis, dash: 6);
    // 实测点
    final pts = _points
        .map((p) => Offset(
              chart.left + chart.width * (p.x / 12).clamp(0.0, 1.0),
              chart.bottom - chart.height * (p.y / 0.9).clamp(0.0, 1.0),
            ))
        .toList();
    LabPaint.polyline(canvas, pts, color: AppColors.primary);
    LabPaint.dots(canvas, pts, color: AppColors.primary, r: 3.4);
    // 当前工作点
    final cur = Offset(
      chart.left + chart.width * (_u / 12).clamp(0.0, 1.0),
      chart.bottom - chart.height * ((_u / _r) / 0.9).clamp(0.0, 1.0),
    );
    LabPaint.circle(canvas, cur, 6, color: AppColors.warning, fill: true);
    LabPaint.readout(canvas, '电阻 R', '${Num.f(_r, digits: 0)} Ω',
        at: Offset(size.width * 0.75, size.height * 0.14), accent: AppColors.info);
    LabPaint.readout(canvas, '电压 U', '${Num.f(_u, digits: 2)} V',
        at: Offset(size.width * 0.75, size.height * 0.3), accent: AppColors.warning);
    LabPaint.readout(canvas, '电流 I', '${Num.f(_u / _r, digits: 3)} A',
        at: Offset(size.width * 0.75, size.height * 0.46), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => 'I-U 图像';
}

/// 电功率测量
class PowerModel extends SimModel {
  double _u = 220;
  double _i = 0.5;
  double _r = 440;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'u',
          label: '电压 U',
          min: 20,
          max: 240,
          value: _u,
          unit: 'V',
          step: 5,
        ),
        SimControl(
          key: 'i',
          label: '电流 I',
          min: 0.05,
          max: 5,
          value: _i,
          unit: 'A',
          step: 0.05,
        ),
        SimControl(
          key: 'r',
          label: '电阻 R',
          min: 1,
          max: 1000,
          value: _r,
          unit: 'Ω',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'u':
        _u = value;
      case 'i':
        _i = value;
      case 'r':
        _r = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final p = _u * _i;
    final ui = _u * _u / _r;
    final i2r = _i * _i * _r;
    return SimSnapshot(
      numbers: {'p': p, 'ui': ui, 'i2r': i2r, 'w': p / 60, 'u': _u, 'i': _i, 'r': _r},
      texts: {
        'formula': 'P = UI = I2R = U2/R',
        'conclusion': '用电器的电功率为 ${Num.f(p, digits: 2)} W',
        'law': '额定电压下实际功率与额定功率之比等于电阻之比（阻抗相同）',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.42;
    final w = size.width * 0.34;
    final h = size.height * 0.2;
    final left = cx - w / 2;
    final right = cx + w / 2;
    final top = cy - h / 2;
    final bottom = cy + h / 2;
    LabPaint.line(canvas, Offset(left, top), Offset(right, top),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(left, bottom), Offset(right, bottom),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(left, top), Offset(left, bottom),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(right, top), Offset(right, bottom),
        color: AppColors.chartAxis, width: 2);
    canvas.drawRect(Rect.fromLTWH(cx - 20, bottom - 8, 12, 16),
        Paint()..color = AppColors.warning);
    canvas.drawRect(Rect.fromLTWH(cx + 8, bottom - 4, 12, 8),
        Paint()..color = AppColors.warning);
    // 用电器
    canvas.drawRect(Rect.fromLTWH(cx - 22, top - 22, 44, 22),
        Paint()..color = AppColors.primary.withValues(alpha: 0.4));
    LabPaint.label(canvas, '用电器', Offset(cx, top - 11),
        color: AppColors.primary, size: 11, center: true);
    LabPaint.label(canvas, '${Num.f(_r, digits: 0)} Ω', Offset(cx, top - 34),
        color: AppColors.textDim, size: 11, center: true);
    // 电表
    LabPaint.circle(canvas, Offset(left + 22, (top + bottom) / 2), 12,
        color: AppColors.info);
    LabPaint.label(canvas, 'A', Offset(left + 22, (top + bottom) / 2),
        color: AppColors.bg, size: 12, center: true, weight: FontWeight.w700);
    LabPaint.circle(canvas, Offset(right - 22, (top + bottom) / 2), 12,
        color: AppColors.chemistry);
    LabPaint.label(canvas, 'V', Offset(right - 22, (top + bottom) / 2),
        color: AppColors.bg, size: 12, center: true, weight: FontWeight.w700);
    LabPaint.readout(canvas, '电功率 P', '${Num.f(_u * _i, digits: 2)} W',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.primary);
    LabPaint.readout(canvas, 'U·I', '${Num.f(_u * _i, digits: 2)} W',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.warning);
    LabPaint.readout(canvas, 'I2R', '${Num.f(_i * _i * _r, digits: 2)} W',
        at: Offset(size.width * 0.03, size.height * 0.38), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '电功率';
}

/// 电磁感应（发电机）
class InductionModel extends SimModel {
  double _speed = 20;
  double _turns = 20;
  double _induction = 0;
  double _angle = 0;
  double _fluxValue = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'speed',
          label: '线圈转速 n',
          min: 5,
          max: 60,
          value: _speed,
          unit: 'r/s',
          step: 1,
        ),
        SimControl(
          key: 'turns',
          label: '线圈匝数 N',
          min: 5,
          max: 60,
          value: _turns,
          unit: '匝',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'speed') _speed = value;
    if (key == 'turns') _turns = value;
  }

  @override
  void step(double dt) {
    final h = math.min(dt, 0.02);
    _angle += _speed * h * math.pi * 2;
    // e = NBSω cos(ωt)
    final e = _turns * 0.02 * 0.5 * _speed * math.sin(_angle);
    _induction = e;
    _fluxValue = 0.5 * math.cos(_angle);
  }

  @override
  SimSnapshot get snapshot {
    final rms = _turns * 0.02 * 0.5 * _speed / math.sqrt(2);
    return SimSnapshot(
      numbers: {
        'e': _induction,
        'rms': rms,
        'turns': _turns,
        'speed': _speed,
        'flux': _fluxValue,
      },
      texts: {
        'formula': 'e = NBSω·sin(ωt)，有效值 E = NBSω/√2',
        'conclusion': '感应电动势有效值约 ${Num.f(rms, digits: 3)} V',
        'law': '感应电动势的大小与线圈匝数、磁通量变化率有关',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.46;
    final r = size.height * 0.2;
    // 磁极
    canvas.drawRect(Rect.fromLTWH(cx - r - 56, cy - 40, 44, 80),
        Paint()..color = AppColors.danger);
    canvas.drawRect(Rect.fromLTWH(cx + r + 12, cy - 40, 44, 80),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, 'N', Offset(cx - r - 34, cy),
        color: AppColors.bg, size: 15, center: true, weight: FontWeight.w700);
    LabPaint.label(canvas, 'S', Offset(cx + r + 34, cy),
        color: AppColors.bg, size: 15, center: true, weight: FontWeight.w700);
    // 磁场线
    for (var i = 0; i < 4; i++) {
      final y = cy - 30 + i * 20;
      LabPaint.arrow(canvas, Offset(cx - r - 10, y), Offset(cx + r + 10, y),
          color: AppColors.chartAxis, width: 1.2);
    }
    // 线圈
    final coil = Path();
    for (var i = 0; i <= 60; i++) {
      final t = i / 60 * math.pi * 2;
      final rr = r * (0.6 + 0.4 * math.cos(t + _angle));
      final p = Offset(cx + rr * math.cos(t), cy + rr * math.sin(t) * 0.7);
      if (i == 0) {
        coil.moveTo(p.dx, p.dy);
      } else {
        coil.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      coil,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // 电流表
    LabPaint.circle(canvas, Offset(size.width * 0.78, size.height * 0.4), 26,
        color: AppColors.bgElevated);
    LabPaint.circle(canvas, Offset(size.width * 0.78, size.height * 0.4), 26,
        color: AppColors.chartAxis, width: 1.6);
    final needle = -math.pi / 2 + _angle;
    LabPaint.line(canvas, Offset(size.width * 0.78, size.height * 0.4),
        Offset(size.width * 0.78 + math.cos(needle) * 20,
            size.height * 0.4 + math.sin(needle) * 20),
        color: AppColors.warning, width: 2);
    LabPaint.label(canvas, '电流表', Offset(size.width * 0.78, size.height * 0.4 + 42),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '感应电动势 e', '${Num.f(_induction, digits: 3)} V',
        at: Offset(size.width * 0.72, size.height * 0.62), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '电磁感应';
}
