import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 热敏电阻：温度升高电阻减小
class ThermistorModel extends SimModel {
  double _temp = 25;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'temp',
          label: '环境温度',
          min: -20,
          max: 100,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'temp') _temp = value;
  }

  double get _r => 10000 - (_temp - 25) * 100;

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'temp': _temp, 'resistance': _r},
      texts: {
        'conclusion': '温度 ${Num.f(_temp, digits: 0)} °C 时，热敏电阻阻值约 '
            '${Num.f(_r, digits: 0)} Ω',
        'law': '热敏电阻的阻值随温度变化，可用来做温度传感器',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    // 电阻体
    final path = Path()..moveTo(cx - 90, cy);
    for (var i = 0; i < 8; i++) {
      path.lineTo(cx - 60 + i * 17, cy + (i.isEven ? -14 : 14));
    }
    path.lineTo(cx + 90, cy);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.technology
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    LabPaint.line(canvas, Offset(cx - 120, cy), Offset(cx - 90, cy),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(cx + 90, cy), Offset(cx + 120, cy),
        color: AppColors.chartAxis, width: 2);
    // 温度计
    LabPaint.rect(canvas, Rect.fromLTWH(size.width * 0.12, cy - 46, 16, 92),
        Paint()..color = AppColors.bgElevated);
    final level = ((_temp + 20) / 120).clamp(0.0, 1.0);
    LabPaint.rect(canvas,
        Rect.fromLTWH(size.width * 0.12 + 3, cy + 46 - 92 * level, 10, 92 * level),
        Paint()..color = AppColors.danger);
    LabPaint.readout(canvas, '热敏电阻', '${Num.f(_r, digits: 0)} Ω',
        at: Offset(size.width * 0.56, size.height * 0.2), accent: AppColors.technology);
    LabPaint.readout(canvas, '温度', '${Num.f(_temp, digits: 0)} °C',
        at: Offset(size.width * 0.56, size.height * 0.34), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '热敏电阻';
}

/// 光敏电阻：光照越强阻值越小
class PhotoresistorModel extends SimModel {
  double _light = 0.3;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'light',
          label: '光照强度',
          min: 0,
          max: 1,
          value: _light,
          unit: '',
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'light') _light = value;
  }

  double get _r => 20000 - _light * 18000;

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'light': _light, 'resistance': _r},
      texts: {
        'conclusion': '光照强度 ${Num.f(_light * 100, digits: 0)}% 时，'
            '光敏电阻阻值约 ${Num.f(_r, digits: 0)} Ω',
        'law': '光敏电阻的阻值随光照强度增大而减小，可用来做光控开关',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    // 太阳
    final sx = size.width * 0.2;
    final sy = size.height * 0.2;
    canvas.drawCircle(Offset(sx, sy), 18, Paint()..color = AppColors.warning);
    final n = (_light * 6).round();
    for (var i = 0; i < n; i++) {
      final a = -0.6 + i * 0.25;
      LabPaint.arrow(canvas,
          Offset(sx + 26 * math.cos(a), sy + 26 * math.sin(a)),
          Offset(sx + 54 * math.cos(a), sy + 54 * math.sin(a)),
          color: AppColors.warning, width: 2);
    }
    // 光敏电阻
    canvas.drawRect(Rect.fromLTWH(cx - 44, cy - 40, 88, 80),
        Paint()..color = AppColors.technology.withValues(alpha: 0.35));
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 44, cy - 40, 88, 80),
        Paint()
          ..color = AppColors.technology
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    LabPaint.label(canvas, '光敏电阻', Offset(cx, cy), color: AppColors.text, size: 12, center: true);
    LabPaint.readout(canvas, '阻值', '${Num.f(_r, digits: 0)} Ω',
        at: Offset(size.width * 0.56, size.height * 0.28), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '光敏电阻';
}

