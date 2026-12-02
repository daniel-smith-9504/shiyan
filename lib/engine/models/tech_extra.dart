import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 红外避障传感器
class InfraredModel extends SimModel {
  double _distance = 50;
  bool _obstacle = false;
  bool _alarm = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'distance',
          label: '红外探测距离',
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
          label: '放置障碍物',
          icon: Icons.block_rounded,
          primary: true,
          run: () {
            _obstacle = !_obstacle;
            _check();
          },
        ),
      ];

  void _check() {
    _alarm = _obstacle && _distance <= 40;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {'distance': _distance},
        texts: {
          'conclusion': _alarm
              ? '红外传感器检测到障碍物，机器人立即停止并报警'
              : '前方道路通畅，机器人正常前进',
          'law': '红外传感器通过接收物体反射的红外线判断距离，不能穿透障碍物',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final floorY = size.height * 0.74;
    LabPaint.line(canvas, Offset(0, floorY), Offset(size.width, floorY),
        color: AppColors.chartAxis, width: 2);
    final rx = size.width * 0.26;
    // 机器人
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(rx - 30, floorY - 44, 60, 34), const Radius.circular(6)),
      Paint()..color = AppColors.technology,
    );
    LabPaint.circle(canvas, Offset(rx - 16, floorY - 6), 7, color: AppColors.bg, fill: true);
    LabPaint.circle(canvas, Offset(rx + 16, floorY - 6), 7, color: AppColors.bg, fill: true);
    // 红外发射
    final range = _distance * size.width / 110;
    for (var i = 1; i <= 3; i++) {
      final r = range * i / 3;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(rx + 32, floorY - 26), radius: r),
        -0.95,
        1.9,
        false,
        Paint()
          ..color = AppColors.danger.withValues(alpha: 0.45 - i * 0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    if (_obstacle) {
      final ox = rx + 32 + range;
      canvas.drawRect(Rect.fromLTWH(ox - 12, floorY - 54, 24, 54),
          Paint()..color = AppColors.danger);
      LabPaint.label(canvas, '障碍', Offset(ox, floorY - 64),
          color: AppColors.danger, size: 11, center: true);
    }
    LabPaint.circle(canvas, Offset(rx, floorY - 52), 5,
        color: _alarm ? AppColors.danger : AppColors.textFaint, fill: _alarm);
    LabPaint.readout(canvas, '探测距离', '${Num.f(_distance, digits: 0)} cm',
        at: Offset(size.width * 0.66, size.height * 0.1), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '红外避障';
}

/// 光敏电阻自动调光台灯
class LightControlModel extends SimModel {
  double _ambient = 0.5;
  double _target = 0.6;
  double _lamp = 0;
  bool _on = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'ambient',
          label: '环境光照',
          min: 0,
          max: 1,
          value: _ambient,
          unit: '',
          step: 0.05,
        ),
        SimControl(
          key: 'target',
          label: '设定照度',
          min: 0.2,
          max: 1,
          value: _target,
          unit: '',
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'ambient') _ambient = value;
    if (key == 'target') _target = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _on ? '关闭台灯' : '打开台灯',
          icon: Icons.lightbulb_rounded,
          primary: true,
          run: () => _on = !_on,
        ),
      ];

  @override
  void step(double dt) {
    if (!_on) {
      _lamp = 0;
      return;
    }
    // 闭环调节：照度不足就增大灯光功率
    final total = _ambient + _lamp;
    final error = _target - total;
    _lamp = (_lamp + error * math.min(dt, 0.05) * 2).clamp(0.0, 1.0);
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'lamp': _lamp,
          'ambient': _ambient,
          'target': _target,
          'total': _ambient + _lamp,
          'error': (_ambient + _lamp) - _target,
        },
        texts: {
          'formula': '照度 = 环境光 + 台灯光',
          'conclusion': '当前台灯功率 ${Num.f(_lamp * 100, digits: 0)}%，'
              '桌面照度 ${Num.f((_ambient + _lamp) * 100, digits: 0)}%',
          'law': '光敏电阻检测环境光，自动调节台灯功率，属于闭环控制',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final deskY = size.height * 0.72;
    // 台灯
    final lx = size.width * 0.22;
    LabPaint.line(canvas, Offset(lx, deskY), Offset(lx, size.height * 0.26),
        color: AppColors.technology, width: 4);
    LabPaint.rect(canvas, Rect.fromLTWH(lx - 24, size.height * 0.18, 48, 20),
        Paint()..color = AppColors.technology);
    // 光锥
    final beam = _lamp * size.height * 0.4;
    if (_lamp > 0.02) {
      final beamPath = Path()
        ..moveTo(lx, size.height * 0.38)
        ..lineTo(lx - beam * 0.5, deskY)
        ..lineTo(lx + beam * 0.5, deskY)
        ..close();
      canvas.drawPath(beamPath,
          Paint()..color = AppColors.warning.withValues(alpha: 0.18 * _lamp));
    }
    // 桌面
    LabPaint.line(canvas, Offset(size.width * 0.06, deskY), Offset(size.width * 0.94, deskY),
        color: AppColors.chartAxis, width: 2.5);
    // 光敏电阻
    final sx = size.width * 0.76;
    canvas.drawRect(Rect.fromLTWH(sx - 14, deskY - 22, 28, 22),
        Paint()..color = AppColors.info.withValues(alpha: 0.75));
    LabPaint.label(canvas, '光敏电阻', Offset(sx, deskY - 32),
        color: AppColors.info, size: 11, center: true);
    // 环境光
    final sunAlpha = _ambient;
    canvas.drawCircle(Offset(size.width * 0.84, size.height * 0.2), 18,
        Paint()..color = AppColors.warning.withValues(alpha: sunAlpha));
    LabPaint.label(canvas, '环境光', Offset(size.width * 0.84, size.height * 0.2 + 30),
        color: AppColors.warning, size: 11, center: true);
    // 闭环连线
    LabPaint.dashed(canvas, Offset(sx, deskY - 12), Offset(lx, size.height * 0.24),
        color: AppColors.primary, dash: 4);
    LabPaint.readout(canvas, '台灯功率', '${Num.f(_lamp * 100, digits: 0)}%',
        at: Offset(size.width * 0.05, size.height * 0.06), accent: AppColors.warning);
    LabPaint.readout(canvas, '桌面照度', '${Num.f((_ambient + _lamp) * 100, digits: 0)}%',
        at: Offset(size.width * 0.45, size.height * 0.06), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '光控台灯';
}

/// 桁架结构：三角形稳定性
class TrussModel extends SimModel {
  int _shape = 1;
  bool _loaded = false;

  static const _shapes = ['三角形桁架', '四边形框架'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'shape',
          label: '结构形式',
          min: 0,
          max: 1,
          value: 0,
          divisions: 2,
          optionLabels: _shapes,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'shape') _shape = value.round().clamp(0, 1);
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '施加荷载',
          icon: Icons.download_rounded,
          primary: true,
          run: () => _loaded = true,
        ),
      ];

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {'shape': _shape.toDouble()},
        texts: {
          'conclusion': !_loaded
              ? '点击「施加荷载」观察结构是否变形'
              : (_shape == 0
                  ? '三角形桁架受力后形状不变，结构稳定'
                  : '四边形框架受力后容易变形，需要加斜撑'),
          'law': '三角形具有稳定性，这是三角形支架在工程中被广泛应用的原因',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.76;
    final w = size.width * 0.34;
    final h = size.height * 0.36;
    // 立柱与横梁
    LabPaint.line(canvas, Offset(cx - w, baseY), Offset(cx - w, baseY - h),
        color: AppColors.chartAxis, width: 3);
    LabPaint.line(canvas, Offset(cx + w, baseY), Offset(cx + w, baseY - h),
        color: AppColors.chartAxis, width: 3);
    LabPaint.line(canvas, Offset(cx - w, baseY - h), Offset(cx + w, baseY - h),
        color: AppColors.chartAxis, width: 3);
    if (_shape == 0) {
      // 三角形斜撑
      LabPaint.line(canvas, Offset(cx - w, baseY), Offset(cx, baseY - h),
          color: AppColors.primary, width: 3);
      LabPaint.line(canvas, Offset(cx, baseY - h), Offset(cx + w, baseY),
          color: AppColors.primary, width: 3);
      LabPaint.label(canvas, '三角形：稳定', Offset(cx, baseY - h - 14),
          color: AppColors.primary, size: 12, center: true);
    } else {
      // 变形示意
      LabPaint.dashed(canvas, Offset(cx - w, baseY), Offset(cx + w, baseY),
          color: AppColors.danger);
      LabPaint.dashed(canvas, Offset(cx - w, baseY - h), Offset(cx + w, baseY - h),
          color: AppColors.danger);
      final sag = size.height * 0.08;
      final p1 = Path()
        ..moveTo(cx - w, baseY)
        ..quadraticBezierTo(cx, baseY - h + sag, cx + w, baseY);
      canvas.drawPath(
        p1,
        Paint()
          ..color = AppColors.danger
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      LabPaint.label(canvas, '四边形：易变形', Offset(cx, baseY - h - 14),
          color: AppColors.danger, size: 12, center: true);
    }
    // 荷载
    LabPaint.arrow(canvas, Offset(cx, baseY - h - 46), Offset(cx, baseY - h - 8),
        color: AppColors.danger, width: 2.6);
    LabPaint.label(canvas, '荷载', Offset(cx, baseY - h - 54),
        color: AppColors.danger, size: 11, center: true);
    // 地面
    LabPaint.line(canvas, Offset(size.width * 0.1, baseY), Offset(size.width * 0.9, baseY),
        color: AppColors.chartAxis, width: 2);
  }

  @override
  String get deviceLabel => '结构稳定性';
}

