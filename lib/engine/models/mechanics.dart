import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 单摆
class PendulumModel extends SimModel {
  double _length = 1.0;
  double _angle = 30;
  double _gravity = 9.8;
  double _omega = 0;
  double _theta = 30 * math.pi / 180;
  final List<double> _periods = [];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'length',
          label: '摆长 L',
          min: 0.2,
          max: 2.0,
          value: _length,
          unit: 'm',
          step: 0.05,
        ),
        SimControl(
          key: 'angle',
          label: '初始摆角 θ',
          min: 5,
          max: 90,
          value: _angle,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'gravity',
          label: '重力加速度 g',
          min: 1.6,
          max: 24.8,
          value: _gravity,
          unit: 'm/s²',
          step: 0.2,
          hint: '月球 1.6，地球 9.8，木星 24.8',
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'length':
        _length = value;
      case 'angle':
        _angle = value;
        _theta = value * math.pi / 180;
        _omega = 0;
      case 'gravity':
        _gravity = value;
    }
  }

  @override
  void step(double dt) {
    // 数值积分：半隐式欧拉，dt 上限保证稳定
    final h = math.min(dt, 0.02);
    final alpha = -(_gravity / _length) * math.sin(_theta);
    _omega += alpha * h;
    _theta += _omega * h;
    if (_theta.abs() > 3.2) {
      _theta = _theta.sign * 3.2;
      _omega = 0;
    }
    // 周期：连续两次向上穿越平衡位置（θ 由负变正）之间的时间
    if (_lastTheta < 0 && _theta >= 0 && _omega > 0) {
      final t = _simTime;
      if (_lastZero > 0) {
        final p = t - _lastZero;
        if (p > 0.2 && p < 20) {
          _periods.add(p);
          if (_periods.length > 12) _periods.removeAt(0);
        }
      }
      _lastZero = t;
    }
    _lastTheta = _theta;
  }

  double _simTime = 0;
  double _lastZero = 0;
  double _lastTheta = 0;

  @override
  void stepTime(double dt) {
    _simTime += dt;
  }

  @override
  SimSnapshot get snapshot {
    final theo = 2 * math.pi * math.sqrt(_length / _gravity);
    final meas = _periods.isEmpty
        ? 0.0
        : _periods.reduce((a, b) => a + b) / _periods.length;
    return SimSnapshot(
      numbers: {
        'length': _length,
        'gravity': _gravity,
        'angle': _theta * 180 / math.pi,
        'theoretical': theo,
        'measured': meas,
        'omega': _omega,
      },
      texts: {
        'formula': 'T = 2π√(L/g)',
        'conclusion': _periods.length < 2
            ? '继续摆动，观察小球经过最低点的时刻'
            : (meas - theo).abs() / theo < 0.03
                ? '实测周期与理论值 ${Num.f(theo, digits: 3)} s 基本吻合'
                : '实测 ${Num.f(meas, digits: 3)} s，理论 ${Num.f(theo, digits: 3)} s，请继续测量',
        'law': '单摆周期只与摆长和当地重力加速度有关，与摆球质量、初相位无关',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final pivot = Offset(size.width * 0.5, size.height * 0.16);
    final l = size.height * 0.62 * (_length / 1.2).clamp(0.25, 1.0);
    final a = _theta;
    final bob = Offset(
      pivot.dx + l * math.sin(a),
      pivot.dy + l * math.cos(a),
    );
    // 弧线轨迹
    final path = Path();
    for (var i = 0; i <= 60; i++) {
      final t = -90 + i * 3.0;
      final r = t * math.pi / 180;
      final p = Offset(pivot.dx + l * math.sin(r), pivot.dy + l * math.cos(r));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    LabPaint.line(canvas, pivot, bob, color: AppColors.chartAxis, width: 1.6);
    LabPaint.circle(canvas, pivot, 5, color: AppColors.textDim, fill: true);
    LabPaint.circle(canvas, bob, 12, color: AppColors.primary, fill: true);
    // 速度矢量
    final vAng = _omega * l;
    if (vAng.abs() > 0.02) {
      final dir = Offset(math.cos(a), -math.sin(a)) * vAng.sign * 26;
      LabPaint.arrow(canvas, bob, bob + dir,
          color: AppColors.warning, width: 2);
    }
    // 重力
    LabPaint.arrow(canvas, bob, bob + const Offset(0, 26),
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, 'G', bob + const Offset(12, 28),
        color: AppColors.danger, size: 11, left: true);
    // 角度
    LabPaint.dashed(canvas, pivot, pivot + Offset(0, l),
        color: AppColors.chartAxis);
    LabPaint.label(
      canvas,
      '${Num.f(_theta * 180 / math.pi, digits: 1)}°',
      pivot + Offset(0, l * 0.55) + const Offset(10, 0),
      color: AppColors.info,
      size: 11,
      left: true,
    );
    LabPaint.label(canvas, 'L = ${Num.f(_length, digits: 2)} m', pivot + const Offset(-58, -12),
        color: AppColors.textDim, size: 11, center: true);
  }

  @override
  String get deviceLabel => '单摆装置';
}

/// 弹簧振子
class SpringModel extends SimModel {
  double _mass = 0.5;
  double _k = 20;
  double _x = 0.06;
  double _v = 0;
  double _amplitude = 0;
  double _time = 0;
  bool _released = true;
  final List<SeriesPoint> _history = [];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '振子质量 m',
          min: 0.1,
          max: 2.0,
          value: _mass,
          unit: 'kg',
          step: 0.1,
        ),
        SimControl(
          key: 'k',
          label: '弹簧劲度系数 k',
          min: 2,
          max: 60,
          value: _k,
          unit: 'N/m',
          step: 1,
        ),
        SimControl(
          key: 'amplitude',
          label: '初始振幅 A',
          min: 0.01,
          max: 0.15,
          value: 0.06,
          unit: 'm',
          step: 0.005,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mass':
        _mass = value;
      case 'k':
        _k = value;
      case 'amplitude':
        _x = value;
        _v = 0;
        _released = true;
        _amplitude = 0;
        _history.clear();
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '释放振子',
          icon: Icons.play_arrow_rounded,
          primary: true,
          run: () {
            _x = 0.06;
            _v = 0;
            _released = true;
            _amplitude = 0;
            _history.clear();
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_released) return;
    final h = math.min(dt, 0.01);
    final a = -_k * _x / _mass;
    _v += a * h;
    _x += _v * h;
    _time += h;
    _amplitude = _amplitude.abs() < _x.abs() ? _x.abs() : _amplitude;
    SimModel.pushCapped(_history, SeriesPoint(_time, _x));
  }

  @override
  SimSnapshot get snapshot {
    final t = 2 * math.pi * math.sqrt(_mass / _k);
    final f = 1 / t;
    return SimSnapshot(
      numbers: {
        'mass': _mass,
        'k': _k,
        'x': _x,
        'amplitude': _amplitude,
        'period': t,
        'frequency': f,
        'energy': 0.5 * _k * _x * _x + 0.5 * _mass * _v * _v,
        'time': _time,
      },
      texts: {
        'formula': 'T = 2π√(m/k)，f = 1/T',
        'law': '弹簧振子的周期只与质量和劲度系数有关，与振幅无关',
      },
      series: _history,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.2;
    final wallX = size.width * 0.14;
    final restX = size.width * 0.5;
    // 位移比例：0.15 m 对应 120 px
    const pxPerMeter = 800.0;
    final px = restX + _x * pxPerMeter;
    // 固定端（墙面）
    LabPaint.line(canvas, Offset(wallX - 10, baseY - 34), Offset(wallX - 10, baseY + 34),
        color: AppColors.chartAxis, width: 5);
    for (var i = 0; i < 4; i++) {
      LabPaint.line(canvas, Offset(wallX - 10, baseY - 30 + i * 20),
          Offset(wallX - 24, baseY - 38 + i * 20), color: AppColors.chartAxis, width: 2);
    }
    // 弹簧
    final coils = 12;
    final path = Path()..moveTo(wallX - 10, baseY);
    final endX = px - 22;
    for (var i = 1; i < coils * 2; i++) {
      final t = i / (coils * 2);
      final x = wallX - 10 + (endX - wallX + 10) * t;
      final y = baseY + (i.isOdd ? 14 : -14);
      path.lineTo(x, y);
    }
    path.lineTo(endX, baseY);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    // 平衡位置参考线
    LabPaint.dashed(canvas, Offset(wallX, baseY),
        Offset(size.width * 0.86, baseY), color: AppColors.chartAxis);
    LabPaint.label(canvas, '平衡位置', Offset(size.width * 0.86, baseY - 10),
        color: AppColors.textFaint, size: 10, right: true);
    // 振子
    LabPaint.circle(canvas, Offset(px, baseY), 14,
        color: AppColors.primary, fill: true);
    // 速度方向
    if (_v.abs() > 0.005) {
      LabPaint.arrow(canvas, Offset(px, baseY), Offset(px + _v * 120, baseY),
          color: AppColors.warning, width: 2);
    }
    LabPaint.label(canvas, 'x = ${Num.f(_x * 100, digits: 1)} cm',
        Offset(px, baseY + 34), color: AppColors.textDim, size: 11, center: true);
    // 图像
    final chart = Rect.fromLTWH(
        size.width * 0.12, size.height * 0.44, size.width * 0.76, size.height * 0.44);
    LabPaint.axes(canvas, chart, xLabel: 't / s', yLabel: 'x / m');
    if (_history.length > 1) {
      final tMax = math.max(1.0, _history.last.x);
      final xMax = math.max(0.05, _amplitude * 1.2);
      final pts = _history
          .map((p) => Offset(
                chart.left + chart.width * (p.x / tMax),
                chart.center.dy - chart.height / 2 * (p.y / xMax),
              ))
          .toList();
      LabPaint.polyline(canvas, pts, color: AppColors.primary);
    }
  }

  @override
  String get deviceLabel => '弹簧振子';
}

/// 平抛运动
class ProjectileModel extends SimModel {
  double _speed = 20;
  double _height = 20;
  double _angle = 0;
  double _t = 0;
  final double _g = 9.8;
  bool _launched = false;
  final List<SeriesPoint> _trail = [];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'speed',
          label: '初速度 v',
          min: 5,
          max: 40,
          value: _speed,
          unit: 'm/s',
          step: 1,
        ),
        SimControl(
          key: 'height',
          label: '抛出高度 h',
          min: 0,
          max: 60,
          value: _height,
          unit: 'm',
          step: 1,
        ),
        SimControl(
          key: 'angle',
          label: '抛射角',
          min: 0,
          max: 90,
          value: _angle,
          unit: '°',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'speed':
        _speed = value;
      case 'height':
        _height = value;
      case 'angle':
        _angle = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _launched ? '重新发射' : '发射',
          icon: Icons.play_arrow_rounded,
          primary: true,
          run: () {
            _t = 0;
            _launched = true;
            _trail.clear();
          },
        ),
      ];

  @override
  void step(double dt) {
    if (!_launched) return;
    final h = math.min(dt, 0.02);
    _t += h;
    if (_y() < 0) {
      _launched = false;
      return;
    }
    SimModel.pushCapped(_trail, SeriesPoint(_x(), _y()));
  }

  double _x() => _speed * _t;

  double _y() => _height + _speed * math.sin(_angle * math.pi / 180) * _t -
      0.5 * _g * _t * _t;

  @override
  SimSnapshot get snapshot {
    final a = _angle * math.pi / 180;
    final tFly = 2 * _speed * math.sin(a) / _g;
    final range = _speed * math.cos(a) * tFly;
    return SimSnapshot(
      numbers: {
        'x': _x(),
        'y': math.max(0, _y()),
        'vx': _speed * math.cos(a),
        'vy': _speed * math.sin(a) - _g * _t,
        'flightTime': tFly,
        'range': range,
        'maxHeight': _height + _speed * _speed * math.sin(a) * math.sin(a) / (2 * _g),
        'speed': _speed,
        'height': _height,
        'angle': _angle,
      },
      texts: {
        'formula': 'x = v0 cosθ·t，y = v0 sinθ·t − ½gt²',
        'law': '平抛运动在水平方向做匀速直线运动，在竖直方向做自由落体运动',
        'conclusion': _launched
            ? '正在飞行，t = ${Num.f(_t, digits: 2)} s'
            : '点击「发射」观察平抛运动的轨迹',
      },
      series: _trail,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final scale = size.height / 90;
    final groundY = size.height * 0.82;
    final origin = Offset(size.width * 0.12, groundY - _height * scale);
    // 地面
    LabPaint.line(canvas, Offset(0, groundY), Offset(size.width, groundY),
        color: AppColors.chartAxis, width: 2);
    // 平台
    LabPaint.line(canvas, Offset(0, origin.dy), origin,
        color: AppColors.chartAxis, width: 2);
    // 轨迹
    if (_trail.length > 1) {
      final pts = _trail
          .map((p) => Offset(origin.dx + p.x * scale, origin.dy - (p.y - _height) * scale))
          .toList();
      LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2);
    }
    // 小球
    final bx = origin.dx + _x() * scale;
    final by = origin.dy - (math.max(0, _y()) - _height) * scale;
    LabPaint.circle(canvas, Offset(bx, by), 8,
        color: AppColors.warning, fill: true);
    // 速度分解
    if (_launched) {
      final a = _angle * math.pi / 180;
      LabPaint.arrow(canvas, Offset(bx, by),
          Offset(bx + _speed * math.cos(a) * 1.6, by - _speed * math.sin(a) * 1.6),
          color: AppColors.info, width: 2);
      LabPaint.arrow(canvas, Offset(bx, by),
          Offset(bx, by + 22), color: AppColors.danger, width: 2);
    }
    LabPaint.label(canvas, 'v0 = ${Num.f(_speed, digits: 0)} m/s', origin + const Offset(8, -10),
        color: AppColors.textDim, size: 11, left: true);
    LabPaint.readout(canvas, '水平位移 x', '${Num.f(_x(), digits: 2)} m',
        at: Offset(size.width * 0.62, size.height * 0.06), accent: AppColors.info);
    LabPaint.readout(canvas, '竖直高度 y', '${Num.f(math.max(0, _y()), digits: 2)} m',
        at: Offset(size.width * 0.62, size.height * 0.22), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '平抛运动';
}

/// 杠杆平衡
class LeverModel extends SimModel {
  double _f1 = 20;
  double _f2 = 40;
  double _l1 = 1;
  double _l2 = 2;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'f1',
          label: '动力 F₁',
          min: 0,
          max: 100,
          value: _f1,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'l1',
          label: '动力臂 L₁',
          min: 0.2,
          max: 4,
          value: _l1,
          unit: 'm',
          step: 0.1,
        ),
        SimControl(
          key: 'f2',
          label: '阻力 F₂',
          min: 0,
          max: 100,
          value: _f2,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'l2',
          label: '阻力臂 L₂',
          min: 0.2,
          max: 4,
          value: _l2,
          unit: 'm',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'f1':
        _f1 = value;
      case 'l1':
        _l1 = value;
      case 'f2':
        _f2 = value;
      case 'l2':
        _l2 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final m1 = _f1 * _l1;
    final m2 = _f2 * _l2;
    final balance = (m1 - m2).abs() < 0.5;
    return SimSnapshot(
      numbers: {'m1': m1, 'm2': m2, 'f1': _f1, 'f2': _f2, 'l1': _l1, 'l2': _l2},
      texts: {
        'formula': '杠杆平衡条件：F₁L₁ = F₂L₂',
        'conclusion': balance
            ? '杠杆处于平衡状态，动力与阻力之比等于力臂之比'
            : (m1 > m2
                ? '动力矩大于阻力矩，杠杆将绕支点向动力一侧转动'
                : '阻力矩大于动力矩，杠杆将绕支点向阻力一侧转动'),
        'law': '动力×动力臂 = 阻力×阻力臂',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.45;
    final half = size.width * 0.38;
    // 杠杆
    final tilt = ((_f1 * _l1 - _f2 * _l2) / 2000).clamp(-0.22, 0.22);
    final l = Offset(half * math.cos(tilt), half * math.sin(tilt));
    final a = Offset(cx - l.dx, cy - l.dy);
    final b = Offset(cx + l.dx, cy + l.dy);
    LabPaint.line(canvas, a, b, color: AppColors.text, width: 5);
    // 支点
    LabPaint.polyline(canvas, [
      Offset(cx, cy),
      Offset(cx - 12, cy + 26),
      Offset(cx + 12, cy + 26),
    ], color: AppColors.chartAxis);
    // 力
    final u = (b - a) / (b - a).distance;
    final f1p = a + u * (half * (_l1 / 4).clamp(0.1, 1.0));
    final f2p = b - u * (half * (_l2 / 4).clamp(0.1, 1.0));
    LabPaint.arrow(canvas, f1p, f1p - const Offset(0, 46),
        color: AppColors.primary, width: 3);
    LabPaint.label(canvas, 'F₁=${Num.f(_f1, digits: 0)}N', f1p + const Offset(-22, -52),
        color: AppColors.primary, size: 11, center: true);
    LabPaint.arrow(canvas, f2p, f2p + const Offset(0, 46),
        color: AppColors.warning, width: 3);
    LabPaint.label(canvas, 'F₂=${Num.f(_f2, digits: 0)}N', f2p + const Offset(22, 52),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.readout(canvas, '动力矩 F₁L₁', '${Num.f(_f1 * _l1, digits: 1)} N·m',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.primary);
    LabPaint.readout(canvas, '阻力矩 F₂L₂', '${Num.f(_f2 * _l2, digits: 1)} N·m',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '杠杆';
}
