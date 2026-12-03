import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 光的偏振：偏振片旋转后透射光强变化
class PolarizationModel extends SimModel {
  double _angle = 60;
  double _light = 100;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'angle',
          label: '两偏振片夹角',
          min: 0,
          max: 90,
          value: _angle,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'light',
          label: '入射光强',
          min: 20,
          max: 200,
          value: _light,
          unit: 'lx',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'angle':
        _angle = value;
      case 'light':
        _light = value;
    }
  }

  /// 马吕斯定律 I = I0cos²θ
  double get _transmitted =>
      _light * math.pow(math.cos(_angle * math.pi / 180), 2);

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'angle': _angle,
          'light': _light,
          'transmitted': _transmitted,
        },
        texts: {
          'formula': 'I = I0cos²θ',
          'conclusion': '透射光强为 ${Num.f(_transmitted, digits: 1)} lx',
          'law': '自然光通过偏振片后成为偏振光，偏振方向与偏振片透振方向一致',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.44;
    final x0 = size.width * 0.16;
    final x1 = size.width * 0.84;
    // 入射自然光
    LabPaint.arrow(canvas, Offset(x0 - 60, cy), Offset(x0, cy),
        color: AppColors.warning, width: 3);
    LabPaint.label(canvas, '自然光', Offset(x0 - 62, cy - 14),
        color: AppColors.warning, size: 12, center: true);
    // 第一片偏振片
    final p1 = Offset(x0 + 24, cy);
    canvas.drawRect(Rect.fromLTWH(p1.dx - 4, p1.dy - 44, 8, 88),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '偏振片 A', Offset(p1.dx, cy + 58),
        color: AppColors.info, size: 11, center: true);
    // 第二片偏振片
    final p2 = Offset(x1 - 24, cy);
    final a = _angle * math.pi / 180;
    canvas.save();
    canvas.translate(p2.dx, p2.dy);
    canvas.rotate(a);
    canvas.drawRect(Rect.fromLTWH(-4, -44, 8, 88),
        Paint()..color = AppColors.technology);
    canvas.restore();
    LabPaint.label(canvas, '偏振片 B', Offset(p2.dx, cy + 58),
        color: AppColors.technology, size: 11, center: true);
    // 两片之间的偏振光
    LabPaint.arrow(canvas, Offset(p1.dx + 8, cy), Offset(p2.dx - 8, cy),
        color: AppColors.info, width: 2.4);
    // 透射光
    final out = _transmitted / 200;
    LabPaint.arrow(canvas, Offset(p2.dx + 8, cy), Offset(x1 + 60, cy),
        color: AppColors.technology.withValues(alpha: 0.3 + out * 0.7),
        width: 1.6 + out * 4);
    LabPaint.readout(canvas, '入射光强', '${Num.f(_light, digits: 0)} lx',
        at: Offset(size.width * 0.04, size.height * 0.76), accent: AppColors.warning);
    LabPaint.readout(canvas, '透射光强', '${Num.f(_transmitted, digits: 1)} lx',
        at: Offset(size.width * 0.38, size.height * 0.76), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '光的偏振';
}

/// 电磁感应：线圈在磁场中运动产生感应电流
class InductionCoilModel extends SimModel {
  double _speed = 2;
  double _turns = 20;
  int _direction = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'speed',
          label: '线圈运动速度',
          min: 0.5,
          max: 10,
          value: _speed,
          unit: 'm/s',
          step: 0.5,
        ),
        SimControl(
          key: 'turns',
          label: '线圈匝数',
          min: 5,
          max: 60,
          value: _turns,
          unit: '匝',
          step: 1,
        ),
        SimControl(
          key: 'direction',
          label: '运动方向',
          min: 0,
          max: 1,
          value: _direction.toDouble(),
          divisions: 2,
          optionLabels: const ['向右', '向左'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'speed':
        _speed = value;
      case 'turns':
        _turns = value;
      case 'direction':
        _direction = value.round().clamp(0, 1);
    }
  }

  /// 感应电动势 E = NBLv，感应电流 I = E/R
  double get _emf => _turns * 0.02 * _speed;
  double get _current => _emf / 2;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'speed': _speed,
          'turns': _turns,
          'emf': _emf,
          'current': _current,
        },
        texts: {
          'formula': 'E = NBLv，I = E/R',
          'conclusion': '感应电动势 ${Num.f(_emf, digits: 2)} V，'
              '感应电流 ${Num.f(_current, digits: 2)} A',
          'law': '闭合电路的一部分导体做切割磁感线运动时会产生感应电流',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.46;
    final cx = size.width * 0.5;
    // 磁场
    final field = _direction == 0;
    for (var i = 0; i < 9; i++) {
      final x = size.width * 0.12 + i * size.width * 0.095;
      LabPaint.arrow(canvas, Offset(x, cy - 46), Offset(x, cy + 46),
          color: AppColors.textFaint.withValues(alpha: 0.55), width: 1.4, head: 6);
    }
    LabPaint.label(canvas, field ? '磁场方向：向外' : '磁场方向：向里',
        Offset(size.width * 0.5, size.height * 0.1),
        color: AppColors.textDim, size: 12, center: true);
    // 线圈
    final dir = field ? 1.0 : -1.0;
    final coilX = cx + dir * (_speed * 6);
    for (var i = 0; i < 4; i++) {
      final x = coilX + i * 7 * dir;
      LabPaint.ellipse(canvas, Offset(x, cy), 5, 34, AppColors.technology,
          fill: true, width: 1.6);
    }
    LabPaint.label(canvas, '线圈', Offset(coilX + 14 * dir, cy - 46),
        color: AppColors.technology, size: 11, center: true);
    // 运动方向
    LabPaint.arrow(canvas, Offset(coilX + 40 * dir, cy), Offset(coilX + 84 * dir, cy),
        color: AppColors.warning, width: 2);
    // 电流表
    final meter = Offset(size.width * 0.84, cy + 90);
    LabPaint.circle(canvas, meter, 24, color: AppColors.chartAxis, width: 2);
    LabPaint.circle(canvas, meter, 20, color: AppColors.bgElevated, fill: true);
    final needle = -math.pi / 2 + (_current / 1.5) * math.pi * 0.8;
    LabPaint.line(canvas, meter,
        meter + Offset(math.cos(needle), math.sin(needle)) * 16,
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, '${Num.f(_current, digits: 2)} A',
        Offset(meter.dx, meter.dy + 36), color: AppColors.danger, size: 12, center: true);
    LabPaint.readout(canvas, '感应电动势', '${Num.f(_emf, digits: 2)} V',
        at: Offset(size.width * 0.04, size.height * 0.76), accent: AppColors.technology);
    LabPaint.readout(canvas, '线圈匝数', '${Num.f(_turns, digits: 0)} 匝',
        at: Offset(size.width * 0.4, size.height * 0.76), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '电磁感应';
}

/// 热传递的几种方式：传导、对流、辐射
class HeatWayModel extends SimModel {
  int _way = 0;
  double _deltaT = 40;

  static const _names = ['热传导', '热对流', '热辐射'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'way',
          label: '传热方式',
          min: 0,
          max: 2,
          value: _way.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'deltaT',
          label: '温度差',
          min: 10,
          max: 100,
          value: _deltaT,
          unit: '°C',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'way':
        _way = value.round().clamp(0, 2);
      case 'deltaT':
        _deltaT = value;
    }
  }

  /// 传递的热量 Q = cmΔt（等效估算）
  double get _heat => 0.5 * _deltaT * (_way == 0 ? 1.0 : (_way == 1 ? 0.8 : 0.6));

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'way': _way.toDouble(),
          'deltaT': _deltaT,
          'heat': _heat,
        },
        texts: {
          'formula': 'Q = cm(t − t0)',
          'conclusion': '${_names[_way]}方式传递的热量约 ${Num.f(_heat, digits: 1)} J',
          'law': '热传导靠分子无规则运动，对流靠液体流动，辐射不需要介质',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.46;
    final cx = size.width * 0.5;
    // 热源
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 150, cy - 26, 60, 52),
        Paint()..color = AppColors.danger);
    LabPaint.label(canvas, '热源', Offset(cx - 120, cy), color: AppColors.bg,
        size: 12, center: true);
    // 物体
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 40, cy - 26, 80, 52),
        Paint()..color = AppColors.bgCard);
    LabPaint.label(canvas, '物体', Offset(cx, cy), color: AppColors.text,
        size: 12, center: true);
    if (_way == 0) {
      // 传导：波纹
      for (var i = 0; i < 3; i++) {
        final x = cx - 78 + i * 16;
        canvas.drawCircle(Offset(x, cy), 5,
            Paint()
              ..color = AppColors.warning.withValues(alpha: 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
      }
      LabPaint.label(canvas, '靠物质内部传热，需要接触',
          Offset(cx, cy + 62), color: AppColors.warning, size: 11, center: true);
    } else if (_way == 1) {
      // 对流：环形流
      final path = Path()
        ..moveTo(cx - 36, cy - 20)
        ..cubicTo(cx - 36, cy - 52, cx + 36, cy - 52, cx + 36, cy - 20)
        ..cubicTo(cx + 36, cy + 48, cx - 36, cy + 48, cx - 36, cy - 20);
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.warning
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      LabPaint.arrow(canvas, Offset(cx, cy - 46), Offset(cx + 22, cy - 46),
          color: AppColors.warning, width: 2);
      LabPaint.label(canvas, '靠液体或气体流动传热',
          Offset(cx, cy + 62), color: AppColors.warning, size: 11, center: true);
    } else {
      // 辐射：波纹弧
      for (var i = 0; i < 3; i++) {
        final r = 46.0 + i * 20;
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx - 90, cy), radius: r),
          -0.9,
          1.8,
          false,
          Paint()
            ..color = AppColors.warning.withValues(alpha: 0.75 - i * 0.2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      LabPaint.label(canvas, '不需要介质，可以穿过真空',
          Offset(cx, cy + 62), color: AppColors.warning, size: 11, center: true);
    }
    LabPaint.readout(canvas, '传热方式', _names[_way],
        at: Offset(size.width * 0.04, size.height * 0.78), accent: AppColors.warning);
    LabPaint.readout(canvas, '传递热量', '${Num.f(_heat, digits: 1)} J',
        at: Offset(size.width * 0.4, size.height * 0.78), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '热传递方式';
}

/// 沸点：液体沸点随气压变化
class BoilingModel extends SimModel {
  double _pressure = 101.3;
  final double _temp = 100;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'pressure',
          label: '大气压',
          min: 20,
          max: 120,
          value: _pressure,
          unit: 'kPa',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'pressure') _pressure = value;
  }

  /// 水的沸点随气压近似线性变化
  double get _boilPoint => 100 + (_pressure - 101.3) * 0.28;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'pressure': _pressure,
          'boilPoint': _boilPoint,
          'temp': _temp,
        },
        texts: {
          'formula': '气压越低，沸点越低',
          'conclusion': '气压 ${Num.f(_pressure, digits: 0)} kPa 时水的沸点为 '
              '${Num.f(_boilPoint, digits: 1)} °C',
          'law': '液体沸腾时吸热，沸点随外界气压变化',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.44;
    // 烧杯
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 44, cy - 40, 88, 130),
        fillRatio: 0.6, liquid: AppColors.info);
    // 温度计
    LabPaint.rect(canvas, Rect.fromLTWH(cx + 16, cy - 96, 8, 110),
        Paint()..color = AppColors.text);
    LabPaint.circle(canvas, Offset(cx + 20, cy + 14), 8,
        color: AppColors.danger, fill: true);
    // 沸腾气泡
    final boiling = _temp >= _boilPoint;
    for (var i = 0; i < 8; i++) {
      final x = cx - 30 + (i * 17 % 60);
      final y = cy + 10 - (i * 23 % 70);
      LabPaint.circle(canvas, Offset(x, y), 4.5,
          color: AppColors.text.withValues(alpha: boiling ? 0.9 : 0.3),
          fill: boiling);
    }
    // 气压计
    final gauge = Offset(size.width * 0.72, cy - 20);
    LabPaint.circle(canvas, gauge, 42, color: AppColors.chartAxis, width: 2);
    LabPaint.circle(canvas, gauge, 37, color: AppColors.bgElevated, fill: true);
    for (var i = 0; i <= 6; i++) {
      final a = math.pi * 0.8 + i * math.pi * 0.4 / 6;
      LabPaint.line(
        canvas,
        gauge + Offset(math.cos(a), math.sin(a)) * 30,
        gauge + Offset(math.cos(a), math.sin(a)) * 37,
        color: AppColors.textFaint,
        width: 1.2,
      );
    }
    final na = math.pi * 0.8 + (_pressure / 120) * math.pi * 0.4;
    LabPaint.line(canvas, gauge, gauge + Offset(math.cos(na), math.sin(na)) * 28,
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '${Num.f(_pressure, digits: 0)} kPa',
        Offset(gauge.dx, gauge.dy + 54), color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '水的沸点', '${Num.f(_boilPoint, digits: 1)} °C',
        at: Offset(size.width * 0.04, size.height * 0.8), accent: AppColors.danger);
    LabPaint.readout(canvas, '状态', boiling ? '正在沸腾' : '未沸腾',
        at: Offset(size.width * 0.38, size.height * 0.8), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '沸点与气压';
}

