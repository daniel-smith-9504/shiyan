import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 光的反射：探究反射角等于入射角
class ReflectionModel extends SimModel {
  double _angle = 40;
  double _mirrorAngle = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'angle',
          label: '入射角',
          min: 0,
          max: 85,
          value: _angle,
          unit: '°',
          step: 1,
        ),
        SimControl(
          key: 'mirror',
          label: '镜面转角',
          min: -60,
          max: 60,
          value: _mirrorAngle,
          unit: '°',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'angle') _angle = value;
    if (key == 'mirror') _mirrorAngle = value;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'incident': _angle,
          'reflected': _angle,
          'normal': 90,
          'mirror': _mirrorAngle,
        },
        texts: {
          'formula': '反射角 = 入射角',
          'conclusion': '入射角 ${Num.f(_angle, digits: 0)}°，反射角 '
              '${Num.f(_angle, digits: 0)}°，两者相等',
          'law': '反射光线、入射光线与法线在同一平面内，反射角等于入射角',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final len = size.height * 0.36;
    final m = _mirrorAngle * math.pi / 180;
    // 镜面
    final dir = Offset(math.cos(m), math.sin(m));
    final n = Offset(-dir.dy, dir.dx);
    LabPaint.line(canvas,
        Offset(cx - dir.dx * len * 1.2, cy - dir.dy * len * 1.2),
        Offset(cx + dir.dx * len * 1.2, cy + dir.dy * len * 1.2),
        color: AppColors.chartAxis, width: 3);
    // 法线
    LabPaint.dashed(canvas, Offset(cx - n.dx * len, cy - n.dy * len),
        Offset(cx + n.dx * len, cy + n.dy * len), color: AppColors.textFaint);
    // 入射光线：与法线成 angle，方向指向镜面
    final a = _angle * math.pi / 180;
    final toSource = n * math.cos(a) + dir * math.sin(a);
    final incidentDir = -toSource;
    LabPaint.arrow(canvas, Offset(cx, cy) - incidentDir * len, Offset(cx, cy),
        color: AppColors.warning, width: 2.4);
    LabPaint.label(canvas, '入射角 ${Num.f(_angle, digits: 0)}°',
        Offset(cx, cy) - incidentDir * len * 0.62, color: AppColors.warning, size: 11, center: true);
    // 反射光线
    final reflected = n * math.cos(a) - dir * math.sin(a);
    LabPaint.arrow(canvas, Offset(cx, cy), Offset(cx, cy) + reflected * len,
        color: AppColors.info, width: 2.4);
    LabPaint.label(canvas, '反射角 ${Num.f(_angle, digits: 0)}°',
        Offset(cx, cy) + reflected * len * 0.62, color: AppColors.info, size: 11, center: true);
    LabPaint.readout(canvas, '入射角', '${Num.f(_angle, digits: 0)}°',
        at: Offset(size.width * 0.04, size.height * 0.06), accent: AppColors.warning);
    LabPaint.readout(canvas, '反射角', '${Num.f(_angle, digits: 0)}°',
        at: Offset(size.width * 0.04, size.height * 0.22), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '光的反射';
}

/// 平面镜成像：像与物关于镜面对称
class MirrorModel extends SimModel {
  double _dist = 40;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'dist',
          label: '物到镜面距离',
          min: 10,
          max: 80,
          value: _dist,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'dist') _dist = value;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'imageDist': _dist,
          'size': 1,
          'u': _dist,
        },
        texts: {
          'formula': '像距 = 物距',
          'conclusion': '像到镜面的距离为 ${Num.f(_dist, digits: 0)} cm，与物距相等',
          'law': '平面镜成正立、等大的虚像，像与物关于镜面对称',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final mirrorX = size.width * 0.52;
    final axisY = size.height * 0.72;
    // 镜面
    LabPaint.line(canvas, Offset(mirrorX, size.height * 0.12), Offset(mirrorX, size.height * 0.92),
        color: AppColors.chartAxis, width: 3);
    // 地面
    LabPaint.line(canvas, Offset(size.width * 0.08, axisY), Offset(size.width * 0.92, axisY),
        color: AppColors.chartAxis, width: 1.6);
    final scale = size.width / 220;
    final objX = mirrorX - _dist * scale;
    final objH = size.height * 0.34;
    // 物体
    LabPaint.arrow(canvas, Offset(objX, axisY), Offset(objX, axisY - objH),
        color: AppColors.warning, width: 3.2);
    LabPaint.label(canvas, '物', Offset(objX - 16, axisY - objH),
        color: AppColors.warning, size: 12, center: true);
    // 虚像
    final imgX = mirrorX + _dist * scale;
    LabPaint.dashed(canvas, Offset(imgX, axisY), Offset(imgX, axisY - objH),
        color: AppColors.primary, width: 2.4);
    LabPaint.label(canvas, '虚像', Offset(imgX + 18, axisY - objH),
        color: AppColors.primary, size: 12, center: true);
    // 垂直虚线
    LabPaint.dashed(canvas, Offset(objX, axisY - objH), Offset(imgX, axisY - objH),
        color: AppColors.textFaint, dash: 4);
    LabPaint.readout(canvas, '物距', '${Num.f(_dist, digits: 0)} cm',
        at: Offset(size.width * 0.05, size.height * 0.08), accent: AppColors.warning);
    LabPaint.readout(canvas, '像距', '${Num.f(_dist, digits: 0)} cm',
        at: Offset(size.width * 0.62, size.height * 0.08), accent: AppColors.primary);
    LabPaint.readout(canvas, '像的大小', '与物相等',
        at: Offset(size.width * 0.3, size.height * 0.82), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '平面镜成像';
}

/// 光的色散：三棱镜把白光分解成七色光
class DispersionModel extends SimModel {
  double _angle = 40;

  static const _colors = [
    Color(0xFFE53935),
    Color(0xFFFF9800),
    Color(0xFFFFEB3B),
    Color(0xFF4CAF50),
    Color(0xFF03A9F4),
    Color(0xFF3F51B5),
    Color(0xFF9C27B0),
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'angle',
          label: '入射角',
          min: 0,
          max: 80,
          value: _angle,
          unit: '°',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'angle') _angle = value;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'angle': _angle,
          'colors': 7,
        },
        texts: {
          'formula': '折射率越大，偏折角越大',
          'conclusion': '白光通过三棱镜后被分解成 7 种色光，红光偏折最小、紫光偏折最大',
          'law': '白光由红、橙、黄、绿、蓝、靛、紫七种色光组成',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final s = size.height * 0.22;
    // 三棱镜
    final prism = Path()
      ..moveTo(cx, cy - s)
      ..lineTo(cx + s * 0.9, cy + s * 0.7)
      ..lineTo(cx - s * 0.9, cy + s * 0.7)
      ..close();
    canvas.drawPath(prism, Paint()..color = AppColors.info.withValues(alpha: 0.2));
    canvas.drawPath(
      prism,
      Paint()
        ..color = AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    // 入射白光
    final a = _angle * math.pi / 180;
    final from = Offset(cx - s * 0.9 - 110 * math.cos(a), cy - 110 * math.sin(a) + s * 0.7);
    LabPaint.arrow(canvas, from, Offset(cx - s * 0.2, cy - s * 0.2),
        color: AppColors.text, width: 3);
    LabPaint.label(canvas, '白光', from + const Offset(-10, -12),
        color: AppColors.text, size: 12, center: true);
    // 七色光
    for (var i = 0; i < _colors.length; i++) {
      final spread = (i - 3) * 0.085;
      final dir = Offset(math.cos(spread + 0.25), math.sin(spread + 0.25));
      final end = Offset(cx + s * 0.4, cy + s * 0.1) + dir * (size.height * 0.36);
      LabPaint.line(canvas, Offset(cx + s * 0.2, cy - s * 0.05), end,
          color: _colors[i], width: 2);
    }
    LabPaint.label(canvas, '红 橙 黄 绿 蓝 靛 紫', Offset(size.width * 0.5, size.height * 0.92),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '入射角', '${Num.f(_angle, digits: 0)}°',
        at: Offset(size.width * 0.04, size.height * 0.08), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '光的色散';
}

/// 双缝干涉条纹
class InterferenceModel extends SimModel {
  double _lambda = 500;
  double _d = 0.25;
  double _l = 0.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'lambda',
          label: '光的波长 λ',
          min: 400,
          max: 760,
          value: _lambda,
          unit: 'nm',
          step: 10,
        ),
        SimControl(
          key: 'd',
          label: '双缝间距 d',
          min: 0.05,
          max: 0.6,
          value: _d,
          unit: 'mm',
          step: 0.01,
        ),
        SimControl(
          key: 'l',
          label: '双缝到屏距离 L',
          min: 0.4,
          max: 2.0,
          value: _l,
          unit: 'm',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'lambda':
        _lambda = value;
      case 'd':
        _d = value;
      case 'l':
        _l = value;
    }
  }

  /// 条纹间距 Δx = Lλ/d，单位换算成 mm
  double get _spacing => _l * (_lambda * 1e-9) / (_d * 1e-3) * 1000;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'spacing': _spacing,
          'wavelength': _lambda,
          'd': _d,
          'l': _l,
        },
        texts: {
          'formula': 'Δx = Lλ/d',
          'conclusion': '条纹间距为 ${Num.f(_spacing, digits: 3)} mm',
          'law': '波长越长或双缝间距越小，条纹间距越大',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final chart = Rect.fromLTWH(
        size.width * 0.1, size.height * 0.24, size.width * 0.8, size.height * 0.4);
    // 条纹
    final count = 13;
    for (var i = 0; i < count; i++) {
      final t = i / (count - 1);
      final x = chart.left + chart.width * t;
      final bright = i.isEven;
      final h = chart.height * (bright ? 0.72 : 0.24);
      canvas.drawRect(
        Rect.fromLTWH(x - 5, chart.bottom - h, 10, h),
        Paint()..color = AppColors.info.withValues(alpha: bright ? 0.85 : 0.32),
      );
    }
    LabPaint.line(canvas, Offset(chart.center.dx, chart.top - 6),
        Offset(chart.center.dx, chart.bottom + 6), color: AppColors.warning, width: 1.4);
    LabPaint.label(canvas, '中央亮条纹', Offset(chart.center.dx, chart.bottom + 22),
        color: AppColors.warning, size: 11, center: true);
    // 双缝
    final sy = size.height * 0.14;
    LabPaint.rect(canvas, Rect.fromLTWH(size.width * 0.42, sy - 6, 3, 12),
        Paint()..color = AppColors.textDim);
    LabPaint.rect(canvas, Rect.fromLTWH(size.width * 0.46, sy - 6, 3, 12),
        Paint()..color = AppColors.textDim);
    LabPaint.label(canvas, '双缝', Offset(size.width * 0.44, sy - 12),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.readout(canvas, '条纹间距 Δx', '${Num.f(_spacing, digits: 3)} mm',
        at: Offset(size.width * 0.04, size.height * 0.72), accent: AppColors.primary);
    LabPaint.readout(canvas, '波长 λ', '${Num.f(_lambda, digits: 0)} nm',
        at: Offset(size.width * 0.56, size.height * 0.72), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '双缝干涉';
}
