import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 光的直线传播：影子的形成
class ShadowModel extends SimModel {
  double _lightHeight = 3;
  double _objectHeight = 1;
  double _distance = 6;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'lightHeight',
          label: '光源高度',
          min: 2,
          max: 8,
          value: _lightHeight,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'objectHeight',
          label: '物体高度',
          min: 0.5,
          max: 3,
          value: _objectHeight,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'distance',
          label: '物体到光屏距离',
          min: 1,
          max: 30,
          value: _distance,
          unit: 'm',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'lightHeight':
        _lightHeight = value;
      case 'objectHeight':
        _objectHeight = value;
      case 'distance':
        _distance = value;
    }
  }

  double get _shadow {
    final gap = math.max(0.1, _lightHeight - _objectHeight);
    return _distance * _objectHeight / gap;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'lightHeight': _lightHeight,
        'objectHeight': _objectHeight,
        'distance': _distance,
        'shadow': _shadow,
      },
      texts: {
        'formula': 'L影 / h物 = L物 / (h光 − h物)',
        'conclusion': '光屏上影长约 ${Num.f(_shadow, digits: 2)} m，'
            '光源越低影子越长',
        'law': '光在同种均匀介质中沿直线传播，因此物体的影子会随光源位置改变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final lx = size.width * 0.2;
    final ly = size.height * 0.16;
    final ground = size.height * 0.82;
    final scale = size.height * 0.08;
    // 光源
    canvas.drawCircle(Offset(lx, ly), 10, Paint()..color = AppColors.warning);
    // 光线
    final ox = size.width * 0.55;
    final oh = _objectHeight * scale;
    final oy = ground - oh;
    LabPaint.line(canvas, Offset(lx, ly), Offset(ox, oy), color: AppColors.warning);
    LabPaint.line(canvas, Offset(lx, ly), Offset(ox, ground),
        color: AppColors.warning.withValues(alpha: 0.6));
    // 物体
    canvas.drawRect(Rect.fromLTWH(ox - 12, oy, 24, oh),
        Paint()..color = AppColors.primary);
    // 影子
    final shadowW = (_shadow / 30 * size.width * 0.6).clamp(6.0, size.width * 0.5);
    canvas.drawRect(Rect.fromLTWH(ox, ground - 4, shadowW, 8),
        Paint()..color = AppColors.chartAxis.withValues(alpha: 0.8));
    LabPaint.label(canvas, '影长 ${Num.f(_shadow, digits: 1)} m',
        Offset(ox + shadowW / 2, ground + 18), color: AppColors.textDim, size: 11, center: true);
  }

  @override
  String get deviceLabel => '影子的形成';
}

/// 眼睛与视力
class EyeModel extends SimModel {
  int _type = 0;
  double _distance = 25;

