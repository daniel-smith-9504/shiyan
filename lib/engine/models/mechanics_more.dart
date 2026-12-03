import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 力的合成与分解（平行四边形法则）
class ForceVectorModel extends SimModel {
  double _f1 = 30;
  double _f2 = 40;
  double _angle = 90;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'f1',
          label: '力 F₁',
          min: 0,
          max: 100,
          value: _f1,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'f2',
          label: '力 F₂',
          min: 0,
          max: 100,
          value: _f2,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'angle',
          label: '两力夹角 θ',
          min: 0,
          max: 180,
          value: _angle,
          unit: '°',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'f1':
        _f1 = value;
      case 'f2':
        _f2 = value;
      case 'angle':
        _angle = value;
    }
  }

  double get _resultant {
    final r = _f1 * _f1 + _f2 * _f2 + 2 * _f1 * _f2 * math.cos(_angle * math.pi / 180);
    return math.sqrt(math.max(0, r));
  }

  @override
  SimSnapshot get snapshot {
    final f = _resultant;
    return SimSnapshot(
      numbers: {'f1': _f1, 'f2': _f2, 'angle': _angle, 'resultant': f},
      texts: {
        'formula': 'F = √(F₁² + F₂² + 2F₁F₂cosθ)',
        'conclusion': '合力为 ${Num.f(f, digits: 1)} N，'
            '${_angle > 120 ? '合力比任何一个分力都小' : (_angle < 60 ? '合力比任何一个分力都大' : '合力介于两个分力之间')}',
        'law': '两个力合成时，合力的大小与两力大小和夹角有关，夹角越大合力越小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final scale = size.height * 0.0022;
    final a = _angle * math.pi / 180;
    final p1 = Offset(cx, cy);
    final p2 = Offset(cx + _f1 * scale, cy);
    final p3 = Offset(cx + _f2 * scale * math.cos(a), cy - _f2 * scale * math.sin(a));
    // 合力平行四边形
    final p4 = Offset(p2.dx + (p3.dx - cx), p3.dy + (p2.dy - cy));
    canvas.drawPath(
      Path()
        ..moveTo(p2.dx, p2.dy)
        ..lineTo(p4.dx, p4.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(cx, cy),
      Paint()
        ..color = AppColors.divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    LabPaint.arrow(canvas, p1, p2, color: AppColors.primary, width: 2.4);
    LabPaint.arrow(canvas, p1, p3, color: AppColors.info, width: 2.4);
    LabPaint.arrow(canvas, p1, p4, color: AppColors.danger, width: 3);
    LabPaint.label(canvas, 'F₁=${Num.f(_f1, digits: 0)}N', p2 + const Offset(0, 20),
        color: AppColors.primary, size: 11, center: true);
    LabPaint.label(canvas, 'F₂=${Num.f(_f2, digits: 0)}N', p3 + const Offset(-30, -12),
        color: AppColors.info, size: 11, center: true);
    LabPaint.label(canvas, 'F=${Num.f(_resultant, digits: 1)}N', p4 + const Offset(26, -8),
        color: AppColors.danger, size: 12, left: true);
  }

  @override
  String get deviceLabel => '力的合成';
}

/// 牛顿第二定律与第三定律
class NewtonThirdModel extends SimModel {
  double _mass = 2;
  double _force = 10;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '物体质量 m',
          min: 0.5,
          max: 10,
          value: _mass,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'force',
          label: '合外力 F',
          min: 1,
          max: 50,
          value: _force,
          unit: 'N',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mass':
        _mass = value;
      case 'force':
        _force = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final a = _force / _mass;
    return SimSnapshot(
      numbers: {
        'mass': _mass,
        'force': _force,
        'acceleration': a,
        'reaction': _force,
      },
      texts: {
        'formula': 'F = ma，a = F/m',
        'conclusion': '加速度为 ${Num.f(a, digits: 2)} m/s²，'
            '物体受到的反作用力大小为 ${Num.f(_force, digits: 1)} N，方向与原作用力相反',
        'law': '作用力与反作用力大小相等、方向相反、作用在两个不同物体上',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    final left = size.width * 0.28;
    final right = size.width * 0.68;
    // 物体
    canvas.drawRect(Rect.fromLTWH(left - 34, cy - 26, 68, 52),
        Paint()..color = AppColors.primary.withValues(alpha: 0.35));
    LabPaint.label(canvas, '物体 m=${Num.f(_mass, digits: 1)}kg',
        Offset(left, cy), color: AppColors.primary, size: 12, center: true);
    // 地面对物体的支持力
    LabPaint.arrow(canvas, Offset(left, cy + 70), Offset(left, cy + 20),
        color: AppColors.success, width: 2.6);
    LabPaint.label(canvas, '支持力 N', Offset(left + 8, cy + 40),
        color: AppColors.success, size: 11, left: true);
    // 物体对地面的压力
    LabPaint.arrow(canvas, Offset(right, cy + 20), Offset(right, cy + 70),
        color: AppColors.danger, width: 2.6);
    LabPaint.label(canvas, '压力 N', Offset(right + 8, cy + 40),
        color: AppColors.danger, size: 11, left: true);
    // 拉力
    LabPaint.arrow(canvas, Offset(left, cy), Offset(left + 80, cy),
        color: AppColors.warning, width: 3);
    LabPaint.label(canvas, '拉力 F=${Num.f(_force, digits: 0)}N',
        Offset(left + 40, cy - 14), color: AppColors.warning, size: 11, center: true);
    // 地面
    LabPaint.line(canvas, Offset(size.width * 0.08, cy + 70),
        Offset(size.width * 0.92, cy + 70), color: AppColors.chartAxis, width: 3);
  }

  @override
  String get deviceLabel => '牛顿定律';
}

/// 功与功率
class WorkPowerModel extends SimModel {
  double _force = 20;
  double _distance = 5;
  double _time = 10;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'force',
          label: '拉力 F',
          min: 5,
          max: 100,
          value: _force,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'distance',
          label: '移动距离 s',
          min: 1,
          max: 50,
          value: _distance,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'time',
          label: '做功时间 t',
          min: 1,
          max: 60,
          value: _time,
          unit: 's',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'force':
        _force = value;
      case 'distance':
        _distance = value;
      case 'time':
        _time = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final w = _force * _distance;
    final p = w / _time;
    return SimSnapshot(
      numbers: {
        'force': _force,
        'distance': _distance,
        'time': _time,
        'work': w,
        'power': p,
      },
      texts: {
        'formula': 'W = Fs，P = W/t',
        'conclusion': '做功 ${Num.f(w, digits: 1)} J，平均功率 ${Num.f(p, digits: 2)} W',
        'law': '做功多少由力和沿力方向移动的距离共同决定，功率表示做功快慢',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.74;
    LabPaint.line(canvas, Offset(size.width * 0.1, baseY),
        Offset(size.width * 0.9, baseY), color: AppColors.chartAxis, width: 3);
    final bx = size.width * 0.18;
    final bw = size.width * 0.6 * (_distance / 50).clamp(0.05, 1.0);
    canvas.drawRect(Rect.fromLTWH(bx, baseY - 34, bw, 34),
        Paint()..color = AppColors.primary.withValues(alpha: 0.4));
    LabPaint.arrow(canvas, Offset(bx, baseY - 52), Offset(bx + 70, baseY - 52),
        color: AppColors.warning, width: 3);
    LabPaint.label(canvas, 'F=${Num.f(_force, digits: 0)}N', Offset(bx + 35, baseY - 66),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.label(canvas, 's=${Num.f(_distance, digits: 1)}m', Offset(bx + bw / 2, baseY + 16),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '做功 W', '${Num.f(_force * _distance, digits: 1)} J',
        at: Offset(size.width * 0.62, size.height * 0.16), accent: AppColors.primary);
    LabPaint.readout(canvas, '功率 P', '${Num.f(_force * _distance / _time, digits: 2)} W',
        at: Offset(size.width * 0.62, size.height * 0.3), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '功与功率';
}

/// 动能与重力势能的转化
class EnergyModel extends SimModel {
  double _mass = 2;
  double _speed = 3;
  double _height = 5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '质量 m',
          min: 0.5,
          max: 10,
          value: _mass,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'speed',
          label: '速度 v',
          min: 0,
          max: 20,
          value: _speed,
          unit: 'm/s',
          step: 0.5,
        ),
        SimControl(
          key: 'height',
          label: '高度 h',
          min: 0,
          max: 20,
          value: _height,
          unit: 'm',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mass':
        _mass = value;
      case 'speed':
        _speed = value;
      case 'height':
        _height = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final ke = 0.5 * _mass * _speed * _speed;
    final pe = _mass * 9.8 * _height;
    return SimSnapshot(
      numbers: {
        'mass': _mass,
        'speed': _speed,
        'height': _height,
        'ke': ke,
        'pe': pe,
        'total': ke + pe,
      },
      texts: {
        'formula': 'E动 = ½mv²，Ep = mgh',
        'conclusion': '动能 ${Num.f(ke, digits: 1)} J，重力势能 ${Num.f(pe, digits: 1)} J，'
            '${ke > pe ? '动能较大' : '重力势能较大'}',
        'law': '不计空气阻力时动能与势能相互转化，总能量保持不变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final groundY = size.height * 0.82;
    final bx = size.width * 0.42;
    final by = groundY - _height * size.height * 0.03;
    LabPaint.line(canvas, Offset(size.width * 0.1, groundY),
        Offset(size.width * 0.9, groundY), color: AppColors.chartAxis, width: 3);
    canvas.drawRect(Rect.fromLTWH(bx - 20, by - 20, 40, 40),
        Paint()..color = AppColors.primary.withValues(alpha: 0.45));
    LabPaint.arrow(canvas, Offset(bx, by), Offset(bx + 60, by),
        color: AppColors.warning, width: 3);
    LabPaint.label(canvas, 'v=${Num.f(_speed, digits: 1)}m/s', Offset(bx + 30, by - 16),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.dashed(canvas, Offset(bx, by), Offset(bx, groundY), color: AppColors.chartAxis);
    LabPaint.label(canvas, 'h=${Num.f(_height, digits: 1)}m', Offset(bx - 10, (by + groundY) / 2),
        color: AppColors.textDim, size: 11, right: true);
    // 能量条
    final total = 0.5 * _mass * _speed * _speed + _mass * 9.8 * _height;
    final barW = size.width * 0.34;
    final keW = total == 0 ? 0.0 : barW * (0.5 * _mass * _speed * _speed) / total;
    canvas.drawRect(Rect.fromLTWH(size.width * 0.58, size.height * 0.12, keW, 22),
        Paint()..color = AppColors.warning);
    canvas.drawRect(
        Rect.fromLTWH(size.width * 0.58 + keW, size.height * 0.12, barW - keW, 22),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '动能', Offset(size.width * 0.58 + keW / 2, size.height * 0.12 + 11),
        color: AppColors.bg, size: 11, center: true);
    LabPaint.label(canvas, '势能', Offset(size.width * 0.58 + keW + (barW - keW) / 2,
        size.height * 0.12 + 11), color: AppColors.bg, size: 11, center: true);
  }

  @override
  String get deviceLabel => '动能与势能';
}

/// 滑轮组
class PulleyModel extends SimModel {
  int _n = 3;
  double _load = 60;
  double _eta = 0.9;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'n',
          label: '承重绳段数 n',
          min: 1,
          max: 6,
          value: _n.toDouble(),
          divisions: 6,
          step: 1,
        ),
        SimControl(
          key: 'load',
          label: '物重 G',
          min: 10,
          max: 200,
          value: _load,
          unit: 'N',
          step: 5,
        ),
        SimControl(
          key: 'eta',
          label: '机械效率 η',
          min: 0.5,
          max: 1,
          value: _eta,
          unit: '',
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'n':
        _n = value.round().clamp(1, 6);
      case 'load':
        _load = value;
      case 'eta':
        _eta = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final f = _load / (_n * _eta);
    final s = _n * 1.0;
    return SimSnapshot(
      numbers: {
        'n': _n.toDouble(),
        'load': _load,
        'eta': _eta,
        'effort': f,
        'distance': s,
        'work': f * s,
        'useful': _load,
      },
      texts: {
        'formula': 'F = G/(nη)，s = nh',
        'conclusion': '需要拉力 ${Num.f(f, digits: 1)} N，绳端移动 ${Num.f(s, digits: 1)} m，'
            '${_n > 1 ? '可以省力但费距离' : '不省力也不费距离'}',
        'law': '使用任何机械都不能省功，动力作用距离与省力程度总是相互制约',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final topY = size.height * 0.2;
    final bottomY = size.height * 0.72;
    // 滑轮
    canvas.drawCircle(Offset(size.width * 0.5, topY), 18,
        Paint()..color = AppColors.textDim);
    LabPaint.circle(canvas, Offset(size.width * 0.5, topY), 18, color: AppColors.textDim, width: 3);
    LabPaint.label(canvas, '定滑轮', Offset(size.width * 0.5, topY - 28),
        color: AppColors.textDim, size: 11, center: true);
    // 绳
    for (var i = 0; i < _n; i++) {
      final x = size.width * 0.5 + (i.isEven ? 14 : -14) * (1 + i ~/ 2);
      LabPaint.line(canvas, Offset(x, topY + 18), Offset(x, bottomY),
          color: AppColors.info, width: 1.6);
    }
    // 物体
    canvas.drawRect(Rect.fromLTWH(size.width * 0.5 - 26, bottomY, 52, 34),
        Paint()..color = AppColors.primary.withValues(alpha: 0.45));
    LabPaint.label(canvas, 'G=${Num.f(_load, digits: 0)}N', Offset(size.width * 0.5, bottomY + 17),
        color: AppColors.primary, size: 11, center: true);
    // 拉力方向
    LabPaint.arrow(canvas, Offset(size.width * 0.5 + 14, topY + 40),
        Offset(size.width * 0.5 + 74, topY + 40), color: AppColors.warning, width: 2.6);
    LabPaint.label(canvas, 'F=${Num.f(_load / (_n * _eta), digits: 1)}N',
        Offset(size.width * 0.5 + 44, topY + 28), color: AppColors.warning, size: 11, center: true);
    LabPaint.readout(canvas, '机械效率', '${Num.f(_eta * 100, digits: 0)} %',
        at: Offset(size.width * 0.06, size.height * 0.34), accent: AppColors.success);
  }

  @override
  String get deviceLabel => '滑轮组';
}

/// 自由落体
class FreeFallModel extends SimModel {
  double _h = 20;
  final double _g = 9.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'h',
          label: '下落高度 h',
          min: 1,
          max: 60,
          value: _h,
          unit: 'm',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'h') _h = value;
  }

  @override
  SimSnapshot get snapshot {
    final t = math.sqrt(2 * _h / _g);
    final v = math.sqrt(2 * _g * _h);
    return SimSnapshot(
      numbers: {'h': _h, 'time': t, 'velocity': v, 'g': _g},
      texts: {
        'formula': 'v² = 2gh，h = ½gt²',
        'conclusion': '落地时间 ${Num.f(t, digits: 2)} s，落地速度 ${Num.f(v, digits: 1)} m/s',
        'law': '自由落体是初速度为零的匀加速直线运动，加速度恒为 g',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final groundY = size.height * 0.8;
    final topY = groundY - _h * size.height * 0.011;
    LabPaint.line(canvas, Offset(size.width * 0.1, groundY),
        Offset(size.width * 0.9, groundY), color: AppColors.chartAxis, width: 3);
    canvas.drawCircle(Offset(size.width * 0.5, topY), 10,
        Paint()..color = AppColors.warning);
    LabPaint.arrow(canvas, Offset(size.width * 0.5, topY + 14),
        Offset(size.width * 0.5, topY + 74), color: AppColors.danger, width: 2.6);
    LabPaint.label(canvas, 'g', Offset(size.width * 0.5 + 12, topY + 46),
        color: AppColors.danger, size: 12, left: true);
    LabPaint.dashed(canvas, Offset(size.width * 0.5, topY),
        Offset(size.width * 0.5, groundY), color: AppColors.chartAxis);
    LabPaint.label(canvas, 'h=${Num.f(_h, digits: 1)}m',
        Offset(size.width * 0.5 - 12, (topY + groundY) / 2),
        color: AppColors.textDim, size: 11, right: true);
    LabPaint.readout(canvas, '落地速度', '${Num.f(math.sqrt(2 * _g * _h), digits: 1)} m/s',
        at: Offset(size.width * 0.62, size.height * 0.16), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '自由落体';
}

/// 圆周运动
class CircularMotionModel extends SimModel {
  double _r = 2;
  double _v = 6;
  double _mass = 1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r',
          label: '半径 r',
          min: 0.5,
          max: 10,
          value: _r,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'v',
          label: '线速度 v',
          min: 1,
          max: 20,
          value: _v,
          unit: 'm/s',
          step: 0.5,
        ),
        SimControl(
          key: 'mass',
          label: '质量 m',
          min: 0.5,
          max: 10,
          value: _mass,
          unit: 'kg',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'r':
        _r = value;
      case 'v':
        _v = value;
      case 'mass':
        _mass = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final a = _v * _v / _r;
    final f = _mass * a;
    final t = 2 * math.pi * _r / _v;
    return SimSnapshot(
      numbers: {
        'r': _r,
        'v': _v,
        'mass': _mass,
        'acceleration': a,
        'force': f,
        'period': t,
      },
      texts: {
        'formula': 'a = v²/r，F = mv²/r',
        'conclusion': '向心加速度 ${Num.f(a, digits: 1)} m/s²，需要的向心力 '
            '${Num.f(f, digits: 1)} N，转一圈用时 ${Num.f(t, digits: 2)} s',
        'law': '做匀速圆周运动的物体速度大小不变，但速度方向不断改变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    final scale = size.height * 0.03;
    canvas.drawCircle(Offset(cx, cy), _r * scale,
        Paint()..color = AppColors.chartAxis.withValues(alpha: 0.5));
    canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = AppColors.textDim);
    final px = cx + _r * scale;
    final py = cy;
    canvas.drawCircle(Offset(px, py), 10, Paint()..color = AppColors.warning);
    LabPaint.arrow(canvas, Offset(px, py), Offset(px, py - 34),
        color: AppColors.danger, width: 2.6);
    LabPaint.label(canvas, 'F', Offset(px + 12, py - 24),
        color: AppColors.danger, size: 12, left: true);
    LabPaint.label(canvas, 'v', Offset(px + 26, py + 6),
        color: AppColors.success, size: 12, left: true);
    LabPaint.readout(canvas, '向心力', '${Num.f(_mass * _v * _v / _r, digits: 1)} N',
        at: Offset(size.width * 0.66, size.height * 0.18), accent: AppColors.danger);
    LabPaint.readout(canvas, '周期', '${Num.f(2 * math.pi * _r / _v, digits: 2)} s',
        at: Offset(size.width * 0.66, size.height * 0.32), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '圆周运动';
}