/// 燃料热值：完全燃烧放出的热量
class FuelHeatModel extends SimModel {
  int _fuel = 0;
  double _mass = 10;

  static const _names = ['天然气', '酒精', '煤'];
  static const _values = [3.93e7, 3.0e7, 2.9e7];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'fuel',
          label: '燃料',
          min: 0,
          max: 2,
          value: _fuel.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'mass',
          label: '燃料质量',
          min: 1,
          max: 50,
          value: _mass,
          unit: 'g',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'fuel':
        _fuel = value.round().clamp(0, 2);
      case 'mass':
        _mass = value;
    }
  }

  /// Q = mq
  double get _heat => _mass / 1000 * _values[_fuel];

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'fuel': _fuel.toDouble(),
          'mass': _mass,
          'heat': _heat,
        },
        texts: {
          'formula': 'Q = mq',
          'conclusion': '${Num.f(_mass, digits: 0)} g ${_names[_fuel]}完全燃烧放出 '
              '${Num.f(_heat, digits: 0)} J 热量',
          'law': '热值是 1 kg 某种燃料完全燃烧放出的热量，不同燃料热值不同',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.36;
    final cy = size.height * 0.6;
    // 炉具
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 70, cy, 140, 46),
        Paint()..color = AppColors.chartAxis);
    LabPaint.label(canvas, '炉具', Offset(cx, cy + 23), color: AppColors.bg,
        size: 11, center: true);
    // 火焰
    final flameH = 60 + _heat / 2e6;
    final path = Path()
      ..moveTo(cx - 26, cy)
      ..cubicTo(cx - 30, cy - flameH * 0.5, cx - 10, cy - flameH * 0.7, cx, cy - flameH)
      ..cubicTo(cx + 12, cy - flameH * 0.7, cx + 30, cy - flameH * 0.5, cx + 26, cy);
    canvas.drawPath(path, Paint()..color = AppColors.warning.withValues(alpha: 0.85));
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // 锅与水
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 52, cy - flameH - 46, 104, 46),
        Paint()..color = AppColors.bgCard);
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 48, cy - flameH - 40, 96, 34),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '水', Offset(cx, cy - flameH - 23),
        color: AppColors.bg, size: 11, center: true);
    LabPaint.readout(canvas, '放出的热量', '${Num.f(_heat, digits: 0)} J',
        at: Offset(size.width * 0.6, size.height * 0.2), accent: AppColors.danger);
    LabPaint.readout(canvas, '燃料热值', '${Num.f(_values[_fuel] / 1e7, digits: 2)}×10^7 J/kg',
        at: Offset(size.width * 0.6, size.height * 0.36), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '燃料热值';
}

