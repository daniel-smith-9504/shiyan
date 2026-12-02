import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 库仑定律：探究点电荷间的作用力
class CoulombModel extends SimModel {
  double _q1 = 1;
  double _q2 = 1;
  double _r = 0.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'q1',
          label: '电荷量 q1',
          min: 0.5,
          max: 10,
          value: _q1,
          unit: 'μC',
          step: 0.5,
        ),
        SimControl(
          key: 'q2',
          label: '电荷量 q2',
          min: 0.5,
          max: 10,
          value: _q2,
          unit: 'μC',
          step: 0.5,
        ),
        SimControl(
          key: 'r',
          label: '距离 r',
          min: 0.1,
          max: 2.0,
          value: _r,
          unit: 'm',
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'q1':
        _q1 = value;
      case 'q2':
        _q2 = value;
      case 'r':
        _r = value;
    }
  }

  /// 静电力（k = 9×10⁹，q 以 μC 计）
  double get _force => 9e9 * (_q1 * 1e-6) * (_q2 * 1e-6) / (_r * _r);

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'force': _force,
          'q1': _q1,
          'q2': _q2,
          'r': _r,
        },
        texts: {
          'formula': 'F = kq1q2/r²',
          'conclusion': '两电荷间静电力为 ${Num.f(_force, digits: 2)} N，'
              '方向为${_q1 * _q2 > 0 ? '同号相斥' : '异号相吸'}',
          'law': '静电力与电荷量的乘积成正比，与距离的平方成反比',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    final scale = size.height * 0.3;
    final x1 = size.width * 0.5 - _r * scale;
    final x2 = size.width * 0.5 + _r * scale;
    final repel = _q1 * _q2 > 0;
    // 电荷
    LabPaint.circle(canvas, Offset(x1, cy), 20, color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '+${Num.f(_q1, digits: 1)}', Offset(x1, cy),
        color: AppColors.bg, size: 12, center: true, weight: FontWeight.w700);
    LabPaint.circle(canvas, Offset(x2, cy), 20, color: AppColors.info, fill: true);
    LabPaint.label(canvas, '+${Num.f(_q2, digits: 1)}', Offset(x2, cy),
        color: AppColors.bg, size: 12, center: true, weight: FontWeight.w700);
    // 力箭头
    final f = _force;
    final len = (math.log(f + 1) * 12).clamp(16.0, 90.0);
    final dir = repel ? -1.0 : 1.0;
    LabPaint.arrow(canvas, Offset(x1 + 24 * dir, cy), Offset(x1 + (24 + len) * dir, cy),
        color: AppColors.warning, width: 2.6);
    LabPaint.arrow(canvas, Offset(x2 - 24 * dir, cy), Offset(x2 - (24 + len) * dir, cy),
        color: AppColors.warning, width: 2.6);
    LabPaint.label(canvas, 'F = ${Num.f(f, digits: 2)} N', Offset(size.width * 0.5, cy - 40),
        color: AppColors.warning, size: 13, center: true, weight: FontWeight.w600);
    LabPaint.label(canvas, 'r = ${Num.f(_r, digits: 2)} m', Offset(size.width * 0.5, cy + 42),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '静电力 F', '${Num.f(f, digits: 3)} N',
        at: Offset(size.width * 0.04, size.height * 0.08), accent: AppColors.warning);
    LabPaint.readout(canvas, '作用性质', repel ? '排斥' : '吸引',
        at: Offset(size.width * 0.04, size.height * 0.24), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '库仑定律';
}

/// 滑动变阻器：研究电流与电压、电阻的关系
class RheostatModel extends SimModel {
  double _rTotal = 20;
  double _rUsed = 5;
  double _v = 6;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '电源电压 U',
          min: 1,
          max: 12,
          value: _v,
          unit: 'V',
          step: 0.5,
        ),
        SimControl(
          key: 'rTotal',
          label: '定值电阻 R0',
          min: 5,
          max: 50,
          value: _rTotal,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'rUsed',
          label: '接入电阻 R',
          min: 0,
          max: 20,
          value: _rUsed,
          unit: 'Ω',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'v':
        _v = value;
      case 'rTotal':
        _rTotal = value;
      case 'rUsed':
        _rUsed = value.clamp(0, _rTotal);
    }
  }

  @override
  SimSnapshot get snapshot {
    final r = _rUsed + _rTotal;
    final i = _v / r;
    return SimSnapshot(
      numbers: {
        'current': i,
        'voltage': i * _rUsed,
        'resistance': r,
        'r': _rUsed,
      },
      texts: {
        'formula': 'I = U/(R0 + R)',
        'conclusion': '电流 ${Num.f(i, digits: 2)} A，变阻器两端电压 '
            '${Num.f(i * _rUsed, digits: 2)} V',
        'law': '接入电阻变大时，电路电流变小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.52;
    final x0 = size.width * 0.1;
    final x1 = size.width * 0.9;
    // 变阻器
    LabPaint.rect(canvas, Rect.fromLTWH(x0, y - 10, x1 - x0, 20),
        Paint()..color = AppColors.bgElevated);
    final knobX = x0 + (x1 - x0) * (_rUsed / 20).clamp(0.0, 1.0);
    LabPaint.circle(canvas, Offset(knobX, y), 10, color: AppColors.primary, fill: true);
    LabPaint.label(canvas, '滑片', Offset(knobX, y - 22),
        color: AppColors.primary, size: 11, center: true);
    for (var i = 0; i <= 10; i++) {
      final x = x0 + (x1 - x0) * i / 10;
      LabPaint.line(canvas, Offset(x, y + 10), Offset(x, y + 16),
          color: AppColors.textFaint, width: 1);
    }
    LabPaint.label(canvas, 'R = ${Num.f(_rUsed, digits: 1)} Ω', Offset(x0 + 8, y + 34),
        color: AppColors.info, size: 12, left: true);
    // 定值电阻
    final rx = x0 - 6;
    final p = Path()..moveTo(rx - 16, y);
    for (var i = 0; i < 6; i++) {
      p.lineTo(rx - 16 + (i + 0.5) * 32 / 6, y + (i.isEven ? 9 : -9));
    }
    p.lineTo(rx, y);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.warning
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    LabPaint.readout(canvas, '电流 I', '${Num.f(_v / (_rUsed + _rTotal), digits: 2)} A',
        at: Offset(size.width * 0.04, size.height * 0.08), accent: AppColors.primary);
    LabPaint.readout(canvas, '变阻器电压', '${Num.f(_v * _rUsed / (_rUsed + _rTotal), digits: 2)} V',
        at: Offset(size.width * 0.56, size.height * 0.08), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '滑动变阻器';
}

/// 电阻的测量：伏安法测电阻
class ResistMeasureModel extends SimModel {
  double _u = 0;
  double _r = 10;
  final List<SeriesPoint> _points = [];
  bool _sweeping = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r',
          label: '待测电阻 Rx',
          min: 2,
          max: 50,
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
      _u = 0;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _sweeping ? '停止扫描' : '扫描电压',
          icon: Icons.play_arrow_rounded,
          primary: true,
          run: () {
            _sweeping = !_sweeping;
            if (_sweeping) {
              _u = 0;
              _points.clear();
            }
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_sweeping) return;
    final h = math.min(dt, 0.05);
    _u += 0.6 * h;
    if (_u > 6) {
      _u = 0;
      _points.clear();
      return;
    }
    SimModel.pushCapped(_points, SeriesPoint(_u, _u / _r));
  }

  @override
  SimSnapshot get snapshot {
    final slope = _points.length > 1 ? 1 / _r : 0.0;
    return SimSnapshot(
      numbers: {
        'u': _u,
        'i': _u / _r,
        'r': _r,
        'slope': slope,
      },
      texts: {
        'formula': 'Rx = U/I',
        'conclusion': _points.length > 2
            ? '图线斜率的倒数即电阻，Rx = ${Num.f(_r, digits: 1)} Ω'
            : '点击「扫描电压」采集多组数据',
        'law': '伏安法测电阻要多次测量取平均值，以减小偶然误差',
      },
      series: _points,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.16, size.width * 0.76, size.height * 0.56);
    LabPaint.axes(canvas, chart, xLabel: 'U / V', yLabel: 'I / A');
    final uMax = 6.0;
    final iMax = 6.0 / 2;
    if (_points.length > 1) {
      final pts = _points
          .map((p) => Offset(
                chart.left + chart.width * (p.x / uMax),
                chart.bottom - chart.height * (p.y / iMax).clamp(0.0, 1.0),
              ))
          .toList();
      LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2.2);
      LabPaint.dots(canvas, pts, color: AppColors.warning, r: 2.6);
    }
    LabPaint.readout(canvas, '待测电阻', '${Num.f(_r, digits: 1)} Ω',
        at: Offset(size.width * 0.04, size.height * 0.78), accent: AppColors.primary);
    LabPaint.readout(canvas, '当前电压', '${Num.f(_u, digits: 2)} V',
        at: Offset(size.width * 0.4, size.height * 0.78), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '伏安法测电阻';
}

/// 电场线与电势
class ElectricFieldModel extends SimModel {
  double _q = 2;
  double _x = 0.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'q',
          label: '场源电荷 Q',
          min: 1,
          max: 10,
          value: _q,
          unit: 'μC',
          step: 0.5,
        ),
        SimControl(
          key: 'x',
          label: '试探电荷位置 x',
          min: 0.2,
          max: 1.6,
          value: _x,
          unit: 'm',
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'q') _q = value;
    if (key == 'x') _x = value;
  }

  /// 电场强度
  double get _e => 9e9 * (_q * 1e-6) / (_x * _x);

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'field': _e,
          'potential': 9e9 * (_q * 1e-6) / _x,
          'x': _x,
          'q': _q,
        },
        texts: {
          'formula': 'E = kQ/x²，φ = kQ/x',
          'conclusion': '该处场强 ${Num.f(_e, digits: 0)} N/C，电势 '
              '${Num.f(9e9 * (_q * 1e-6) / _x, digits: 0)} V',
          'law': '场源电荷为正时电场线向外辐射，距离越近场强越大',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.4;
    final cy = size.height * 0.5;
    // 电场线
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final r = size.height * 0.42;
      final end = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
      LabPaint.arrow(canvas, Offset(cx + math.cos(a) * 26, cy + math.sin(a) * 26), end,
          color: AppColors.primary.withValues(alpha: 0.7), width: 1.6);
    }
    LabPaint.circle(canvas, Offset(cx, cy), 16, color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '+Q', Offset(cx, cy), color: AppColors.bg, size: 12, center: true);
    // 试探电荷
    final tx = cx + _x * size.height * 0.42 / 1.6;
    LabPaint.circle(canvas, Offset(tx, cy), 9, color: AppColors.info, fill: true);
    LabPaint.label(canvas, 'q', Offset(tx, cy), color: AppColors.bg, size: 11, center: true);
    LabPaint.label(canvas, 'x = ${Num.f(_x, digits: 2)} m', Offset(tx, cy - 26),
        color: AppColors.info, size: 11, center: true);
    LabPaint.readout(canvas, '场强 E', '${Num.f(_e, digits: 0)} N/C',
        at: Offset(size.width * 0.68, size.height * 0.1), accent: AppColors.primary);
    LabPaint.readout(canvas, '电势 φ', '${Num.f(9e9 * (_q * 1e-6) / _x, digits: 0)} V',
        at: Offset(size.width * 0.68, size.height * 0.26), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '电场与电势';
}