  static const _types = ['正常眼', '近视眼', '远视眼'];
  /// 晶状体到视网膜的距离约 2 cm
  static const _retina = 2.0;
  /// 睫状体调节时晶状体焦距的范围：[_fMin, _fMax]
  static const _fMin = [1.7, 1.5, 1.9];
  static const _fMax = [2.0, 1.8, 2.2];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '眼睛类型',
          min: 0,
          max: 2,
          value: _type.toDouble(),
          divisions: 3,
          optionLabels: _types,
          step: 1,
        ),
        SimControl(
          key: 'distance',
          label: '物体到眼睛距离',
          min: 15,
          max: 60,
          value: _distance,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'type':
        _type = value.round().clamp(0, 2);
      case 'distance':
        _distance = value;
    }
  }

  /// 焦距为 f 时晶状体到像的距离
  double _imageAt(double f) => 1 / (1 / f - 1 / _distance);

  @override
  SimSnapshot get snapshot {
    final vMax = _imageAt(_fMax[_type]);
    final vMin = _imageAt(_fMin[_type]);
    final pos = vMax < _retina
        ? '视网膜前'
        : (vMin > _retina ? '视网膜后' : '视网膜上');
    return SimSnapshot(
      numbers: {
        'type': _type.toDouble(),
        'distance': _distance,
        'focal': _fMax[_type],
        'image': vMax,
      },
      texts: {
        'position': pos,
        'correction': _type == 1 ? '应佩戴凹透镜' : (_type == 2 ? '应佩戴凸透镜' : '不需要矫正'),
        'conclusion': '${_types[_type]}在 ${Num.f(_distance, digits: 0)} cm 处看物体时，像成在$pos',
        'law': '正常眼的晶状体可调节焦距，使物体成的像总是落在视网膜上',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    const pxPerCm = 30.0;
    final lensX = cx - 30;
    final retinaX = lensX + _retina * pxPerCm;
    // 眼球
    canvas.drawCircle(
        Offset(cx + 4, cy), 50, Paint()..color = AppColors.biology.withValues(alpha: 0.12));
    LabPaint.circle(canvas, Offset(cx + 4, cy), 50, color: AppColors.chartAxis, width: 2.4);
    // 晶状体
    canvas.drawOval(
        Rect.fromLTWH(lensX - 5, cy - 16, 10, 32), Paint()..color = AppColors.info);
    // 视网膜
    LabPaint.rect(canvas, Rect.fromLTWH(retinaX, cy - 26, 6, 52),
        Paint()..color = AppColors.danger);
    LabPaint.label(canvas, '视网膜', Offset(retinaX + 3, cy - 32),
        color: AppColors.danger, size: 10, center: true);
    // 物体
    final ox = size.width * 0.08;
    canvas.drawRect(Rect.fromLTWH(ox - 10, cy - 14, 20, 28),
        Paint()..color = AppColors.warning);
    LabPaint.arrow(canvas, Offset(ox + 14, cy), Offset(lensX - 8, cy),
        color: AppColors.warning, width: 1.8);
    LabPaint.label(canvas, '物体', Offset(ox, cy - 22), color: AppColors.warning, size: 10, center: true);
    // 像：调节范围能覆盖视网膜时画在视网膜上，否则画在视网膜前/后
    final vMax = _imageAt(_fMax[_type]);
    final vMin = _imageAt(_fMin[_type]);
    final double vShow;
    if (vMax < _retina) {
      vShow = vMax;
    } else if (vMin > _retina) {
      vShow = vMin;
    } else {
      vShow = _retina;
    }
    // 偏差在真实尺度上只有零点几厘米，画图时放大一点才看得出来
    final dev = vShow - _retina;
    final devPx = dev.abs() < 0.02
        ? 0.0
        : dev.sign * (14 + dev.abs() * 60);
    final ix = retinaX + devPx;
    canvas.drawCircle(Offset(ix, cy), 8, Paint()..color = AppColors.danger.withValues(alpha: 0.85));
    // 标签放在像的下方，避免压住视网膜
    LabPaint.line(canvas, Offset(ix, cy + 8), Offset(ix, cy + 20),
        color: AppColors.danger.withValues(alpha: 0.7), width: 1.2);
    LabPaint.label(canvas, '像', Offset(ix, cy + 30), color: AppColors.danger, size: 11, center: true);
    // 晶状体到像的连线
    LabPaint.dashed(canvas, Offset(lensX, cy), Offset(ix, cy),
        color: AppColors.danger.withValues(alpha: 0.5), width: 1.2, dash: 4);
    LabPaint.readout(canvas, '眼睛', _types[_type],
        at: Offset(size.width * 0.6, size.height * 0.24), accent: AppColors.primary);
    LabPaint.readout(canvas, '像的位置',
        vMax < _retina
            ? '视网膜前'
            : (vMin > _retina ? '视网膜后' : '视网膜上'),
        at: Offset(size.width * 0.6, size.height * 0.38), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '眼睛与视力';
}

/// 串联电路的规律
class SeriesCircuitModel extends SimModel {
  double _r1 = 10;
  double _r2 = 20;
  double _v = 12;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r1',
          label: '电阻 R₁',
          min: 2,
          max: 50,
          value: _r1,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'r2',
          label: '电阻 R₂',
          min: 2,
          max: 50,
          value: _r2,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'v',
          label: '电源电压',
          min: 3,
          max: 24,
          value: _v,
          unit: 'V',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'r1':
        _r1 = value;
      case 'r2':
        _r2 = value;
      case 'v':
        _v = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final total = _r1 + _r2;
    final i = _v / total;
    return SimSnapshot(
      numbers: {
        'r1': _r1,
        'r2': _r2,
        'v': _v,
        'total': total,
        'current': i,
        'u1': i * _r1,
        'u2': i * _r2,
      },
      texts: {
        'formula': 'I = U/(R₁ + R₂)，U₁ : U₂ = R₁ : R₂',
        'conclusion': '电流 ${Num.f(i, digits: 2)} A，R₁ 分得 '
            '${Num.f(i * _r1, digits: 2)} V，R₂ 分得 ${Num.f(i * _r2, digits: 2)} V',
        'law': '串联电路中电流处处相等，总电压等于各部分电压之和',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.3;
    final x0 = size.width * 0.12;
    final x1 = size.width * 0.88;
    LabPaint.line(canvas, Offset(x0, y), Offset(x1, y), color: AppColors.chartAxis, width: 2);
    // 电源
    LabPaint.line(canvas, Offset(x0, y), Offset(x0, y + 40), color: AppColors.danger, width: 3);
    LabPaint.line(canvas, Offset(x0, y + 44), Offset(x0, y + 52), color: AppColors.chartAxis, width: 3);
    // 电阻
    for (final x in [size.width * 0.4, size.width * 0.66]) {
      final path = Path()..moveTo(x - 22, y);
      for (var i = 0; i < 6; i++) {
        path.lineTo(x - 22 + i * 8, y + (i.isEven ? -9 : 9));
      }
      path.lineTo(x + 22, y);
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    LabPaint.label(canvas, 'R₁', Offset(size.width * 0.4, y + 28),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.label(canvas, 'R₂', Offset(size.width * 0.66, y + 28),
        color: AppColors.textDim, size: 11, center: true);
    final total = _r1 + _r2;
    final i = _v / total;
    LabPaint.readout(canvas, '电流', '${Num.f(i, digits: 2)} A',
        at: Offset(size.width * 0.14, size.height * 0.62), accent: AppColors.warning);
    LabPaint.readout(canvas, 'U₁', '${Num.f(i * _r1, digits: 2)} V',
        at: Offset(size.width * 0.4, size.height * 0.62), accent: AppColors.primary);
    LabPaint.readout(canvas, 'U₂', '${Num.f(i * _r2, digits: 2)} V',
        at: Offset(size.width * 0.66, size.height * 0.62), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '串联电路';
}

/// 并联电路的规律
class ParallelCircuitModel extends SimModel {
  double _r1 = 10;
  double _r2 = 20;
  double _v = 12;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r1',
          label: '支路 1 电阻',
          min: 2,
          max: 50,
          value: _r1,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'r2',
          label: '支路 2 电阻',
          min: 2,
          max: 50,
          value: _r2,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'v',
          label: '电源电压',
          min: 3,
          max: 24,
          value: _v,
          unit: 'V',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'r1':
        _r1 = value;
      case 'r2':
        _r2 = value;
      case 'v':
        _v = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final total = _r1 * _r2 / (_r1 + _r2);
    final i1 = _v / _r1;
    final i2 = _v / _r2;
    return SimSnapshot(
      numbers: {
        'r1': _r1,
        'r2': _r2,
        'v': _v,
        'total': total,
        'i1': i1,
        'i2': i2,
        'current': i1 + i2,
      },
      texts: {
        'formula': 'I = I₁ + I₂，1/R = 1/R₁ + 1/R₂',
        'conclusion': '干路电流 ${Num.f(i1 + i2, digits: 2)} A，两支路电压都是 '
            '${Num.f(_v, digits: 1)} V',
        'law': '并联电路中各支路电压相等，干路电流等于各支路电流之和',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.26;
    final x0 = size.width * 0.14;
    final x1 = size.width * 0.86;
    LabPaint.line(canvas, Offset(x0, y), Offset(x1, y), color: AppColors.chartAxis, width: 2);
    for (final x in [size.width * 0.38, size.width * 0.64]) {
      LabPaint.line(canvas, Offset(x, y), Offset(x, size.height * 0.6),
          color: AppColors.chartAxis, width: 2);
      canvas.drawRect(Rect.fromLTWH(x - 22, size.height * 0.4, 44, 20),
          Paint()..color = AppColors.primary.withValues(alpha: 0.5));
      LabPaint.line(canvas, Offset(x, size.height * 0.46), Offset(x, size.height * 0.6),
          color: AppColors.chartAxis, width: 2);
    }
    LabPaint.line(canvas, Offset(x0, size.height * 0.6), Offset(x1, size.height * 0.6),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(x0, y), Offset(x0, size.height * 0.6),
        color: AppColors.danger, width: 3);
    final i1 = _v / _r1;
    final i2 = _v / _r2;
    LabPaint.readout(canvas, 'I₁', '${Num.f(i1, digits: 2)} A',
        at: Offset(size.width * 0.26, size.height * 0.72), accent: AppColors.primary);
    LabPaint.readout(canvas, 'I₂', '${Num.f(i2, digits: 2)} A',
        at: Offset(size.width * 0.52, size.height * 0.72), accent: AppColors.info);
    LabPaint.readout(canvas, '干路 I', '${Num.f(i1 + i2, digits: 2)} A',
        at: Offset(size.width * 0.78, size.height * 0.72), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '并联电路';
}

/// 电能与电能表
class EnergyMeterModel extends SimModel {
  double _power = 1000;
  double _hours = 2;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'power',
          label: '用电器功率',
          min: 100,
          max: 3000,
          value: _power,
          unit: 'W',
          step: 100,
        ),
        SimControl(
          key: 'hours',
          label: '使用时间',
          min: 0.5,
          max: 24,
          value: _hours,
          unit: 'h',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'power':
        _power = value;
      case 'hours':
        _hours = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final j = _power * _hours * 3600;
    final kwh = _power * _hours / 1000;
    return SimSnapshot(
      numbers: {
        'power': _power,
        'hours': _hours,
        'energy': kwh,
        'joule': j,
      },
      texts: {
        'formula': 'W = Pt，1 kW·h = 3.6×10^6 J',
        'conclusion': '消耗电能 ${Num.f(kwh, digits: 2)} kW·h，即 '
            '${Num.f(j / 1e6, digits: 2)}×10^6 J',
        'law': '电能表用 kW·h（度）计量消耗的电能，1 度电等于 3.6×10^6 J',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final x = size.width * 0.5;
    final y = size.height * 0.42;
    canvas.drawRect(Rect.fromLTWH(x - 80, y - 46, 160, 92),
        Paint()..color = AppColors.bgElevated);
    LabPaint.rect(canvas, Rect.fromLTWH(x - 80, y - 46, 160, 92),
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    final kwh = _power * _hours / 1000;
    LabPaint.label(canvas, '${Num.f(kwh, digits: 2)} kW·h', Offset(x, y - 8),
        color: AppColors.warning, size: 22, center: true);
    LabPaint.label(canvas, '电能表示数', Offset(x, y + 22),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '用电器功率', '${Num.f(_power, digits: 0)} W',
        at: Offset(size.width * 0.08, size.height * 0.76), accent: AppColors.primary);
    LabPaint.readout(canvas, '使用时间', '${Num.f(_hours, digits: 1)} h',
        at: Offset(size.width * 0.5, size.height * 0.76), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '电能表';
}

/// 力的三要素
class ForceElementModel extends SimModel {
  double _magnitude = 10;
  double _direction = 0;
  double _point = 50;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'magnitude',
          label: '力的大小',
          min: 1,
          max: 50,
          value: _magnitude,
          unit: 'N',
          step: 1,
        ),
        SimControl(
          key: 'direction',
          label: '力的方向',
          min: 0,
          max: 360,
          value: _direction,
          unit: '°',
          step: 15,
        ),
        SimControl(
          key: 'point',
          label: '作用点位置',
          min: 0,
          max: 100,
          value: _point,
          unit: '%',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'magnitude':
        _magnitude = value;
      case 'direction':
        _direction = value;
      case 'point':
        _point = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'magnitude': _magnitude,
        'direction': _direction,
        'point': _point,
      },
      texts: {
        'formula': '力的三要素：大小、方向、作用点',
        'conclusion': '力的大小 ${Num.f(_magnitude, digits: 0)} N，方向 ${Num.f(_direction, digits: 0)}°，'
            '作用点在物体的 ${Num.f(_point, digits: 0)}% 处',
        'law': '力是物体对物体的作用，作用效果由大小、方向和作用点共同决定',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final bx = size.width * 0.12;
    final bw = size.width * 0.76;
    final by = size.height * 0.62;
    canvas.drawRect(Rect.fromLTWH(bx, by, bw, 26),
        Paint()..color = AppColors.primary.withValues(alpha: 0.35));
    final px = bx + bw * _point / 100;
    final a = _direction * math.pi / 180;
    final len = size.height * 0.22;
    LabPaint.arrow(canvas, Offset(px, by), Offset(px + len * math.cos(a), by - len * math.sin(a)),
        color: AppColors.danger, width: 3);
    LabPaint.circle(canvas, Offset(px, by), 5, color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '作用点', Offset(px, by + 40),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '力的大小', '${Num.f(_magnitude, digits: 0)} N',
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.danger);
    LabPaint.readout(canvas, '方向', '${Num.f(_direction, digits: 0)}°',
        at: Offset(size.width * 0.1, size.height * 0.3), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '力的三要素';
}

/// 重力与质量
class GravityModel extends SimModel {
  double _mass = 2;
  double _g = 9.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '质量 m',
          min: 0.1,
          max: 100,
          value: _mass,
          unit: 'kg',
          step: 0.1,
        ),
        SimControl(
          key: 'g',
          label: '重力加速度 g',
          min: 1.6,
          max: 24.8,
          value: _g,
          unit: 'm/s²',
          step: 0.2,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'mass':
        _mass = value;
      case 'g':
        _g = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final w = _mass * _g;
    return SimSnapshot(
      numbers: {'mass': _mass, 'g': _g, 'weight': w},
      texts: {
        'formula': 'G = mg',
        'conclusion': '重力为 ${Num.f(w, digits: 1)} N，'
            '${_mass == 1 ? '质量 1 kg 的物体重力约为 10 N' : '重力与质量成正比'}',
        'law': '质量是物体所含物质的多少，与位置无关；重力随位置变化，质量不变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.36;
    final r = 20 + _mass * 2;
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = AppColors.primary);
    LabPaint.arrow(canvas, Offset(cx, cy + r), Offset(cx, cy + r + 60),
        color: AppColors.danger, width: 3);
    LabPaint.label(canvas, 'G=${Num.f(_mass * _g, digits: 1)}N', Offset(cx + 14, cy + r + 30),
        color: AppColors.danger, size: 12, left: true);
    LabPaint.readout(canvas, '质量', '${Num.f(_mass, digits: 1)} kg',
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.primary);
    LabPaint.readout(canvas, 'g', '${Num.f(_g, digits: 1)} m/s²',
        at: Offset(size.width * 0.1, size.height * 0.28), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '重力与质量';
}

/// 弹簧测力计与弹力
class SpringScaleModel extends SimModel {
  double _force = 5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'force',
          label: '拉力',
          min: 0,
          max: 20,
          value: _force,
          unit: 'N',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'force') _force = value;
  }

  @override
  SimSnapshot get snapshot {
    const k = 20.0;
    final ext = _force / k;
    return SimSnapshot(
      numbers: {'force': _force, 'extension': ext},
      texts: {
        'formula': 'F = kx',
        'conclusion': '弹簧伸长 ${Num.f(ext, digits: 3)} m，测力计示数 '
            '${Num.f(_force, digits: 1)} N',
        'law': '在弹性限度内，弹簧的伸长量与所受拉力成正比',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final x = size.width * 0.3;
    final top = size.height * 0.16;
    final bottom = size.height * 0.78;
    canvas.drawRect(Rect.fromLTWH(x - 26, top, 52, bottom - top),
        Paint()..color = AppColors.bgElevated);
    LabPaint.rect(canvas, Rect.fromLTWH(x - 26, top, 52, bottom - top),
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    // 刻度
    for (var i = 0; i <= 10; i++) {
      final y = bottom - 12 - i * (bottom - top - 30) / 10;
      LabPaint.line(canvas, Offset(x - 18, y), Offset(x - 4, y),
          color: AppColors.textFaint, width: 1);
    }
    // 指针
    final py = bottom - 12 - _force / 20 * (bottom - top - 30);
    LabPaint.line(canvas, Offset(x - 22, py), Offset(x + 22, py),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '${Num.f(_force, digits: 1)} N', Offset(x + 30, py),
        color: AppColors.danger, size: 12, left: true);
    // 弹簧
    final path = Path()..moveTo(x + 40, top + 10);
    for (var i = 0; i < 8; i++) {
      path.lineTo(x + 40 + (i.isEven ? 8 : -8), top + 20 + i * 8);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  String get deviceLabel => '弹簧测力计';
}

/// 平均速度
class AverageSpeedModel extends SimModel {
  double _s1 = 30;
  double _t1 = 10;
  double _s2 = 60;
  double _t2 = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 's1',
          label: '前段路程 s₁',
          min: 0,
          max: 200,
          value: _s1,
          unit: 'm',
          step: 10,
        ),
        SimControl(
          key: 't1',
          label: '前段时间 t₁',
          min: 1,
          max: 60,
          value: _t1,
          unit: 's',
          step: 1,
        ),
        SimControl(
          key: 's2',
          label: '后段路程 s₂',
          min: 0,
          max: 200,
          value: _s2,
          unit: 'm',
          step: 10,
        ),
        SimControl(
          key: 't2',
          label: '后段时间 t₂',
          min: 1,
          max: 60,
          value: _t2,
          unit: 's',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 's1':
        _s1 = value;
      case 't1':
        _t1 = value;
      case 's2':
        _s2 = value;
      case 't2':
        _t2 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final s = _s1 + _s2;
    final t = _t1 + _t2;
    final v = s / t;
    final v1 = _s1 / _t1;
    final v2 = _s2 / _t2;
    return SimSnapshot(
      numbers: {
        's1': _s1,
        't1': _t1,
        's2': _s2,
        't2': _t2,
        'v': v,
        'v1': v1,
        'v2': v2,
      },
      texts: {
        'formula': 'v = (s₁ + s₂)/(t₁ + t₂)',
        'conclusion': '全程平均速度 ${Num.f(v, digits: 2)} m/s，'
            '它与两段的平均速度 ${Num.f(v1, digits: 2)} m/s 和 ${Num.f(v2, digits: 2)} m/s 都不相等',
        'law': '平均速度必须用总路程除以总时间，不能用两段速度直接取平均',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(size.width * 0.12, size.height * 0.2,
        size.width * 0.76, size.height * 0.44);
    LabPaint.axes(canvas, chart, xLabel: 't / s', yLabel: 'v / (m/s)');
    final v1 = _s1 / _t1;
    final v2 = _s2 / _t2;
    final vmax = math.max(v1, v2) * 1.2;
    final p1 = Offset(chart.left, chart.bottom - chart.height * v1 / vmax);
    final p2 = Offset(chart.center.dx, chart.bottom - chart.height * v2 / vmax);
    LabPaint.polyline(canvas, [p1, p2], color: AppColors.primary);
    LabPaint.label(canvas, 'v₁=${Num.f(v1, digits: 1)}', Offset(p1.dx + 20, p1.dy - 10),
        color: AppColors.primary, size: 11, left: true);
    LabPaint.label(canvas, 'v₂=${Num.f(v2, digits: 1)}', Offset(p2.dx + 20, p2.dy - 10),
        color: AppColors.primary, size: 11, left: true);
    LabPaint.readout(canvas, '全程平均速度', '${Num.f((_s1 + _s2) / (_t1 + _t2), digits: 2)} m/s',
        at: Offset(size.width * 0.2, size.height * 0.74), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '平均速度';
}

/// 热传递的三种方式
class HeatTransferModel extends SimModel {
  int _method = 0;

  static const _names = ['传导', '对流', '辐射'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'method',
          label: '热传递方式',
          min: 0,
          max: 2,
          value: _method.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'method') _method = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    const speed = [1.0, 8.0, 300.0];
    return SimSnapshot(
      numbers: {'method': _method.toDouble(), 'speed': speed[_method]},
      texts: {
        'name': _names[_method],
        'conclusion': _method == 0
            ? '传导需要靠固体中间物质，不发生物质迁移'
            : (_method == 1
                ? '对流靠液体或气体流动传热，会发生物质迁移'
                : '辐射不需要介质，真空中也能传热，是最快的'),
        'law': '热传递有传导、对流和辐射三种方式，其中辐射不需要介质',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    if (_method == 0) {
      // 传导
      for (var i = 0; i < 6; i++) {
        canvas.drawRect(Rect.fromLTWH(size.width * 0.2 + i * 42, cy - 20, 34, 40),
            Paint()..color = AppColors.danger.withValues(alpha: 0.2 + i * 0.12));
      }
    } else if (_method == 1) {
      // 对流
      LabPaint.beaker(canvas, Rect.fromLTWH(cx - 50, cy - 50, 100, 110),
          fillRatio: 0.7, liquid: AppColors.info);
      for (var i = 0; i < 5; i++) {
        final a = i * 1.3;
        final r = 28.0;
        final p = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
        LabPaint.circle(canvas, p, 5, color: AppColors.info, fill: true);
      }
    } else {
      // 辐射
      canvas.drawCircle(Offset(cx - 60, cy), 18, Paint()..color = AppColors.warning);
      for (var i = 0; i < 5; i++) {
        LabPaint.arrow(canvas, Offset(cx - 34, cy - 26 + i * 13),
            Offset(cx + 46, cy - 26 + i * 13), color: AppColors.warning, width: 2);
      }
    }
    LabPaint.label(canvas, _names[_method], Offset(cx, size.height * 0.82),
        color: AppColors.primary, size: 16, center: true);
  }

  @override
  String get deviceLabel => '热传递';
}

/// 热平衡方程
class HeatBalanceModel extends SimModel {
  double _m1 = 100;
  double _c1 = 4200;
  double _t1 = 80;
  double _m2 = 200;
  double _c2 = 4200;
  double _t2 = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm1',
          label: '热水质量 m₁',
          min: 50,
          max: 500,
          value: _m1,
          unit: 'g',
          step: 50,
        ),
        SimControl(
          key: 't1',
          label: '热水温度 t₁',
          min: 40,
          max: 100,
          value: _t1,
          unit: '°C',
          step: 5,
        ),
        SimControl(
          key: 'm2',
          label: '冷水质量 m₂',
          min: 50,
          max: 500,
          value: _m2,
          unit: 'g',
          step: 50,
        ),
        SimControl(
          key: 't2',
          label: '冷水温度 t₂',
          min: 0,
          max: 40,
          value: _t2,
          unit: '°C',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm1':
        _m1 = value;
      case 'c1':
        _c1 = value;
      case 't1':
        _t1 = value;
      case 'm2':
        _m2 = value;
      case 'c2':
        _c2 = value;
      case 't2':
        _t2 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final h1 = _m1 * _c1;
    final h2 = _m2 * _c2;
    final t = (h1 * _t1 + h2 * _t2) / (h1 + h2);
    return SimSnapshot(
      numbers: {
        'm1': _m1,
        't1': _t1,
        'm2': _m2,
        't2': _t2,
        'temperature': t,
        'q1': h1 * (_t1 - t),
      },
      texts: {
        'formula': 'Q吸 = Q放，m₁c₁(t₁ − t) = m₂c₂(t − t₂)',
        'conclusion': '混合后温度为 ${Num.f(t, digits: 1)} °C',
        'law': '在不考虑热量损失时，热量总是从高温物体传向低温物体直至温度相同',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.76;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 60, size.height * 0.32, 120, baseY - size.height * 0.32),
        fillRatio: 0.6, liquid: AppColors.danger);
    LabPaint.readout(canvas, '热水 m₁t₁', '${Num.f(_m1, digits: 0)} g · ${Num.f(_t1, digits: 0)} °C',
        at: Offset(size.width * 0.08, size.height * 0.14), accent: AppColors.danger);
    LabPaint.readout(canvas, '冷水 m₂t₂', '${Num.f(_m2, digits: 0)} g · ${Num.f(_t2, digits: 0)} °C',
        at: Offset(size.width * 0.08, size.height * 0.28), accent: AppColors.info);
    final t = (_m1 * _c1 * _t1 + _m2 * _c2 * _t2) / (_m1 * _c1 + _m2 * _c2);
    LabPaint.readout(canvas, '混合温度', '${Num.f(t, digits: 1)} °C',
        at: Offset(size.width * 0.6, size.height * 0.14), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '热平衡';
}

/// 梁的弯曲与材料强度
class BeamModel extends SimModel {
  double _length = 2;
  double _load = 20;
  int _material = 0;

  static const _names = ['松木', '钢', '塑料'];
  static const _stiffness = [1.0, 6.0, 0.6];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'length',
          label: '梁的长度',
          min: 0.5,
          max: 4,
          value: _length,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'load',
          label: '悬挂重物',
          min: 0,
          max: 100,
          value: _load,
          unit: 'N',
          step: 5,
        ),
        SimControl(
          key: 'material',
          label: '材料',
          min: 0,
          max: 2,
          value: _material.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'length':
        _length = value;
      case 'load':
        _load = value;
      case 'material':
        _material = value.round().clamp(0, 2);
    }
  }

  @override
  SimSnapshot get snapshot {
    final d = _deflection;
    return SimSnapshot(
      numbers: {
        'length': _length,
        'load': _load,
        'material': _material.toDouble(),
        'deflection': d,
      },
      texts: {
        'formula': '变形量与 L³ 成正比，与材料刚度成反比',
        'conclusion': '${_names[_material]}梁的弯曲量约 ${Num.f(d * 100, digits: 1)} cm，'
            '${d > 0.2 ? '弯曲明显，跨度太大' : '结构比较牢固'}',
        'law': '梁越长越容易弯曲，同样的跨度下钢材比木料更结实',
      },
    );
  }

  /// 梁的弯曲量（m）
  double get _deflection =>
      _load * math.pow(_length, 3) / (48 * _stiffness[_material] * 10);

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final y = size.height * 0.3;
    final w = size.width * 0.6;
    final d = _deflection;
    // 视觉放大：把米换算成像素，使弯曲看得出来
    final sag = (d * 150).clamp(0.0, 110.0);
    final path = Path()..moveTo(cx - w / 2, y);
    path.quadraticBezierTo(cx, y + sag * 2, cx + w / 2, y);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    // 未变形的参考线
    LabPaint.dashed(canvas, Offset(cx - w / 2, y), Offset(cx + w / 2, y),
        color: AppColors.textFaint, width: 1.2, dash: 6);
    // 支座
    for (final x in [cx - w / 2, cx + w / 2]) {
      LabPaint.line(canvas, Offset(x, y + 6), Offset(x, y + 40),
          color: AppColors.chartAxis, width: 3);
    }
    // 悬挂重物：挂在梁的变形处
    final bx = cx + w / 2 - 40;
    final t = (bx - (cx - w / 2)) / w;
    final by = y + 4 * sag * t * (1 - t);
    LabPaint.line(canvas, Offset(bx, by), Offset(bx, by + 26),
        color: AppColors.chartAxis, width: 1.4);
    canvas.drawRect(Rect.fromLTWH(bx - 14, by + 26, 28, 24),
        Paint()..color = AppColors.danger);
    LabPaint.label(canvas, '${Num.f(_load, digits: 0)}N', Offset(bx, by + 38),
        color: AppColors.bg, size: 10, center: true);
    LabPaint.readout(canvas, '弯曲量', '${Num.f(d * 100, digits: 1)} cm',
        at: Offset(size.width * 0.1, size.height * 0.78), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '梁的弯曲';
}

/// 重心与稳定性
class CenterOfMassModel extends SimModel {
  double _tilt = 0;
  double _base = 40;
  double _height = 30;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'tilt',
          label: '倾角',
          min: 0,
          max: 40,
          value: _tilt,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'base',
          label: '底面宽度',
          min: 10,
          max: 100,
          value: _base,
          unit: 'cm',
          step: 5,
        ),
        SimControl(
          key: 'height',
          label: '重心高度',
          min: 5,
          max: 80,
          value: _height,
          unit: 'cm',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'tilt':
        _tilt = value;
      case 'base':
        _base = value;
      case 'height':
        _height = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final limit = math.atan(_base / 2 / _height) * 180 / math.pi;
    final stable = _tilt < limit;
    return SimSnapshot(
      numbers: {
        'tilt': _tilt,
        'base': _base,
        'height': _height,
        'limit': limit,
      },
      texts: {
        'state': stable ? '稳定' : '倾倒',
        'conclusion': '最大不倾倒倾角约 ${Num.f(limit, digits: 1)}°，'
            '当前 ${Num.f(_tilt, digits: 0)}° 时物体${stable ? '保持稳定' : '会倾倒'}',
        'law': '底面越宽、重心越低，物体越稳定',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.78;
    final a = _tilt * math.pi / 180;
    final h = size.height * 0.004 * _height;
    final b = size.height * 0.004 * _base;
    final top = Offset(cx + math.sin(a) * h, baseY - math.cos(a) * h);
    canvas.drawRect(Rect.fromLTWH(cx - b, baseY - 8, b * 2, 10),
        Paint()..color = AppColors.chartAxis);
    LabPaint.line(canvas, Offset(cx, baseY), top, color: AppColors.primary, width: 8);
    // 重心
    final com = Offset(cx + math.sin(a) * h * 0.5, baseY - math.cos(a) * h * 0.5);
    LabPaint.circle(canvas, com, 7, color: AppColors.danger, fill: true);
    LabPaint.label(canvas, '重心', Offset(com.dx + 14, com.dy),
        color: AppColors.danger, size: 11, left: true);
    // 重力
    LabPaint.arrow(canvas, com, com + const Offset(0, 34),
        color: AppColors.danger, width: 2);
    LabPaint.readout(canvas, '状态', _tilt < math.atan(_base / 2 / _height) * 180 / math.pi ? '稳定' : '倾倒',
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '重心与稳定';
}

/// 闭合电路的欧姆定律（含电源内阻）
class SourceCircuitModel extends SimModel {
  double _emf = 12;
  double _r = 1;
  double _load = 10;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'emf',
          label: '电源电动势',
          min: 3,
          max: 24,
          value: _emf,
          unit: 'V',
          step: 0.5,
        ),
        SimControl(
          key: 'r',
          label: '电源内阻 r',
          min: 0,
          max: 5,
          value: _r,
          unit: 'Ω',
          step: 0.5,
        ),
        SimControl(
          key: 'load',
          label: '外电路电阻 R',
          min: 1,
          max: 50,
          value: _load,
          unit: 'Ω',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'emf':
        _emf = value;
      case 'r':
        _r = value;
      case 'load':
        _load = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final i = _emf / (_load + _r);
    final u = i * _load;
    return SimSnapshot(
      numbers: {
        'emf': _emf,
        'r': _r,
        'load': _load,
        'current': i,
        'terminal': u,
      },
      texts: {
        'formula': 'I = E/(R + r)，U路端 = E − Ir',
        'conclusion': '电流 ${Num.f(i, digits: 2)} A，路端电压 ${Num.f(u, digits: 2)} V',
        'law': '电源有内阻时，路端电压小于电动势，外电路电阻越大电流越小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final i = _emf / (_load + _r);
    final u = i * _load;
    LabPaint.readout(canvas, '电动势 E', '${Num.f(_emf, digits: 1)} V',
        at: Offset(size.width * 0.08, size.height * 0.14), accent: AppColors.danger);
    LabPaint.readout(canvas, '路端电压', '${Num.f(u, digits: 2)} V',
        at: Offset(size.width * 0.08, size.height * 0.3), accent: AppColors.warning);
    LabPaint.readout(canvas, '电流 I', '${Num.f(i, digits: 2)} A',
        at: Offset(size.width * 0.08, size.height * 0.46), accent: AppColors.primary);
    // 电源符号
    final cx = size.width * 0.7;
    final cy = size.height * 0.44;
    canvas.drawRect(Rect.fromLTWH(cx - 40, cy - 34, 80, 68),
        Paint()..color = AppColors.danger.withValues(alpha: 0.15));
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 40, cy - 34, 80, 68),
        Paint()
          ..color = AppColors.danger
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    LabPaint.label(canvas, '电源', Offset(cx, cy - 20), color: AppColors.danger, size: 11, center: true);
    LabPaint.label(canvas, 'r=${Num.f(_r, digits: 1)}Ω', Offset(cx, cy + 12),
        color: AppColors.textDim, size: 11, center: true);
  }

  @override
  String get deviceLabel => '闭合电路';
}

/// 电阻的串并联等效
class EquivalentResistanceModel extends SimModel {
  double _r1 = 10;
  double _r2 = 20;
  int _mode = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'r1',
          label: 'R₁',
          min: 2,
          max: 50,
          value: _r1,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'r2',
          label: 'R₂',
          min: 2,
          max: 50,
          value: _r2,
          unit: 'Ω',
          step: 1,
        ),
        SimControl(
          key: 'mode',
          label: '连接方式',
          min: 0,
          max: 1,
          value: _mode.toDouble(),
          divisions: 2,
          optionLabels: const ['串联', '并联'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'r1':
        _r1 = value;
      case 'r2':
        _r2 = value;
      case 'mode':
        _mode = value.round().clamp(0, 1);
    }
  }

  @override
  SimSnapshot get snapshot {
    final eq = _mode == 0 ? _r1 + _r2 : _r1 * _r2 / (_r1 + _r2);
    return SimSnapshot(
      numbers: {
        'r1': _r1,
        'r2': _r2,
        'mode': _mode.toDouble(),
        'equivalent': eq,
      },
      texts: {
        'formula': _mode == 0 ? 'R = R₁ + R₂' : '1/R = 1/R₁ + 1/R₂',
        'conclusion': '等效电阻为 ${Num.f(eq, digits: 2)} Ω，'
            '${_mode == 0 ? '串联后电阻变大' : '并联后电阻变小'}',
        'law': '串联电阻之和大于任一分电阻，并联等效电阻小于任一分电阻',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    if (_mode == 0) {
      LabPaint.line(canvas, Offset(size.width * 0.12, cy), Offset(size.width * 0.88, cy),
          color: AppColors.chartAxis, width: 2);
      for (final x in [size.width * 0.34, size.width * 0.66]) {
        final path = Path()..moveTo(x - 20, cy);
        for (var i = 0; i < 6; i++) {
          path.lineTo(x - 20 + i * 8, cy + (i.isEven ? -9 : 9));
        }
        path.lineTo(x + 20, cy);
        canvas.drawPath(
          path,
          Paint()
            ..color = AppColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    } else {
      for (final x in [size.width * 0.34, size.width * 0.66]) {
        LabPaint.line(canvas, Offset(x, cy - 40), Offset(x, cy + 40),
            color: AppColors.chartAxis, width: 2);
        canvas.drawRect(Rect.fromLTWH(x - 20, cy - 12, 40, 24),
            Paint()..color = AppColors.primary.withValues(alpha: 0.5));
      }
      LabPaint.line(canvas, Offset(size.width * 0.34, cy - 40), Offset(size.width * 0.66, cy - 40),
          color: AppColors.chartAxis, width: 2);
      LabPaint.line(canvas, Offset(size.width * 0.34, cy + 40), Offset(size.width * 0.66, cy + 40),
          color: AppColors.chartAxis, width: 2);
    }
    LabPaint.readout(canvas, '等效电阻',
        '${Num.f(_mode == 0 ? _r1 + _r2 : _r1 * _r2 / (_r1 + _r2), digits: 2)} Ω',
        at: Offset(size.width * 0.3, size.height * 0.7), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '等效电阻';
}

/// 带电粒子在匀强电场中的运动
class ChargeMotionModel extends SimModel {
  double _u = 12;
  double _d = 0.2;
  double _q = 2;
  double _m = 1;
  double _v0 = 4;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'u',
          label: '板间电压 U',
          min: 3,
          max: 300,
          value: _u,
          unit: 'V',
          step: 1,
        ),
        SimControl(
          key: 'd',
          label: '板间距离 d',
          min: 0.05,
          max: 1,
          value: _d,
          unit: 'm',
          step: 0.05,
        ),
        SimControl(
          key: 'q',
          label: '电荷量 q',
          min: 0.5,
          max: 10,
          value: _q,
          unit: '×10^-6 C',
          step: 0.5,
        ),
        SimControl(
          key: 'm',
          label: '质量 m',
          min: 0.5,
          max: 10,
          value: _m,
          unit: '×10^-9 kg',
          step: 0.5,
        ),
        SimControl(
          key: 'v0',
          label: '初速度 v0',
          min: 0,
          max: 20,
          value: _v0,
          unit: 'm/s',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'u':
        _u = value;
      case 'd':
        _d = value;
      case 'q':
        _q = value;
      case 'm':
        _m = value;
      case 'v0':
        _v0 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final e = _u / _d;
    final a = _q * 1e-6 * e / (_m * 1e-9);
    final t = _d / math.max(0.01, _v0);
    final y = 0.5 * a * t * t;
    return SimSnapshot(
      numbers: {
        'u': _u,
        'd': _d,
        'q': _q,
        'm': _m,
        'v0': _v0,
        'field': e,
        'acceleration': a,
        'deflection': y,
      },
      texts: {
        'formula': 'E = U/d，F = qE，a = qE/m',
        'conclusion': '场强 ${Num.f(e, digits: 1)} V/m，加速度 '
            '${Num.f(a, digits: 1)} m/s²，偏转 ${Num.f(y, digits: 3)} m',
        'law': '带电粒子在匀强电场中做类平抛运动，水平方向匀速、竖直方向匀加速',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final x0 = size.width * 0.2;
    final x1 = size.width * 0.8;
    final cy = size.height * 0.4;
    // 极板
    LabPaint.line(canvas, Offset(x0, cy - 50), Offset(x0, cy + 50),
        color: AppColors.danger, width: 4);
    LabPaint.line(canvas, Offset(x1, cy - 50), Offset(x1, cy + 50),
        color: AppColors.info, width: 4);
    // 粒子轨迹
    final e = _u / _d;
    final a = _q * 1e-6 * e / (_m * 1e-9);
    final path = Path();
    for (var i = 0; i <= 30; i++) {
      final t = i * 0.04;
      final px = x0 + 20 + t * _v0 * 14;
      final py = cy + 0.5 * a * t * t * 2;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    LabPaint.label(canvas, 'E=${Num.f(e, digits: 1)} V/m', Offset((x0 + x1) / 2, cy - 66),
        color: AppColors.warning, size: 12, center: true);
  }

  @override
  String get deviceLabel => '带电粒子偏转';
}

/// 一维碰撞中的动量守恒
class CollisionModel extends SimModel {
  double _m1 = 1;
  double _v1 = 4;
  double _m2 = 2;
  double _v2 = -1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm1',
          label: 'm₁',
          min: 0.5,
          max: 10,
          value: _m1,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'v1',
          label: 'v₁',
          min: -20,
          max: 20,
          value: _v1,
          unit: 'm/s',
          step: 0.5,
        ),
        SimControl(
          key: 'm2',
          label: 'm₂',
          min: 0.5,
          max: 10,
          value: _m2,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'v2',
          label: 'v₂',
          min: -20,
          max: 20,
          value: _v2,
          unit: 'm/s',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm1':
        _m1 = value;
      case 'v1':
        _v1 = value;
      case 'm2':
        _m2 = value;
      case 'v2':
        _v2 = value;
    }
  }

  @override
 SimSnapshot get snapshot {
    final p1 = _m1 * _v1;
    final p2 = _m2 * _v2;
    final keBefore = 0.5 * _m1 * _v1 * _v1 + 0.5 * _m2 * _v2 * _v2;
    // 弹性碰撞
    final p = p1 + p2;
    final v1n = ((_m1 - _m2) * _v1 + 2 * _m2 * _v2) / (_m1 + _m2);
    final v2n = ((_m2 - _m1) * _v2 + 2 * _m1 * _v1) / (_m1 + _m2);
    final keAfter = 0.5 * _m1 * v1n * v1n + 0.5 * _m2 * v2n * v2n;
    return SimSnapshot(
      numbers: {
        'm1': _m1,
        'v1': _v1,
        'm2': _m2,
        'v2': _v2,
        'momentum': p,
        'v1n': v1n,
        'v2n': v2n,
        'keBefore': keBefore,
        'keAfter': keAfter,
      },
      texts: {
        'formula': 'm₁v₁ + m₂v₂ = m₁v₁′ + m₂v₂′',
        'conclusion': '碰撞前总动量 ${Num.f(p, digits: 2)} kg·m/s，碰撞后速度分别为 '
            '${Num.f(v1n, digits: 2)} m/s 和 ${Num.f(v2n, digits: 2)} m/s',
        'law': '系统不受外力时总动量守恒，弹性碰撞中总动能也保持不变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.5;
    final scale = 12.0;
    canvas.drawCircle(Offset(size.width * 0.32 - _v1 * scale, y), 14,
        Paint()..color = AppColors.primary);
    canvas.drawCircle(Offset(size.width * 0.68 - _v2 * scale, y), 18,
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, 'm₁', Offset(size.width * 0.32 - _v1 * scale, y + 32),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.label(canvas, 'm₂', Offset(size.width * 0.68 - _v2 * scale, y + 36),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '总动量',
        '${Num.f(_m1 * _v1 + _m2 * _v2, digits: 2)} kg·m/s',
        at: Offset(size.width * 0.3, size.height * 0.14), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '碰撞与动量';
}

/// 万有引力定律
class GravityLawModel extends SimModel {
  double _m1 = 6e24;
  double _m2 = 1;
  double _r = 6.4e6;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm2',
          label: '物体质量 m₂',
          min: 0.5,
          max: 1000,
          value: _m2,
          unit: 'kg',
          step: 0.5,
        ),
        SimControl(
          key: 'r',
          label: '距离 r',
          min: 1e6,
          max: 2e7,
          value: _r,
          unit: 'm',
          step: 1e6,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm1':
        _m1 = value;
      case 'm2':
        _m2 = value;
      case 'r':
        _r = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    const g = 6.67e-11;
    final f = g * _m1 * _m2 / (_r * _r);
    return SimSnapshot(
      numbers: {
        'm1': _m1,
        'm2': _m2,
        'r': _r,
        'force': f,
        'g': f / _m2,
      },
      texts: {
        'formula': 'F = G m₁m₂/r²',
        'conclusion': '万有引力约 ${Num.f(f, digits: 1)} N，'
            '此时重力加速度约 ${Num.f(f / _m2, digits: 1)} m/s²',
        'law': '任何两个物体之间都存在相互吸引的力，引力大小与质量乘积成正比、与距离平方成反比',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    canvas.drawCircle(Offset(cx, cy), 34, Paint()..color = AppColors.info);
    LabPaint.label(canvas, '地球', Offset(cx, cy), color: AppColors.bg, size: 12, center: true);
    final px = cx + 150;
    canvas.drawCircle(Offset(px, cy), 12, Paint()..color = AppColors.warning);
    LabPaint.label(canvas, 'm₂', Offset(px, cy + 26), color: AppColors.textDim, size: 11, center: true);
    LabPaint.arrow(canvas, Offset(px - 14, cy), Offset(cx + 40, cy),
        color: AppColors.danger, width: 2);
    LabPaint.arrow(canvas, Offset(cx + 40, cy), Offset(px - 14, cy),
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, 'r', Offset((cx + px) / 2, cy - 10),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '万有引力',
        '${Num.f(6.67e-11 * _m1 * _m2 / (_r * _r), digits: 1)} N',
        at: Offset(size.width * 0.6, size.height * 0.2), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '万有引力';
}

/// 全反射与光导纤维
class TotalReflectionModel extends SimModel {
  double _angle = 60;
  double _n2 = 1.0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'angle',
          label: '入射角',
          min: 0,
          max: 90,
          value: _angle,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'n2',
          label: '介质折射率 n₂',
          min: 1,
          max: 1.6,
          value: _n2,
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'angle':
        _angle = value;
      case 'n2':
        _n2 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final critical = math.asin(_n2 / 1.5) * 180 / math.pi;
    final tir = _angle >= critical;
    return SimSnapshot(
      numbers: {
        'angle': _angle,
        'n2': _n2,
        'critical': critical,
      },
      texts: {
        'state': tir ? '发生全反射' : '发生折射',
        'conclusion': '临界角约 ${Num.f(critical, digits: 1)}°，当前入射角 '
            '${Num.f(_angle, digits: 0)}° 时${tir ? '发生全反射' : '仍有折射光'}',
        'law': '光从光密介质射向光疏介质时，入射角大于临界角就发生全反射',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    LabPaint.line(canvas, Offset(cx - 120, cy), Offset(cx + 130, cy),
        color: AppColors.chartAxis, width: 2);
    final a = _angle * math.pi / 180;
    final tir = _angle >= math.asin(_n2 / 1.5) * 180 / math.pi;
    LabPaint.arrow(canvas, Offset(cx - 110, cy + 90),
        Offset(cx - 110 + 120 * math.cos(a), cy + 90 - 120 * math.sin(a)),
        color: AppColors.warning, width: 2.4);
    if (tir) {
      LabPaint.arrow(canvas, Offset(cx, cy),
          Offset(cx - 120 * math.cos(a), cy - 120 * math.sin(a)),
          color: AppColors.danger, width: 2.4);
    } else {
      final r = math.asin(math.sin(a) / _n2);
      LabPaint.arrow(canvas, Offset(cx, cy),
          Offset(cx + 120 * math.cos(r), cy - 120 * math.sin(r)),
          color: AppColors.info, width: 2.4);
    }
    LabPaint.label(canvas, '空气/玻璃界面', Offset(cx + 40, cy + 22),
        color: AppColors.textDim, size: 10, left: true);
    LabPaint.readout(canvas, '状态',
        _angle >= math.asin(_n2 / 1.5) * 180 / math.pi ? '全反射' : '折射',
        at: Offset(size.width * 0.68, size.height * 0.2), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '全反射';
}

/// 机械波
class WaveModel extends SimModel {
  double _f = 2;
  double _wavelength = 1.5;
  double _amplitude = 1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'f',
          label: '频率 f',
          min: 0.5,
          max: 20,
          value: _f,
          unit: 'Hz',
          step: 0.5,
        ),
        SimControl(
          key: 'wavelength',
          label: '波长 λ',
          min: 0.5,
          max: 10,
          value: _wavelength,
          unit: 'm',
          step: 0.1,
        ),
        SimControl(
          key: 'amplitude',
          label: '振幅',
          min: 0.2,
          max: 5,
          value: _amplitude,
          unit: 'cm',
          step: 0.2,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'f':
        _f = value;
      case 'wavelength':
        _wavelength = value;
      case 'amplitude':
        _amplitude = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final v = _f * _wavelength;
    return SimSnapshot(
      numbers: {
        'f': _f,
        'wavelength': _wavelength,
        'amplitude': _amplitude,
        'speed': v,
        'period': 1 / _f,
      },
      texts: {
        'formula': 'v = fλ',
        'conclusion': '波速 ${Num.f(v, digits: 2)} m/s，周期 '
            '${Num.f(1 / _f, digits: 2)} s',
        'law': '波速由介质决定，频率由波源决定，波长由波源和介质共同决定',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(size.width * 0.1, size.height * 0.24,
        size.width * 0.8, size.height * 0.36);
    LabPaint.axes(canvas, chart, xLabel: 'x / m', yLabel: 'y');
    final path = Path();
    for (var i = 0; i <= 120; i++) {
      final x = chart.left + chart.width * i / 120;
      final y = chart.center.dy -
          chart.height / 2 * 0.8 *
              math.sin(2 * math.pi * (x - chart.left) / (chart.width / 3) * _wavelength);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    LabPaint.readout(canvas, '波速', '${Num.f(_f * _wavelength, digits: 2)} m/s',
        at: Offset(size.width * 0.2, size.height * 0.72), accent: AppColors.warning);
    LabPaint.readout(canvas, '频率', '${Num.f(_f, digits: 1)} Hz',
        at: Offset(size.width * 0.5, size.height * 0.72), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '机械波';
}