/// 简单机械：轮轴省力
class WheelAxleModel extends SimModel {
  double _radius = 10;
  double _loadRadius = 4;
  double _force = 50;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'radius',
          label: '轮半径 R',
          min: 4,
          max: 20,
          value: _radius,
          unit: 'cm',
          step: 1,
        ),
        SimControl(
          key: 'loadRadius',
          label: '轴半径 r',
          min: 1,
          max: 10,
          value: _loadRadius,
          unit: 'cm',
          step: 1,
        ),
        SimControl(
          key: 'force',
          label: '动力 F',
          min: 10,
          max: 200,
          value: _force,
          unit: 'N',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'radius':
        _radius = value;
      case 'loadRadius':
        _loadRadius = value;
      case 'force':
        _force = value;
    }
  }

  /// 理想轮轴：F·R = F′·r
  double get _load => _force * _radius / _loadRadius;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'radius': _radius,
          'loadRadius': _loadRadius,
          'force': _force,
          'load': _load,
        },
        texts: {
          'formula': 'FR = F′r',
          'conclusion': '轮轴能省力，动力 ${Num.f(_force, digits: 0)} N 可提升 '
              '${Num.f(_load, digits: 0)} N 的重物',
          'law': '轮轴是省力杠杆的变形，轮半径与轴半径之比越大越省力',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.36;
    final cy = size.height * 0.46;
    final scale = 3.4;
    // 轮
    LabPaint.circle(canvas, Offset(cx, cy), _radius * scale,
        color: AppColors.primary, width: 4);
    // 轴
    LabPaint.circle(canvas, Offset(cx, cy), _loadRadius * scale,
        color: AppColors.chartAxis, width: 3);
    // 动力
    final a = -math.pi / 2;
    LabPaint.arrow(canvas, Offset(cx, cy),
        Offset(cx + math.cos(a) * _radius * scale, cy + math.sin(a) * _radius * scale),
        color: AppColors.warning, width: 2.6);
    LabPaint.label(canvas, 'F ${Num.f(_force, digits: 0)} N',
        Offset(cx + math.cos(a) * _radius * scale, cy + math.sin(a) * _radius * scale - 10),
        color: AppColors.warning, size: 11, center: true);
    // 重物
    final wy = cy + _loadRadius * scale + 34;
    LabPaint.line(canvas, Offset(cx, cy + _loadRadius * scale), Offset(cx, wy),
        color: AppColors.textDim, width: 1.4);
    canvas.drawRect(Rect.fromLTWH(cx - 16, wy, 32, 28),
        Paint()..color = AppColors.danger);
    LabPaint.label(canvas, '${Num.f(_load, digits: 0)} N',
        Offset(cx, wy + 42), color: AppColors.danger, size: 11, center: true);
    LabPaint.readout(canvas, '轮半径', '${Num.f(_radius, digits: 0)} cm',
        at: Offset(size.width * 0.62, size.height * 0.2), accent: AppColors.primary);
    LabPaint.readout(canvas, '轴半径', '${Num.f(_loadRadius, digits: 0)} cm',
        at: Offset(size.width * 0.62, size.height * 0.36), accent: AppColors.chartAxis);
    LabPaint.readout(canvas, '省力倍数',
        '${Num.f(_radius / _loadRadius, digits: 1)} 倍',
        at: Offset(size.width * 0.62, size.height * 0.52), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '轮轴';
}

/// 声音的三个特性：音调、响度、音色
class SoundPropertyModel extends SimModel {
  int _property = 0;
  double _value = 50;

  static const _names = ['音调', '响度', '音色'];
  static const _desc = [
    '由频率决定，频率越高音调越高',
    '由振幅决定，振幅越大响度越大',
    '由发声体的材料和结构决定',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'property',
          label: '声音特性',
          min: 0,
          max: 2,
          value: _property.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'value',
          label: '对应物理量',
          min: 10,
          max: 100,
          value: _value,
          unit: '%',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'property':
        _property = value.round().clamp(0, 2);
      case 'value':
        _value = value;
    }
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'property': _property.toDouble(),
          'value': _value,
        },
        texts: {
          'conclusion': '${_names[_property]}由${_desc[_property].split('，').first.split('由')[1]}决定',
          'law': '声音三特性中，音调与频率有关，响度与振幅有关，音色由材料决定',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    final cx = size.width * 0.5;
    // 波形
    final amp = size.height * 0.16 * (_value / 100);
    final freq = 1 + (_value / 100) * 3;
    final path = Path();
    for (var i = 0; i <= 120; i++) {
      final t = i / 120;
      final x = size.width * 0.12 + t * size.width * 0.76;
      final y = cy + math.sin(t * math.pi * 2 * freq) * amp;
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
        ..strokeWidth = 2.4,
    );
    // 基线
    LabPaint.dashed(canvas, Offset(size.width * 0.12, cy),
        Offset(size.width * 0.88, cy), color: AppColors.textFaint);
    // 扬声器
    final sp = Offset(size.width * 0.1, cy + 70);
    LabPaint.rect(canvas, Rect.fromLTWH(sp.dx - 14, sp.dy - 18, 28, 36),
        Paint()..color = AppColors.chartAxis);
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: sp, radius: 22 + i * 9),
        -0.9,
        1.8,
        false,
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.6 - i * 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
    LabPaint.label(canvas, '${_names[_property]}：${_desc[_property]}',
        Offset(cx, size.height * 0.76), color: AppColors.textDim, size: 12.5, center: true);
    LabPaint.readout(canvas, '当前特性', _names[_property],
        at: Offset(size.width * 0.04, size.height * 0.1), accent: AppColors.primary);
    LabPaint.readout(canvas, '物理量大小', '${Num.f(_value, digits: 0)} %',
        at: Offset(size.width * 0.62, size.height * 0.1), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '声音的特性';
}

/// 摩擦力大小的影响因素
class FrictionFactorModel extends SimModel {
  int _factor = 0;
  double _pressure = 100;
  double _roughness = 0.4;

  static const _names = ['压力大小', '接触面粗糙程度', '接触面积'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'factor',
          label: '探究因素',
          min: 0,
          max: 2,
          value: _factor.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'pressure',
          label: '压力',
          min: 10,
          max: 500,
          value: _pressure,
          unit: 'N',
          step: 10,
        ),
        SimControl(
          key: 'roughness',
          label: '粗糙程度系数',
          min: 0.1,
          max: 0.8,
          value: _roughness,
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'factor':
        _factor = value.round().clamp(0, 2);
      case 'pressure':
        _pressure = value;
      case 'roughness':
        _roughness = value;
    }
  }

  double get _friction => _pressure * _roughness;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'factor': _factor.toDouble(),
          'pressure': _pressure,
          'roughness': _roughness,
          'friction': _friction,
        },
        texts: {
          'formula': '滑动摩擦力 f = μF',
          'conclusion': '此时摩擦力为 ${Num.f(_friction, digits: 1)} N',
          'law': '滑动摩擦力的大小只与压力大小和接触面粗糙程度有关，与接触面积无关',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.58;
    // 地面
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 130, cy, 260, 20),
        Paint()..color = AppColors.chartAxis);
    // 接触面粗糙程度用纹理表示
    for (var i = 0; i < 26; i++) {
      final x = cx - 128 + i * 10;
      LabPaint.line(canvas, Offset(x, cy), Offset(x + 4, cy - 6),
          color: AppColors.textFaint, width: 1.2);
    }
    // 物块
    final blockW = 40.0 + (_factor == 2 ? 60.0 : 0.0);
    LabPaint.rect(canvas, Rect.fromLTWH(cx - blockW / 2, cy - 34, blockW, 34),
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '物块', Offset(cx, cy - 17), color: AppColors.bg,
        size: 11, center: true);
    // 压力
    LabPaint.arrow(canvas, Offset(cx, cy - 34), Offset(cx, cy - 34 - 30),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, '${Num.f(_pressure, digits: 0)} N',
        Offset(cx + 12, cy - 62), color: AppColors.danger, size: 11, left: true);
    // 摩擦力
    final fLen = (_friction / 500 * 90).clamp(12.0, 90.0);
    LabPaint.arrow(canvas, Offset(cx + blockW / 2, cy + 10),
        Offset(cx + blockW / 2 + fLen, cy + 10),
        color: AppColors.info, width: 2.6);
    LabPaint.label(canvas, 'f ${Num.f(_friction, digits: 1)} N',
        Offset(cx + blockW / 2 + fLen, cy + 28), color: AppColors.info, size: 11, center: true);
    LabPaint.readout(canvas, '探究因素', _names[_factor],
        at: Offset(size.width * 0.68, size.height * 0.12), accent: AppColors.primary);
    LabPaint.readout(canvas, '摩擦力', '${Num.f(_friction, digits: 1)} N',
        at: Offset(size.width * 0.68, size.height * 0.28), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '摩擦力影响因素';
}