/// PWM 脉宽调制调速
class PwmModel extends SimModel {
  double _duty = 30;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'duty',
          label: '占空比',
          min: 0,
          max: 100,
          value: _duty,
          unit: '%',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'duty') _duty = value;
  }

  @override
  SimSnapshot get snapshot {
    final speed = _duty / 100 * 300;
    return SimSnapshot(
      numbers: {
        'duty': _duty,
        'speed': speed,
        'voltage': _duty / 100 * 12,
      },
      texts: {
        'conclusion': '占空比 ${Num.f(_duty, digits: 0)}% 时，电机转速约 '
            '${Num.f(speed, digits: 0)} r/min',
        'law': 'PWM 通过改变高电平占空比来调节平均电压，从而控制电机转速',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(size.width * 0.12, size.height * 0.22,
        size.width * 0.76, size.height * 0.42);
    LabPaint.axes(canvas, chart, xLabel: 't', yLabel: 'U');
    // 脉冲波形
    final path = Path();
    const period = 0.3;
    final on = _duty / 100 * period;
    var x = chart.left;
    final w = chart.width / (period * 3);
    while (x < chart.right) {
      path.moveTo(x, chart.bottom);
      path.lineTo(x, chart.top + 12);
      path.lineTo(x + on * w / period, chart.top + 12);
      path.lineTo(x + on * w / period, chart.bottom);
      x += w;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 电机
    final cx = size.width * 0.84;
    final cy = size.height * 0.78;
    canvas.drawCircle(Offset(cx, cy), 22, Paint()..color = AppColors.technology);
    LabPaint.circle(canvas, Offset(cx, cy), 22, color: AppColors.technology, width: 2);
    LabPaint.label(canvas, '${Num.f(_duty / 100 * 300, digits: 0)} r/min',
        Offset(cx, cy + 38), color: AppColors.textDim, size: 11, center: true);
  }

  @override
  String get deviceLabel => 'PWM 调速';
}

/// 逻辑电路门
class LogicGateModel extends SimModel {
  int _a = 0;
  int _b = 0;
  int _gate = 0;

  static const _gates = ['与门', '或门', '非门'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'gate',
          label: '逻辑门',
          min: 0,
          max: 2,
          value: _gate.toDouble(),
          divisions: 3,
          optionLabels: _gates,
          step: 1,
        ),
        SimControl(
          key: 'a',
          label: '输入 A',
          min: 0,
          max: 1,
          value: _a.toDouble(),
          divisions: 2,
          optionLabels: const ['0', '1'],
          step: 1,
        ),
        SimControl(
          key: 'b',
          label: '输入 B',
          min: 0,
          max: 1,
          value: _b.toDouble(),
          divisions: 2,
          optionLabels: const ['0', '1'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'gate':
        _gate = value.round().clamp(0, 2);
      case 'a':
        _a = value.round().clamp(0, 1);
      case 'b':
        _b = value.round().clamp(0, 1);
    }
  }

  int get _output {
    switch (_gate) {
      case 0:
        return _a & _b;
      case 1:
        return _a | _b;
      default:
        return 1 - _a;
    }
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'a': _a.toDouble(),
        'b': _b.toDouble(),
        'gate': _gate.toDouble(),
        'output': _output.toDouble(),
      },
      texts: {
        'conclusion': '${_gates[_gate]}：输入 A=$_a、B=$_b 时，输出为 $_output',
        'law': '与门有 0 出 0、全 1 出 1；或门有 1 出 1、全 0 出 0；非门输入与输出相反',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    final gx = size.width * 0.5;
    // 门符号
    final path = Path();
    late double inX;
    late double outX;
    if (_gate == 2) {
      // 非门：三角形 + 输出端小圆圈
      inX = gx - 22;
      outX = gx + 32;
      path.moveTo(gx - 22, cy - 40);
      path.lineTo(gx + 20, cy);
      path.lineTo(gx - 22, cy + 40);
      path.close();
    } else if (_gate == 0) {
      // 与门：左侧平边 + 右侧半圆
      inX = gx - 26;
      outX = gx + 46;
      path.moveTo(gx - 26, cy - 40);
      path.lineTo(gx + 6, cy - 40);
      path.arcToPoint(Offset(gx + 6, cy + 40),
          radius: const Radius.circular(40), clockwise: true, largeArc: false);
      path.lineTo(gx - 26, cy + 40);
      path.close();
    } else {
      // 或门：左侧内凹 + 右侧外凸
      inX = gx - 26;
      outX = gx + 30;
      path.moveTo(gx - 26, cy - 40);
      path.quadraticBezierTo(gx + 4, cy - 40, gx + 30, cy);
      path.quadraticBezierTo(gx + 4, cy + 40, gx - 26, cy + 40);
      path.quadraticBezierTo(gx - 2, cy, gx - 26, cy - 40);
      path.close();
    }
    canvas.drawPath(path, Paint()..color = AppColors.technology.withValues(alpha: 0.3));
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.technology
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    // 非门输出端的小圆圈
    if (_gate == 2) {
      LabPaint.circle(canvas, Offset(gx + 26, cy), 6,
          color: AppColors.technology, fill: true);
    }
    // 输入输出
    LabPaint.line(canvas, Offset(size.width * 0.12, cy - 20), Offset(inX, cy - 20),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(size.width * 0.12, cy + 20), Offset(inX, cy + 20),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(outX, cy), Offset(size.width * 0.9, cy),
        color: AppColors.chartAxis, width: 2);
    LabPaint.label(canvas, 'A=$_a', Offset(size.width * 0.16, cy - 20),
        color: AppColors.text, size: 12, center: true);
    LabPaint.label(canvas, 'B=$_b', Offset(size.width * 0.16, cy + 20),
        color: AppColors.text, size: 12, center: true);
    LabPaint.circle(canvas, Offset(size.width * 0.9, cy), 12,
        color: _output == 1 ? AppColors.success : AppColors.textDim, fill: _output == 1);
    LabPaint.label(canvas, '$_output', Offset(size.width * 0.9, cy),
        color: _output == 1 ? AppColors.bg : AppColors.textDim, size: 12, center: true);
  }

  @override
  String get deviceLabel => '逻辑电路';
}
