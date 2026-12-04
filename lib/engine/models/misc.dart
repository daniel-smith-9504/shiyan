import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 通用参数计算模型：适用于大量「给定参数→计算→读数」型实验
///
/// 通过 [formula] 与 [template] 描述一个计算型实验，
/// 避免为每个计算型实验单独写一个模型类。
class ParamCalcModel extends SimModel {
  ParamCalcModel({
    required this.params,
    required this.formula,
    required this.template,
    this.conclusion,
    this.chart,
  });

  /// 参数定义：key → (标签, 初值, 最小值, 最大值, 单位)
  final List<({String key, String label, double value, double min, double max, String unit})>
      params;

  /// 计算函数：入参为参数值表，返回结果表
  final Map<String, double> Function(Map<String, double> p) template;

  /// 公式文本
  final String formula;

  /// 结论模板，可用 {key} 占位
  final String? conclusion;

  /// 图表配置：(x轴标签, y轴标签, x取值函数)
  final ({String xLabel, String yLabel, double Function(Map<String, double>) x, double Function(Map<String, double>) y})?
      chart;

  final Map<String, double> _values = {};
  Map<String, double> _result = const {};

  @override
  List<SimControl> get controls => params
      .map((p) => SimControl(
            key: p.key,
            label: p.label,
            min: p.min,
            max: p.max,
            value: p.value,
            unit: p.unit,
            step: (p.max - p.min) / 100,
          ))
      .toList();

  @override
  void setParam(String key, double value) {
    _values[key] = value;
    _recalc();
  }

  void _recalc() {
    final p = <String, double>{};
    for (final def in params) {
      p[def.key] = _values[def.key] ?? def.value;
    }
    _result = template(p);
  }

  @override
  SimSnapshot get snapshot {
    if (_result.isEmpty) _recalc();
    final texts = <String, String>{'formula': formula};
    if (conclusion != null) {
      var c = conclusion!;
      for (final entry in _result.entries) {
        c = c.replaceAll('{${entry.key}}', Num.f(entry.value, digits: 3));
      }
      texts['conclusion'] = c;
    }
    return SimSnapshot(numbers: _result, texts: texts);
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chartArea = chart == null
        ? null
        : Rect.fromLTWH(size.width * 0.1, size.height * 0.16,
            size.width * 0.52, size.height * 0.66);
    if (chartArea != null) {
      LabPaint.axes(canvas, chartArea, xLabel: chart!.xLabel, yLabel: chart!.yLabel);
    }
    var y = size.height * 0.1;
    for (final entry in _result.entries.take(6)) {
      LabPaint.readout(canvas, entry.key, Num.f(entry.value, digits: 3),
          at: Offset(size.width * 0.66, y),
          accent: AppColors.primary,
          width: size.width * 0.3);
      y += size.height * 0.13;
    }
  }

  @override
  String get deviceLabel => '计算与数据处理';
}