/// 光的偏振与光的强度已在上方；此处为物体的机械能与动能转化
class KineticEnergyModel extends SimModel {
  double _mass = 2;
  double _speed = 4;
  double _height = 3;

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
          step: 1,
        ),
        SimControl(
          key: 'height',
          label: '高度 h',
          min: 0,
          max: 10,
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

  double get _ke => 0.5 * _mass * _speed * _speed;
  double get _pe => _mass * 10 * _height;
  double get _total => _ke + _pe;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'mass': _mass,
          'speed': _speed,
          'height': _height,
          'ke': _ke,
          'pe': _pe,
          'total': _total,
        },
        texts: {
          'formula': 'E_k = ½mv²，E_p = mgh',
          'conclusion': '动能 ${Num.f(_ke, digits: 1)} J，重力势能 '
              '${Num.f(_pe, digits: 1)} J',
          'law': '物体动能与速度的平方成正比，重力势能与质量和高度成正比',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.62;
    // 斜面
    final path = Path()
      ..moveTo(cx - 120, cy + 90)
      ..lineTo(cx + 120, cy + 90)
      ..lineTo(cx + 120, cy - 90)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.bgPanel);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.chartAxis
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 物块
    final bx = cx + 120 - 120 * (1 - _height / 10).clamp(0.0, 1.0);
    final blockY = cy + 90 - (cy + 90 - (cy - 90)) * ((cx + 120 - bx) / 240);
    LabPaint.rect(canvas, Rect.fromLTWH(bx - 14, blockY - 22, 28, 22),
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, 'm ${Num.f(_mass, digits: 1)} kg', Offset(bx, blockY - 36),
        color: AppColors.bg, size: 10, center: true);
    // 速度箭头
    if (_speed > 0) {
      LabPaint.arrow(canvas, Offset(bx - 10, blockY - 34),
          Offset(bx - 10 - _speed * 3.2, blockY - 34),
          color: AppColors.info, width: 2.4);
      LabPaint.label(canvas, 'v=${Num.f(_speed, digits: 0)} m/s',
          Offset(bx - 10 - _speed * 1.6, blockY - 50),
          color: AppColors.info, size: 11, center: true);
    }
    // 能量条
    final barW = size.width * 0.34;
    final bx0 = size.width * 0.62;
    final keW = barW * (_ke / math.max(_total, 1e-6));
    LabPaint.rect(canvas, Rect.fromLTWH(bx0, size.height * 0.3, barW, 22),
        Paint()..color = AppColors.bgCard);
    LabPaint.rect(canvas, Rect.fromLTWH(bx0, size.height * 0.3, keW, 22),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '动能 ${Num.f(_ke, digits: 1)} J',
        Offset(bx0 + barW / 2, size.height * 0.3 + 11),
        color: AppColors.bg, size: 11, center: true);
    final peW = barW * (_pe / math.max(_total, 1e-6));
    LabPaint.rect(canvas, Rect.fromLTWH(bx0, size.height * 0.38, peW, 22),
        Paint()..color = AppColors.primary);
    LabPaint.label(canvas, '势能 ${Num.f(_pe, digits: 1)} J',
        Offset(bx0 + barW / 2, size.height * 0.38 + 11),
        color: AppColors.bg, size: 11, center: true);
    LabPaint.readout(canvas, '机械能', '${Num.f(_total, digits: 1)} J',
        at: Offset(size.width * 0.62, size.height * 0.5), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '动能与势能';
}

