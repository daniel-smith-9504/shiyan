import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 电磁铁磁性强弱
class ElectromagnetModel extends SimModel {
  int _turns = 60;
  double _current = 1;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'turns',
          label: '线圈匝数 N',
          min: 10,
          max: 200,
          value: _turns.toDouble(),
          unit: '匝',
          step: 10,
        ),
        SimControl(
          key: 'current',
          label: '电流 I',
          min: 0.2,
          max: 3,
          value: _current,
          unit: 'A',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'turns':
        _turns = value.round();
      case 'current':
        _current = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final force = _turns * _current * 0.02;
    return SimSnapshot(
      numbers: {
        'turns': _turns.toDouble(),
        'current': _current,
        'force': force,
      },
      texts: {
        'formula': '磁性强弱与线圈匝数、电流大小有关',
        'conclusion': '电磁铁的磁力为 ${Num.f(force, digits: 1)} N，'
            '${_turns >= 100 ? '磁性较强' : '磁性较弱'}',
        'law': '线圈匝数越多、电流越大，电磁铁磁性越强；改变电流方向可改变磁极方向',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final force = _turns * _current * 0.02;
    // 铁芯
    canvas.drawRect(Rect.fromLTWH(cx - 12, cy - 70, 24, 140),
        Paint()..color = AppColors.textDim);
    // 线圈
    final n = (_turns / 20).round().clamp(1, 10);
    for (var i = 0; i < n; i++) {
      final y = cy - 60 + i * (120 / n);
      LabPaint.ellipse(canvas, Offset(cx, y), 44, 9, AppColors.warning);
    }
    // 磁场
    for (var i = 0; i < 4; i++) {
      final y = cy - 60 + i * 40;
      LabPaint.arrow(canvas, Offset(cx - 70, y), Offset(cx + 70, y),
          color: AppColors.primary.withValues(alpha: 0.35), width: 1.4);
    }
    // 铁钉被吸起
    final lifted = force > 2;
    canvas.drawRect(Rect.fromLTWH(cx - 5, cy + 70, 10, lifted ? 30 : 10),
        Paint()..color = AppColors.chartAxis);
    LabPaint.label(canvas, '磁力 ${Num.f(force, digits: 1)} N', Offset(cx + 60, cy - 70),
        color: AppColors.warning, size: 12, left: true);
    LabPaint.readout(canvas, '电流', '${Num.f(_current, digits: 1)} A',
        at: Offset(size.width * 0.08, size.height * 0.78), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '电磁铁';
}

/// 电容器
class CapacitorModel extends SimModel {
  double _c = 100;
  double _u = 12;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'c',
          label: '电容 C',
          min: 10,
          max: 1000,
          value: _c,
          unit: 'μF',
          step: 10,
        ),
        SimControl(
          key: 'u',
          label: '电压 U',
          min: 1,
          max: 36,
          value: _u,
          unit: 'V',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'c':
        _c = value;
      case 'u':
        _u = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final q = _c * _u;
    final e = 0.5 * _c * 1e-6 * _u * _u;
    return SimSnapshot(
      numbers: {
        'c': _c,
        'u': _u,
        'q': q,
        'energy': e,
      },
      texts: {
        'formula': 'Q = CU，E = ½CU²',
        'conclusion': '电容储存电荷 ${Num.f(q, digits: 0)} μC，储存能量 '
            '${Num.f(e * 1000, digits: 2)} mJ',
        'law': '电容器的电荷量与电压成正比，电压升高时储存的电荷增多',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    // 电容器两极板
    LabPaint.line(canvas, Offset(cx - 46, cy - 60), Offset(cx - 46, cy + 60),
        color: AppColors.chartAxis, width: 6);
    LabPaint.line(canvas, Offset(cx + 46, cy - 60), Offset(cx + 46, cy + 60),
        color: AppColors.chartAxis, width: 6);
    // 电荷
    final n = (_c / 40).round().clamp(1, 12);
    for (var i = 0; i < n; i++) {
      final y = cy - 50 + i * (100 / n);
      LabPaint.circle(canvas, Offset(cx - 60, y), 4, color: AppColors.danger, fill: true);
      LabPaint.circle(canvas, Offset(cx + 60, y), 4, color: AppColors.info, fill: true);
    }
    LabPaint.label(canvas, 'U=${Num.f(_u, digits: 1)}V', Offset(cx, cy - 76),
        color: AppColors.primary, size: 13, center: true);
    LabPaint.readout(canvas, '电荷量 Q', '${Num.f(_c * _u, digits: 0)} μC',
        at: Offset(size.width * 0.08, size.height * 0.74), accent: AppColors.danger);
    LabPaint.readout(canvas, '储能 E', '${Num.f(0.5 * _c * 1e-6 * _u * _u * 1000, digits: 2)} mJ',
        at: Offset(size.width * 0.08, size.height * 0.86), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '电容器';
}

/// 电阻定律 R = ρL/S
class ResistanceLawModel extends SimModel {
  double _length = 2;
  double _area = 1;
  int _material = 0;

  static const _names = ['铜', '铁', '铝'];
  static const _rho = [0.017, 0.10, 0.028]; // Ω·mm²/m

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'length',
          label: '导线长度 L',
          min: 0.5,
          max: 20,
          value: _length,
          unit: 'm',
          step: 0.5,
        ),
        SimControl(
          key: 'area',
          label: '横截面积 S',
          min: 0.5,
          max: 10,
          value: _area,
          unit: 'mm²',
          step: 0.5,
        ),
        SimControl(
          key: 'material',
          label: '材料',
          min: 0,
          max: 2,
          value: 0,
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
      case 'area':
        _area = value;
      case 'material':
        _material = value.round().clamp(0, 2);
    }
  }

  @override
  SimSnapshot get snapshot {
    final r = _rho[_material] * _length / _area;
    return SimSnapshot(
      numbers: {
        'length': _length,
        'area': _area,
        'material': _material.toDouble(),
        'resistance': r,
      },
      texts: {
        'formula': 'R = ρL/S',
        'conclusion': '${_names[_material]}导线的电阻为 ${Num.f(r, digits: 2)} Ω',
        'law': '导体的电阻是导体本身的一种性质，与两端电压和通过的电流无关',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.46;
    final x0 = size.width * 0.14;
    final x1 = size.width * 0.86;
    LabPaint.line(canvas, Offset(x0, y), Offset(x1, y), color: AppColors.chartAxis, width: 5);
    // 电流方向
    for (var i = 0; i < 6; i++) {
      final x = x0 + 20 + i * (x1 - x0 - 40) / 5;
      LabPaint.arrow(canvas, Offset(x, y - 16), Offset(x + 16, y - 16),
          color: AppColors.danger, width: 1.8);
    }
    LabPaint.label(canvas, '${_names[_material]}导线 L=${Num.f(_length, digits: 1)}m '
        'S=${Num.f(_area, digits: 1)}mm²', Offset(size.width * 0.5, y + 26),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '电阻 R', '${Num.f(_rho[_material] * _length / _area, digits: 2)} Ω',
        at: Offset(size.width * 0.1, size.height * 0.7), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '电阻定律';
}

/// 家庭电路与用电器总功率
class HouseholdModel extends SimModel {
  double _power = 1000;
  int _count = 3;
  final double _voltage = 220;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'power',
          label: '单个用电器功率',
          min: 100,
          max: 3000,
          value: _power,
          unit: 'W',
          step: 100,
        ),
        SimControl(
          key: 'count',
          label: '同时使用的用电器',
          min: 1,
          max: 10,
          value: _count.toDouble(),
          divisions: 10,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'power':
        _power = value;
      case 'count':
        _count = value.round().clamp(1, 10);
    }
  }

  @override
  SimSnapshot get snapshot {
    final total = _power * _count;
    final i = total / _voltage;
    return SimSnapshot(
      numbers: {
        'power': _power,
        'count': _count.toDouble(),
        'total': total,
        'current': i,
        'voltage': _voltage,
      },
      texts: {
        'formula': 'P总 = nP，I = P总/U',
        'conclusion': '总功率 ${Num.f(total, digits: 0)} W，干路电流 ${Num.f(i, digits: 2)} A，'
            '${i > 16 ? '超过家庭电路的承受范围' : '电路可以正常工作'}',
        'law': '家庭电路中各用电器是并联的，各用电器两端电压等于 220 V',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.74;
    LabPaint.line(canvas, Offset(size.width * 0.08, baseY),
        Offset(size.width * 0.92, baseY), color: AppColors.danger, width: 3);
    LabPaint.line(canvas, Offset(size.width * 0.08, baseY + 18),
        Offset(size.width * 0.92, baseY + 18), color: AppColors.info, width: 3);
    for (var i = 0; i < _count; i++) {
      final x = size.width * 0.16 + i * (size.width * 0.68 / math.max(1, _count - 1));
      LabPaint.line(canvas, Offset(x, baseY), Offset(x, baseY - 40),
          color: AppColors.textDim, width: 2);
      canvas.drawRect(Rect.fromLTWH(x - 22, baseY - 76, 44, 36),
          Paint()..color = AppColors.primary.withValues(alpha: 0.4));
      LabPaint.label(canvas, '${Num.f(_power, digits: 0)}W', Offset(x, baseY - 58),
          color: AppColors.primary, size: 10, center: true);
    }
    LabPaint.readout(canvas, '总功率', '${Num.f(_power * _count, digits: 0)} W',
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.warning);
    LabPaint.readout(canvas, '干路电流', '${Num.f(_power * _count / 220, digits: 2)} A',
        at: Offset(size.width * 0.1, size.height * 0.3), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '家庭电路';
}

/// 电动机
class MotorModel extends SimModel {
  double _u = 12;
  double _i = 2;
  double _r = 0.5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'u',
          label: '电源电压 U',
          min: 3,
          max: 24,
          value: _u,
          unit: 'V',
          step: 0.5,
        ),
        SimControl(
          key: 'i',
          label: '电流 I',
          min: 0.2,
          max: 5,
          value: _i,
          unit: 'A',
          step: 0.1,
        ),
        SimControl(
          key: 'r',
          label: '线圈电阻 R',
          min: 0.1,
          max: 5,
          value: _r,
          unit: 'Ω',
          step: 0.1,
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
    final back = _u - _i * _r;
    final heat = _i * _i * _r;
    return SimSnapshot(
      numbers: {
        'u': _u,
        'i': _i,
        'r': _r,
        'power': p,
        'back': back,
        'heat': heat,
      },
      texts: {
        'formula': 'P = UI，E反 = U − IR',
        'conclusion': '电动机输入功率 ${Num.f(p, digits: 1)} W，'
            '反电动势 ${Num.f(back, digits: 1)} V，线圈发热功率 ${Num.f(heat, digits: 2)} W',
        'law': '电动机把电能转化为机械能，线圈电阻上还会产生一部分热',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.46;
    final cy = size.height * 0.46;
    canvas.drawCircle(Offset(cx, cy), 44, Paint()..color = AppColors.primary.withValues(alpha: 0.3));
    LabPaint.circle(canvas, Offset(cx, cy), 44, color: AppColors.primary, width: 2.4);
    // 线圈
    canvas.drawRect(Rect.fromLTWH(cx - 48, cy - 12, 96, 24),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '线圈', Offset(cx, cy), color: AppColors.bg, size: 11, center: true);
    // 磁极
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 96, cy - 46, 20, 92),
        Paint()..color = AppColors.danger);
    LabPaint.rect(canvas, Rect.fromLTWH(cx + 76, cy - 46, 20, 92),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, 'N', Offset(cx - 86, cy), color: AppColors.bg, size: 13, center: true);
    LabPaint.label(canvas, 'S', Offset(cx + 86, cy), color: AppColors.bg, size: 13, center: true);
    LabPaint.readout(canvas, '输入功率', '${Num.f(_u * _i, digits: 1)} W',
        at: Offset(size.width * 0.66, size.height * 0.2), accent: AppColors.primary);
    LabPaint.readout(canvas, '反电动势', '${Num.f(_u - _i * _r, digits: 1)} V',
        at: Offset(size.width * 0.66, size.height * 0.34), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '电动机';
}