/// 密度测量
class DensityModel extends SimModel {
  double _v = 50;
  double _m = 54.5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '液体体积 V',
          min: 10,
          max: 100,
          value: _v,
          unit: 'mL',
          step: 1,
        ),
        SimControl(
          key: 'm',
          label: '液体质量 m',
          min: 5,
          max: 120,
          value: _m,
          unit: 'g',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'v') _v = value;
    if (key == 'm') _m = value;
  }

  @override
  SimSnapshot get snapshot {
    final rho = _m / _v;
    return SimSnapshot(
      numbers: {'rho': rho, 'v': _v, 'm': _m},
      texts: {
        'formula': 'ρ = m / V',
        'conclusion': '该液体的密度为 ${Num.f(rho, digits: 3)} g/cm³',
        'law': '密度是物质的一种特性，与质量和体积的大小无关',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final beaker = Rect.fromLTWH(
        size.width * 0.3, size.height * 0.2, size.width * 0.24, size.height * 0.44);
    LabPaint.beaker(canvas, beaker,
        fillRatio: (_v / 100 * 0.8).clamp(0.0, 1.0), liquid: AppColors.info);
    LabPaint.label(canvas, '${Num.f(_v, digits: 0)} mL', beaker.center,
        color: AppColors.text, size: 13, center: true);
    // 刻度
    for (var i = 1; i < 6; i++) {
      final y = beaker.bottom - beaker.height * i / 6;
      LabPaint.line(canvas, Offset(beaker.right - 14, y), Offset(beaker.right, y),
          color: AppColors.textFaint, width: 1);
    }
    LabPaint.readout(canvas, '质量 m', '${Num.f(_m, digits: 1)} g',
        at: Offset(size.width * 0.04, size.height * 0.08), accent: AppColors.warning);
    LabPaint.readout(canvas, '密度 ρ', '${Num.f(_m / _v, digits: 3)} g/cm³',
        at: Offset(size.width * 0.04, size.height * 0.24), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '密度测量';
}

/// 浮力与阿基米德原理
class BuoyancyModel extends SimModel {
  double _v = 100;
  double _m = 80;
  final double _rho = 1000;
  bool _inWater = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '物体体积 V',
          min: 20,
          max: 500,
          value: _v,
          unit: 'cm³',
          step: 5,
        ),
        SimControl(
          key: 'm',
          label: '物体质量 m',
          min: 10,
          max: 600,
          value: _m,
          unit: 'g',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'v') _v = value;
    if (key == 'm') _m = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _inWater ? '取出物体' : '放入水中',
          icon: _inWater ? Icons.undo_rounded : Icons.water_drop_rounded,
          primary: true,
          run: () => _inWater = !_inWater,
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final f = _rho * _v / 1000 * 9.8 / 1000;
    final g = _m / 1000 * 9.8;
    final state = g > f ? '下沉' : (g < f ? '上浮' : '悬浮');
    return SimSnapshot(
      numbers: {'f': f, 'g': g, 'ratio': f / g, 'v': _v, 'm': _m},
      texts: {
        'formula': 'F浮 = ρ液gV排，G = mg',
        'conclusion': '浮力 ${Num.f(f, digits: 2)} N，重力 ${Num.f(g, digits: 2)} N，物体将$state',
        'law': '物体在液体中受到的浮力等于它排开液体所受的重力',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final tank = Rect.fromLTWH(
        size.width * 0.28, size.height * 0.14, size.width * 0.34, size.height * 0.68);
    LabPaint.beaker(canvas, tank, fillRatio: 0.72, liquid: AppColors.info);
    // 物体
    final scale = size.height * 0.5 / 500;
    final objH = _v * scale;
    final objW = math.min(70.0, objH * 0.8);
    final sunk = _m / 1000 * 9.8 > _rho * _v / 1000 * 9.8;
    final objY = sunk ? tank.bottom - objH - 6 : tank.bottom - tank.height * 0.72 - objH;
    canvas.drawRect(Rect.fromLTWH(tank.center.dx - objW / 2, objY, objW, objH),
        Paint()..color = AppColors.chemistry.withValues(alpha: 0.85));
    LabPaint.arrow(canvas,
        Offset(tank.center.dx, objY - 30), Offset(tank.center.dx, objY),
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, 'G', Offset(tank.center.dx + 14, objY - 20),
        color: AppColors.danger, size: 11, left: true);
    LabPaint.arrow(canvas,
        Offset(tank.center.dx, objY + objH + 26), Offset(tank.center.dx, objY + objH),
        color: AppColors.info, width: 2);
    LabPaint.label(canvas, 'F浮', Offset(tank.center.dx + 14, objY + objH + 20),
        color: AppColors.info, size: 11, left: true);
    LabPaint.readout(canvas, '浮力 F浮', '${Num.f(_rho * _v / 1000 * 9.8 / 1000, digits: 2)} N',
        at: Offset(size.width * 0.03, size.height * 0.08), accent: AppColors.info);
    LabPaint.readout(canvas, '重力 G', '${Num.f(_m / 1000 * 9.8, digits: 2)} N',
        at: Offset(size.width * 0.03, size.height * 0.24), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '浮力';
}

/// 简单电路逻辑 / 技术模块：机器人传感器
class SensorModel extends SimModel {
  double _distance = 30;
  bool _obstacle = false;
  bool _alarm = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'distance',
          label: '传感器探测距离',
          min: 5,
          max: 100,
          value: _distance,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'distance') {
      _distance = value;
      _check();
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '放下障碍物',
          icon: Icons.block_rounded,
          primary: true,
          run: () {
            _obstacle = !_obstacle;
            _check();
          },
        ),
      ];

  void _check() {
    _alarm = _obstacle && _distance <= 50;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'distance': _distance},
      texts: {
        'conclusion': _alarm
            ? '探测到障碍物，机器人发出警报并停止前进'
            : '未检测到障碍物，机器人正常前进',
        'law': '超声波传感器通过测量回波时间计算距离：d = vt/2',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final floorY = size.height * 0.76;
    LabPaint.line(canvas, Offset(0, floorY), Offset(size.width, floorY),
        color: AppColors.chartAxis, width: 2);
    // 机器人
    final rx = size.width * 0.24;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(rx - 30, floorY - 44, 60, 34), const Radius.circular(6)),
      Paint()..color = AppColors.technology,
    );
    LabPaint.circle(canvas, Offset(rx - 16, floorY - 6), 7, color: AppColors.bg, fill: true);
    LabPaint.circle(canvas, Offset(rx + 16, floorY - 6), 7, color: AppColors.bg, fill: true);
    // 探测波
    final range = _distance * size.width / 110;
    for (var i = 1; i <= 3; i++) {
      final r = range * i / 3;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(rx + 32, floorY - 28), radius: r),
        -0.9,
        1.8,
        false,
        Paint()
          ..color = AppColors.technology.withValues(alpha: 0.5 - i * 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    // 障碍物
    if (_obstacle) {
      final ox = rx + 32 + range;
      canvas.drawRect(Rect.fromLTWH(ox - 12, floorY - 56, 24, 56),
          Paint()..color = AppColors.danger);
      LabPaint.label(canvas, '障碍', Offset(ox, floorY - 66),
          color: AppColors.danger, size: 11, center: true);
    }
    // 报警灯
    LabPaint.circle(canvas, Offset(rx, floorY - 52), 5,
        color: _alarm ? AppColors.danger : AppColors.textFaint, fill: _alarm);
    if (_alarm) {
      // 警示三角（字体缺少 ⚠ 字形，直接绘制）
      final t = Path()
        ..moveTo(rx + 20, floorY - 62)
        ..lineTo(rx + 31, floorY - 43)
        ..lineTo(rx + 9, floorY - 43)
        ..close();
      canvas.drawPath(t, Paint()..color = AppColors.danger);
      LabPaint.label(canvas, '!', Offset(rx + 20, floorY - 50),
          color: AppColors.bg, size: 11, center: true, weight: FontWeight.w700);
      LabPaint.label(canvas, '警报', Offset(rx + 38, floorY - 52),
          color: AppColors.danger, size: 12, left: true);
    }
    LabPaint.readout(canvas, '探测距离', '${Num.f(_distance, digits: 0)} cm',
        at: Offset(size.width * 0.66, size.height * 0.1), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '超声波测距';
}

/// 水的电解
class ElectrolysisModel extends SimModel {
  double _v = 6;
  bool _running = false;
  double _h2 = 0;
  double _o2 = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '电源电压',
          min: 2,
          max: 12,
          value: _v,
          unit: 'V',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'v') _v = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _running ? '断开电源' : '接通电源',
          icon: Icons.power_settings_new_rounded,
          primary: true,
          run: () => _running = !_running,
        ),
        SimAction(
          label: '倒置两集气瓶',
          icon: Icons.swap_vert_rounded,
          run: () {},
        ),
      ];

  @override
  void step(double dt) {
    if (!_running) return;
    final h = math.min(dt, 0.05);
    final rate = _v * 0.06;
    _h2 += rate * h;
    _o2 += rate * h / 2;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'v': _v, 'h2': _h2, 'o2': _o2, 'ratio': _h2 / (_o2 == 0 ? 1 : _o2)},
      texts: {
        'formula': '2H₂O →(通电) 2H₂↑ + O₂↑',
        'conclusion': '生成氢气与氧气的体积比约为 2 : 1',
        'law': '水通直流电生成氢气和氧气，体积比为 2 : 1，说明水是由氢、氧两种元素组成的',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.78;
    // 水槽
    LabPaint.beaker(canvas, Rect.fromLTWH(size.width * 0.26, size.height * 0.26,
        size.width * 0.36, size.height * 0.52), fillRatio: 0.8, liquid: AppColors.info);
    // 电极
    final lx = size.width * 0.36;
    final rx = size.width * 0.52;
    LabPaint.line(canvas, Offset(lx, size.height * 0.18), Offset(lx, baseY),
        color: AppColors.danger, width: 3);
    LabPaint.line(canvas, Offset(rx, size.height * 0.18), Offset(rx, baseY),
        color: AppColors.info, width: 3);
    LabPaint.label(canvas, '−', Offset(lx, size.height * 0.15),
        color: AppColors.danger, size: 14, center: true);
    LabPaint.label(canvas, '+', Offset(rx, size.height * 0.15),
        color: AppColors.info, size: 14, center: true);
    // 集气瓶
    void jar(double x, double ratio, Color color, String name) {
      final h = size.height * 0.18 * ratio.clamp(0.0, 1.0);
      final top = size.height * 0.34 - h;
      LabPaint.circle(canvas, Offset(x, top + h / 2), 22,
          color: color.withValues(alpha: 0.35));
      LabPaint.circle(canvas, Offset(x, top + h / 2), 22,
          color: color, width: 1.6);
      LabPaint.label(canvas, name, Offset(x, size.height * 0.34 + 34),
          color: color, size: 12, center: true);
    }

    jar(lx, _h2 / 0.6, AppColors.danger, 'H₂');
    jar(rx, _o2 / 0.6, AppColors.info, 'O₂');
    LabPaint.readout(canvas, '氢气 V(H₂)', '${Num.f(_h2, digits: 3)} L',
        at: Offset(size.width * 0.7, size.height * 0.14), accent: AppColors.danger);
    LabPaint.readout(canvas, '氧气 V(O₂)', '${Num.f(_o2, digits: 3)} L',
        at: Offset(size.width * 0.7, size.height * 0.3), accent: AppColors.info);
    LabPaint.readout(canvas, '体积比', '${Num.f(_o2 == 0 ? 0 : _h2 / _o2, digits: 2)} : 1',
        at: Offset(size.width * 0.7, size.height * 0.46), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '水的电解';
}

/// 惯性演示
class InertiaModel extends SimModel {
  bool _pulling = false;
  double _pullForce = 0;

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _pulling ? '停止拉动' : '快速拉动',
          icon: Icons.horizontal_rule_rounded,
          primary: true,
          run: () => _pulling = !_pulling,
        ),
      ];

  @override
  void step(double dt) {
    _pullForce = _pulling ? 20 : 0;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'force': _pullForce},
      texts: {
        'conclusion': _pulling
            ? '卡片被快速抽出，但杯内的水几乎不动——水由于惯性保持原来的静止状态'
            : '缓慢抽动卡片时，水会跟着卡片一起被拉走',
        'law': '一切物体都有保持原来运动状态不变的性质，这就是惯性',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    final cardX = size.width * 0.32 + (_pulling ? 40 : 0);
    // 杯子
    final cup = Rect.fromLTWH(size.width * 0.42, cy - 34, 56, 68);
    LabPaint.beaker(canvas, cup, fillRatio: 0.6, liquid: AppColors.info);
    // 卡片
    canvas.drawRect(Rect.fromLTWH(cardX, cy + 30, 110, 8),
        Paint()..color = AppColors.warning);
    LabPaint.arrow(canvas, Offset(cardX + 110, cy + 34), Offset(cardX + 160, cy + 34),
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, '快速抽走', Offset(cardX + 165, cy + 34),
        color: AppColors.danger, size: 11, left: true);
    // 水面
    LabPaint.line(canvas, Offset(cup.left + 3, cup.bottom - 40),
        Offset(cup.right - 3, cup.bottom - 40), color: AppColors.info, width: 1.6);
    LabPaint.label(canvas, '水', Offset(cup.center.dx, cup.bottom - 28),
        color: AppColors.info, size: 11, center: true);
    LabPaint.readout(canvas, '拉力', '${Num.f(_pullForce, digits: 0)} N',
        at: Offset(size.width * 0.68, size.height * 0.12), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '惯性';
}