/// 物体的浮沉条件
class FloatSinkModel extends SimModel {
  double _volume = 100;
  double _density = 800;
  double _liquidDensity = 1000;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'volume',
          label: '物体体积 V',
          min: 20,
          max: 500,
          value: _volume,
          unit: 'cm³',
          step: 10,
        ),
        SimControl(
          key: 'density',
          label: '物体密度 ρ物',
          min: 200,
          max: 3000,
          value: _density,
          unit: 'kg/m³',
          step: 50,
        ),
        SimControl(
          key: 'liquidDensity',
          label: '液体密度 ρ液',
          min: 600,
          max: 2000,
          value: _liquidDensity,
          unit: 'kg/m³',
          step: 50,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'volume':
        _volume = value;
      case 'density':
        _density = value;
      case 'liquidDensity':
        _liquidDensity = value;
    }
  }

  double get _mass => _volume / 1e6 * _density;
  double get _buoyancy => _liquidDensity * 10 * _volume / 1e6;
  double get _weight => _mass * 10;

  String get _state {
    if (_density > _liquidDensity) return '下沉';
    if (_density < _liquidDensity) return '上浮';
    return '悬浮';
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'volume': _volume,
          'density': _density,
          'liquidDensity': _liquidDensity,
          'buoyancy': _buoyancy,
          'weight': _weight,
        },
        texts: {
          'formula': 'F浮 = ρ液gV排，G = ρ物gV物',
          'conclusion': '物体在液体中$_state',
          'law': '浮力等于排开液体所受重力，物体密度决定其浮沉状态',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.4;
    final cy = size.height * 0.4;
    // 液体
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 150, cy, 300, size.height * 0.5),
        Paint()..color = AppColors.info.withValues(alpha: 0.28));
    LabPaint.line(canvas, Offset(cx - 150, cy), Offset(cx + 150, cy),
        color: AppColors.info, width: 2);
    // 物体
    final sink = _density > _liquidDensity;
    final float = _density < _liquidDensity;
    final objY = sink
        ? cy + size.height * 0.32
        : (float ? cy - 28 : cy + size.height * 0.16);
    final side = math.sqrt(_volume / 1000).clamp(20.0, 60.0);
    LabPaint.rect(canvas, Rect.fromLTWH(cx - side / 2, objY - side / 2, side, side),
        Paint()..color = AppColors.warning);
    // 浮力与重力箭头
    final scale = 70.0 / math.max(math.max(_buoyancy, _weight), 1e-6);
    LabPaint.arrow(canvas, Offset(cx - side / 2 - 14, objY),
        Offset(cx - side / 2 - 14, objY - _buoyancy * scale),
        color: AppColors.info, width: 2.4);
    LabPaint.label(canvas, 'F浮 ${Num.f(_buoyancy, digits: 2)} N',
        Offset(cx - side / 2 - 20, objY - _buoyancy * scale - 10),
        color: AppColors.info, size: 10, right: true);
    LabPaint.arrow(canvas, Offset(cx + side / 2 + 14, objY),
        Offset(cx + side / 2 + 14, objY + _weight * scale),
        color: AppColors.danger, width: 2.4);
    LabPaint.label(canvas, 'G ${Num.f(_weight, digits: 2)} N',
        Offset(cx + side / 2 + 20, objY + _weight * scale + 10),
        color: AppColors.danger, size: 10, left: true);
    LabPaint.readout(canvas, '浮沉状态', _state,
        at: Offset(size.width * 0.68, size.height * 0.14), accent: AppColors.primary);
    LabPaint.readout(canvas, '浮力', '${Num.f(_buoyancy, digits: 2)} N',
        at: Offset(size.width * 0.68, size.height * 0.3), accent: AppColors.info);
    LabPaint.readout(canvas, '重力', '${Num.f(_weight, digits: 2)} N',
        at: Offset(size.width * 0.68, size.height * 0.46), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '物体的浮沉';
}
