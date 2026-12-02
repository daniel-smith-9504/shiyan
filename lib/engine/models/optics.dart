import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 凸透镜成像
class LensModel extends SimModel {
  double _u = 30;
  double _v = 0;
  double _f = 15;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'u',
          label: '物距 u',
          min: 5,
          max: 90,
          value: _u,
          unit: 'cm',
          step: 1,
        ),
        SimControl(
          key: 'f',
          label: '焦距 f',
          min: 5,
          max: 30,
          value: _f,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'u':
        _u = value;
      case 'f':
        _f = value;
    }
  }

  @override
  void step(double dt) {
    // 由透镜公式求像距：1/f = 1/u + 1/v
    // v > 0 表示在透镜另一侧成实像，v < 0 表示在物体同侧成虚像
    final v = 1 / (1 / _f - 1 / _u);
    _v = v.isFinite ? v : 0;
  }

  /// u == f 时平行光射出，不成像
  bool get _noImage => (_u - _f).abs() < 1e-6;

  String get _imageNature {
    if (_noImage) return '不成像（平行光射出）';
    if (_u > 2 * _f) return '倒立、缩小的实像';
    if (_u > _f) return '倒立、放大的实像';
    return '正立、放大的虚像';
  }

  @override
  SimSnapshot get snapshot {
    final m = _u > 0 ? (_v / _u).abs() : 0.0;
    return SimSnapshot(
      numbers: {
        'u': _u,
        'v': _v.abs(),
        'f': _f,
        'm': m,
        'twiceF': 2.0 * _f,
      },
      texts: {
        'formula': '1/f = 1/u + 1/v，m = v/u',
        'conclusion': _noImage
            ? '物距等于焦距，平行光经透镜后不再会聚'
            : (_v > 0
                ? '像距 ${Num.f(_v.abs(), digits: 1)} cm（透镜另一侧），像的性质：$_imageNature'
                : '像距 ${Num.f(_v.abs(), digits: 1)} cm（物体同侧），像的性质：$_imageNature'),
        'law': 'u > 2f 倒立缩小实像；f < u < 2f 倒立放大实像；u < f 正立放大虚像',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final axisY = size.height * 0.55;
    final cx = size.width * 0.5;
    final scale = size.height * 0.42 / 90;
    // 主轴
    LabPaint.line(canvas, Offset(0, axisY), Offset(size.width, axisY),
        color: AppColors.chartAxis, width: 1.4);
    // 凸透镜
    final lens = Path();
    const halfW = 9.0;
    final halfH = size.height * 0.3;
    lens.moveTo(cx, axisY - halfH);
    lens.quadraticBezierTo(cx + halfW, axisY, cx, axisY + halfH);
    lens.quadraticBezierTo(cx - halfW, axisY, cx, axisY - halfH);
    canvas.drawPath(
      lens,
      Paint()
        ..color = AppColors.info.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      lens,
      Paint()
        ..color = AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // 焦点
    final fx = _f * scale;
    LabPaint.circle(canvas, Offset(cx - fx, axisY), 3, color: AppColors.warning, fill: true);
    LabPaint.circle(canvas, Offset(cx + fx, axisY), 3, color: AppColors.warning, fill: true);
    LabPaint.label(canvas, 'F', Offset(cx + fx, axisY - 12),
        color: AppColors.warning, size: 11, center: true);
    // 物
    final objX = cx - _u * scale;
    final objH = size.height * 0.16;
    final objTop = Offset(objX, axisY - objH);
    LabPaint.arrow(canvas, Offset(objX, axisY), objTop, color: AppColors.warning, width: 3);
    LabPaint.label(canvas, '物', objTop + const Offset(-16, 0),
        color: AppColors.warning, size: 12, center: true);
    // 光线
    if (_v > 0 && _v.isFinite) {
      final imgX = cx + _v * scale;
      final imgH = objH * (_v / _u);
      // 平行主轴 → 过 F'
      final top = objTop;
      final mid = Offset(cx + fx, axisY);
      final past = Offset(imgX, axisY - imgH * (fx / (cx + fx - cx)));
      LabPaint.line(canvas, top, Offset(cx, top.dy), color: AppColors.warning, width: 1.4);
      LabPaint.line(canvas, Offset(cx, top.dy), past, color: AppColors.warning, width: 1.4);
      LabPaint.line(canvas, top, mid, color: AppColors.info, width: 1.4);
      LabPaint.line(canvas, mid, Offset(imgX, axisY - imgH), color: AppColors.info, width: 1.4);
      // 像
      final imgTop = Offset(imgX, axisY - imgH);
      LabPaint.arrow(canvas, Offset(imgX, axisY), imgTop,
          color: AppColors.primary, width: 3);
      LabPaint.label(canvas, '像', imgTop + const Offset(16, 0),
          color: AppColors.primary, size: 12, center: true);
    } else if (_v < 0 && _v.isFinite) {
      // 虚像：位于物体同侧，与物等高但放大
      final imgX = cx + _v * scale;
      final imgH = objH * (_v.abs() / _u);
      LabPaint.dashed(canvas, Offset(cx, axisY - objH), Offset(imgX, axisY - imgH),
          color: AppColors.primary);
      LabPaint.dashed(canvas, Offset(imgX, axisY), Offset(imgX, axisY - imgH),
          color: AppColors.primary);
      LabPaint.arrow(canvas, Offset(imgX, axisY), Offset(imgX, axisY - imgH),
          color: AppColors.primary, width: 3);
      LabPaint.label(canvas, '虚像', Offset(imgX, axisY - imgH - 12),
          color: AppColors.primary, size: 12, center: true);
    } else {
      LabPaint.label(canvas, '平行光射出，不成像', Offset(cx, axisY - 24),
          color: AppColors.warning, size: 12, center: true);
    }
    // 标注
    LabPaint.label(canvas, 'u = ${Num.f(_u, digits: 0)} cm', Offset(objX, axisY + 16),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.label(canvas, 'f = ${Num.f(_f, digits: 0)} cm', Offset(cx + fx + 14, axisY + 16),
        color: AppColors.warning, size: 11, left: true);
  }

  @override
  String get deviceLabel => '凸透镜成像';
}

/// 光的反射与折射
class RefractionModel extends SimModel {
  double _n1 = 1.0;
  double _n2 = 1.5;
  double _angle = 30;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'n2',
          label: '介质折射率 n₂',
          min: 1.0,
          max: 2.5,
          value: _n2,
          step: 0.05,
        ),
        SimControl(
          key: 'angle',
          label: '入射角',
          min: 0,
          max: 85,
          value: _angle,
          unit: '°',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'n2') _n2 = value;
    if (key == 'angle') _angle = value;
  }

  @override
  SimSnapshot get snapshot {
    final sin2 = _n1 / _n2 * math.sin(_angle * math.pi / 180);
    final refracted =
        sin2.abs() > 1 ? double.infinity : math.asin(sin2) * 180 / math.pi;
    return SimSnapshot(
      numbers: {
        'n1': _n1,
        'n2': _n2,
        'angle': _angle,
        'refracted': refracted,
      },
      texts: {
        'formula': 'n₁sinθ₁ = n₂sinθ₂',
        'conclusion': refracted.isInfinite
            ? '发生全反射，没有折射光线'
            : '折射角为 ${Num.f(refracted, digits: 1)}°，'
                '${_n2 > _n1 ? '光从空气进入 denser 介质，偏向法线' : '光从 denser 介质进入空气，偏离法线'}',
        'law': '光从空气斜射入水中时，折射角小于入射角',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.45;
    final len = size.height * 0.4;
    // 界面
    LabPaint.line(canvas, Offset(0, cy), Offset(size.width, cy),
        color: AppColors.chartAxis, width: 2);
    // 法线
    LabPaint.dashed(canvas, Offset(cx, cy - len), Offset(cx, cy + len),
        color: AppColors.textFaint);
    LabPaint.label(canvas, '法线', Offset(cx + 4, cy - len + 12),
        color: AppColors.textFaint, size: 10, left: true);
    final a = _angle * math.pi / 180;
    // 入射光
    final inc = Offset(cx - math.sin(a) * len, cy - math.cos(a) * len);
    LabPaint.arrow(canvas, inc, Offset(cx, cy), color: AppColors.warning, width: 2.2);
    LabPaint.label(canvas, '入射角 ${Num.f(_angle, digits: 0)}°',
        Offset(cx - math.sin(a) * len * 0.45, cy - math.cos(a) * len * 0.45 - 12),
        color: AppColors.warning, size: 11, center: true);
    // 反射光
    final refl = Offset(cx + math.sin(a) * len, cy - math.cos(a) * len);
    LabPaint.arrow(canvas, Offset(cx, cy), refl, color: AppColors.info, width: 2.2);
    LabPaint.label(canvas, '反射角 ${Num.f(_angle, digits: 0)}°',
        Offset(cx + math.sin(a) * len * 0.45, cy - math.cos(a) * len * 0.45 - 12),
        color: AppColors.info, size: 11, center: true);
    // 折射光
    final sin2 = _n1 / _n2 * math.sin(a);
    if (sin2.abs() <= 1) {
      final b = math.asin(sin2);
      final refr = Offset(cx + math.sin(b) * len, cy + math.cos(b) * len);
      LabPaint.arrow(canvas, Offset(cx, cy), refr, color: AppColors.primary, width: 2.2);
      LabPaint.label(canvas, '折射角 ${Num.f(b * 180 / math.pi, digits: 1)}°',
          Offset(cx + math.sin(b) * len * 0.45, cy + math.cos(b) * len * 0.45 + 16),
          color: AppColors.primary, size: 11, center: true);
    } else {
      LabPaint.label(canvas, '全反射', Offset(cx + 40, cy + 40),
          color: AppColors.danger, size: 12, left: true);
    }
    LabPaint.label(canvas, '空气 n₁=1.00', Offset(size.width * 0.06, cy - 12),
        color: AppColors.textDim, size: 11, left: true);
    LabPaint.label(canvas, '介质 n₂=${Num.f(_n2, digits: 2)}', Offset(size.width * 0.06, cy + 16),
        color: AppColors.textDim, size: 11, left: true);
  }

  @override
  String get deviceLabel => '光的折射';
}

/// 凸透镜焦距测定（光具座）
class FocalLengthModel extends SimModel {
  double _source = 0;
  double _screen = 0;
  double _lens = 0;
  bool _aligned = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'lens',
          label: '透镜位置',
          min: 10,
          max: 90,
          value: 40,
          unit: 'cm',
          step: 1,
        ),
        SimControl(
          key: 'screen',
          label: '光屏位置',
          min: 10,
          max: 90,
          value: 70,
          unit: 'cm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'lens':
        _lens = value;
      case 'screen':
        _screen = value;
    }
    _aligned = false;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '移动光源到同一高度',
          icon: Icons.height_rounded,
          run: () {
            _source = 10;
            _aligned = true;
          },
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final u = _lens - _source;
    final v = _screen - _lens;
    final f = (u * v) / (u + v);
    return SimSnapshot(
      numbers: {'u': u, 'v': v, 'f': f},
      texts: {
        'formula': '1/f = 1/u + 1/v',
        'conclusion': _aligned
            ? '光源、透镜、光屏三者已调到同一高度，可开始测量'
            : '请先把光源、透镜、光屏调到同一高度（点击「移动光源到同一高度」）',
        'law': '粗测焦距可令 u = v，此时 f = u/2',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.68;
    final scale = size.width / 110;
    final x = (double cm) => size.width * 0.06 + cm * scale;
    // 光具座
    LabPaint.line(canvas, Offset(0, baseY), Offset(size.width, baseY),
        color: AppColors.chartAxis, width: 3);
    for (var i = 0; i <= 100; i += 5) {
      LabPaint.line(canvas, Offset(x(i.toDouble()), baseY),
          Offset(x(i.toDouble()), baseY + (i % 10 == 0 ? 8 : 4)),
          color: AppColors.textFaint, width: 1);
    }
    // 光源
    final sx = x(_source);
    LabPaint.rect(
        canvas, Rect.fromLTWH(sx - 12, baseY - 40, 24, 30),
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '光源', Offset(sx, baseY - 50),
        color: AppColors.warning, size: 11, center: true);
    // 透镜
    final lx = x(_lens);
    LabPaint.line(canvas, Offset(lx, baseY - 34), Offset(lx, baseY - 6),
        color: AppColors.info, width: 3);
    LabPaint.label(canvas, '凸透镜', Offset(lx, baseY - 46),
        color: AppColors.info, size: 11, center: true);
    // 光屏
    final px = x(_screen);
    LabPaint.rect(
        canvas, Rect.fromLTWH(px - 3, baseY - 40, 6, 34),
        Paint()..color = AppColors.primary);
    LabPaint.label(canvas, '光屏', Offset(px, baseY - 50),
        color: AppColors.primary, size: 11, center: true);
    // 高度对齐提示
    final srcY = baseY - 40;
    if (_aligned) {
      LabPaint.dashed(canvas, Offset(sx, srcY), Offset(px, srcY),
          color: AppColors.success);
    }
    LabPaint.readout(canvas, '物距 u', '${Num.f(_lens - _source, digits: 1)} cm',
        at: Offset(size.width * 0.04, size.height * 0.06), accent: AppColors.warning);
    LabPaint.readout(canvas, '像距 v', '${Num.f(_screen - _lens, digits: 1)} cm',
        at: Offset(size.width * 0.04, size.height * 0.22), accent: AppColors.primary);
    LabPaint.readout(canvas, '焦距 f', '${Num.f((_lens - _source) * (_screen - _lens) / (_screen - _source), digits: 2)} cm',
        at: Offset(size.width * 0.04, size.height * 0.38), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '光具座';
}