/// 齿轮传动：计算传动比与转速
class GearModel extends SimModel {
  int _z1 = 20;
  int _z2 = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'z1',
          label: '主动轮齿数 z1',
          min: 8,
          max: 60,
          value: _z1.toDouble(),
          unit: '齿',
          step: 1,
        ),
        SimControl(
          key: 'z2',
          label: '从动轮齿数 z2',
          min: 8,
          max: 60,
          value: _z2.toDouble(),
          unit: '齿',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'z1') _z1 = value.round();
    if (key == 'z2') _z2 = value.round();
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'ratio': _z2 / _z1,
          'speed': 120 * _z1 / _z2,
          'torque': 5 * _z2 / _z1,
        },
        texts: {
          'formula': 'i = n1/n2 = z2/z1',
          'conclusion': '传动比 ${Num.f(_z2 / _z1, digits: 2)}，从动轮转速 '
              '${Num.f(120 * _z1 / _z2, digits: 1)} r/min',
          'law': '齿轮传动中转速与齿数成反比，输出转矩与齿数成正比',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    final base = size.height * 0.2;
    final r1 = base * (_z1 / 30).clamp(0.5, 1.4);
    final r2 = base * (_z2 / 30).clamp(0.5, 1.4);
    final cx = size.width * 0.32;
    // 主动轮
    _gear(canvas, Offset(cx, cy), r1, AppColors.warning);
    // 从动轮
    _gear(canvas, Offset(cx + r1 + r2, cy), r2, AppColors.info);
    // 转动方向
    LabPaint.label(canvas, '主动轮', Offset(cx, cy - r1 - 12),
        color: AppColors.warning, size: 12, center: true);
    LabPaint.label(canvas, '从动轮', Offset(cx + r1 + r2, cy - r2 - 12),
        color: AppColors.info, size: 12, center: true);
    LabPaint.readout(canvas, '传动比 i', Num.f(_z2 / _z1, digits: 2),
        at: Offset(size.width * 0.05, size.height * 0.06), accent: AppColors.primary);
    LabPaint.readout(canvas, '从动轮转速', '${Num.f(120 * _z1 / _z2, digits: 1)} r/min',
        at: Offset(size.width * 0.5, size.height * 0.06), accent: AppColors.info);
  }

  void _gear(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(c, r,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
    final teeth = (r * 1.6).round().clamp(10, 26);
    for (var i = 0; i < teeth; i++) {
      final a = i * 2 * math.pi / teeth;
      final p1 = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      final p2 = Offset(c.dx + math.cos(a) * (r + 6), c.dy + math.sin(a) * (r + 6));
      LabPaint.line(canvas, p1, p2, color: color, width: 2.6);
    }
    canvas.drawCircle(c, 5, Paint()..color = color);
  }

  @override
  String get deviceLabel => '齿轮传动';
}
