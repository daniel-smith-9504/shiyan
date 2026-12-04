import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 通用函数图像模型。
///
/// 中学数学里大量实验本质都是「改参数 → 看图像 → 读特征值」，
/// 用同一个模型覆盖二次函数、指数 / 对数函数、三角函数、导数切线、
/// 数列点列与圆锥曲线，避免为每个实验单独写绘制代码。
class CurveLabModel extends SimModel {
  CurveLabModel({int kind = 0}) {
    _kind = kind;
    _initDefaults();
  }

  /// 0 二次函数 / 1 指数 / 2 对数 / 3 三角 / 4 导数切线 / 5 数列 / 6 椭圆
  int _kind = 0;

  double _a = 1;
  double _b = 0;
  double _c = 0;
  double _x0 = 1;
  int _n = 5;

  static const List<String> kindLabels = [
    '二次函数 y = ax² + bx + c',
    '指数函数 y = c·a^x',
    '对数函数 y = c·log_a x',
    '三角函数 y = A·sin(ωx + φ)',
    '导数与切线',
    '等差数列',
    '椭圆',
  ];

  void _initDefaults() {
    switch (_kind) {
      case 0:
      case 4:
        _a = 1;
        _b = 0;
        _c = 0;
        _x0 = 1;
      case 1:
        _a = 2;
        _c = 1;
        _x0 = 1;
      case 2:
        _a = 2;
        _c = 1;
        _x0 = 2;
      case 3:
        _a = 1;
        _b = 1;
        _c = 0;
        _x0 = 0;
      case 5:
        _a = 1;
        _b = 2;
        _n = 5;
      case 6:
        _a = 4;
        _b = 3;
        _x0 = 2;
    }
  }

  @override
  List<SimControl> get controls {
    switch (_kind) {
      case 1:
        return [
          _num('a', '底数 a', 1.1, 3, _a, step: 0.1),
          _num('c', '系数 c', 0.5, 3, _c, step: 0.1),
          _num('x0', '取值点 x0', -3, 3, _x0, step: 0.2),
        ];
      case 2:
        return [
          _num('a', '底数 a', 1.1, 3, _a, step: 0.1),
          _num('c', '系数 c', 0.5, 3, _c, step: 0.1),
          _num('x0', '取值点 x0', 0.2, 4, _x0, step: 0.2),
        ];
      case 3:
        return [
          _num('a', '振幅 A', 0.5, 3, _a, step: 0.1),
          _num('b', '角频率 ω', 0.5, 3, _b, step: 0.1),
          _num('c', '初相 φ', -3.1, 3.1, _c, step: 0.1),
          _num('x0', '取值点 x0', -6.2, 6.2, _x0, step: 0.2),
        ];
      case 5:
        return [
          _num('a', '首项 a₁', -5, 10, _a, step: 0.5),
          _num('b', '公差 d', -3, 3, _b, step: 0.5),
          _num('n', '项数 n', 1, 12, _n.toDouble(), step: 1),
        ];
      case 6:
        return [
          _num('a', '长半轴 a', 1, 5, _a, step: 0.1),
          _num('b', '短半轴 b', 0.5, 4.9, _b, step: 0.1),
          _num('x0', '横坐标 x0', -4, 4, _x0, step: 0.1),
        ];
      default:
        return [
          _num('a', '二次项系数 a', -3, 3, _a, step: 0.5),
          _num('b', '一次项系数 b', -4, 4, _b, step: 0.5),
          _num('c', '常数项 c', -5, 5, _c, step: 0.5),
          _num('x0', '取值点 x0', -4, 4, _x0, step: 0.5),
        ];
    }
  }

  SimControl _num(
    String key,
    String label,
    double min,
    double max,
    double value, {
    required double step,
  }) =>
      SimControl(
        key: key,
        label: label,
        min: min,
        max: max,
        value: value.clamp(min, max),
        step: step,
      );

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'kind':
        _kind = value.round().clamp(0, kindLabels.length - 1);
        _initDefaults();
      case 'a':
        _a = value;
      case 'b':
        _b = value;
      case 'c':
        _c = value;
      case 'x0':
        _x0 = value;
      case 'n':
        _n = value.round().clamp(1, 12);
    }
  }

  /// 图像函数
  double _f(double x) {
    switch (_kind) {
      case 0:
      case 4:
        return _a * x * x + _b * x + _c;
      case 1:
        return _c * math.pow(_a, x).toDouble();
      case 2:
        if (x <= 0) return double.nan;
        return _c * math.log(x) / math.log(_a);
      case 3:
        return _a * math.sin(_b * x + _c);
      case 6:
        if (_a <= 0) return double.nan;
        final t = 1 - (x * x) / (_a * _a);
        if (t < 0) return double.nan;
        return _b * math.sqrt(t);
      default:
        return 0;
    }
  }

  double get _slope {
    const h = 1e-4;
    final y1 = _f(_x0 + h);
    final y0 = _f(_x0);
    if (y1.isNaN || y0.isNaN) return 0;
    return (y1 - y0) / h;
  }

  @override
  SimSnapshot get snapshot {
    final numbers = <String, double>{
      'kind': _kind.toDouble(),
      'a': _a,
      'b': _b,
      'c': _c,
      'x0': _x0,
      'n': _n.toDouble(),
    };
    final texts = <String, String>{};

    switch (_kind) {
      case 0:
        final y0 = _f(_x0);
        numbers['y0'] = y0.isFinite ? y0 : 0;
        numbers['vertexX'] = _a.abs() < 1e-9 ? 0 : -_b / (2 * _a);
        numbers['vertexY'] =
            _a.abs() < 1e-9 ? 0 : _a * math.pow(-_b / (2 * _a), 2).toDouble() +
                _b * (-_b / (2 * _a)) +
                _c;
        numbers['delta'] = _b * _b - 4 * _a * _c;
        numbers['f1'] = _f(1);
        numbers['f2'] = _f(2);
        texts['formula'] = 'y = ${Num.f(_a)}x² + ${Num.f(_b)}x + ${Num.f(_c)}';
        texts['feature'] = _a > 0 ? '开口向上，有最小值' : (_a < 0 ? '开口向下，有最大值' : '不是二次函数');
      case 1:
        numbers['y0'] = _f(_x0);
        numbers['f1'] = _f(1);
        numbers['f2'] = _f(2);
        texts['formula'] = 'y = ${Num.f(_c)} × ${Num.f(_a)}^x';
        texts['feature'] = _a > 1 ? '底数 a > 1，函数单调递增' : '底数 0 < a < 1，函数单调递减';
      case 2:
        numbers['y0'] = _f(_x0);
        numbers['f1'] = _f(1);
        numbers['f2'] = _f(2);
        texts['formula'] = 'y = ${Num.f(_c)} × log_${Num.f(_a)} x';
        texts['feature'] = _a > 1 ? '底数 a > 1，函数在定义域上单调递增' : '底数 0 < a < 1，函数单调递减';
      case 3:
        numbers['y0'] = _f(_x0);
        numbers['amp'] = _a;
        numbers['period'] = 2 * math.pi / _b;
        numbers['f0'] = _f(0);
        texts['formula'] =
            'y = ${Num.f(_a)}·sin(${Num.f(_b)}x + ${Num.f(_c)})';
        texts['feature'] =
            '周期 T = 2π/ω = ${Num.f(2 * math.pi / _b)}';
      case 4:
        numbers['y0'] = _f(_x0);
        numbers['slope'] = _slope;
        numbers['tangentB'] = _f(_x0) - _slope * _x0;
        texts['formula'] = 'y = ${Num.f(_a)}x² + ${Num.f(_b)}x + ${Num.f(_c)}';
        texts['feature'] =
            '在 x = ${Num.f(_x0)} 处的切线斜率 k = ${Num.f(_slope)}';
      case 5:
        final an = _a + (_n - 1) * _b;
        final sn = _n * _a + _n * (_n - 1) / 2 * _b;
        numbers['an'] = an;
        numbers['sn'] = sn;
        numbers['a1'] = _a;
        numbers['d'] = _b;
        texts['formula'] = 'an = a1 + (n−1)d';
        texts['feature'] = 'a$_n = ${Num.f(an)}，前 $_n 项和 S$_n = ${Num.f(sn)}';
      case 6:
        final major = math.max(_a, _b);
        final minor = math.min(_a, _b);
        final c2 = major * major - minor * minor;
        numbers['ecc'] = math.sqrt(c2) / major;
        numbers['focus'] = math.sqrt(c2);
        numbers['y0'] = _f(_x0);
        texts['formula'] = 'x²/${Num.f(_a * _a)} + y²/${Num.f(_b * _b)} = 1';
        texts['feature'] =
            '长半轴 a = ${Num.f(major)}，短半轴 b = ${Num.f(minor)}，离心率 e = ${Num.f(math.sqrt(c2) / major)}';
    }
    return SimSnapshot(numbers: numbers, texts: texts);
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(
        size.width * 0.09, size.height * 0.08, size.width * 0.82, size.height * 0.56);
    LabPaint.gridIn(canvas, area, rows: 8, cols: 10);
    LabPaint.axes(canvas, area, xLabel: 'x', yLabel: 'y');

    final pts = <Offset>[];
    final samples = <({double x, double y})>[];

    if (_kind == 5) {
      for (var i = 1; i <= 12; i++) {
        samples.add((x: i.toDouble(), y: _a + (i - 1) * _b));
      }
    } else {
      final xMin = _kind == 2 ? 0.05 : (_kind == 6 ? -_a : -5.0);
      final xMax = _kind == 2 ? 5.0 : (_kind == 6 ? _a : 5.0);
      const count = 160;
      for (var i = 0; i <= count; i++) {
        final x = xMin + (xMax - xMin) * i / count;
        final y = _f(x);
        if (y.isNaN || y.isInfinite) continue;
        samples.add((x: x, y: y));
      }
    }

    // 自适应纵轴范围
    var yMin = -6.0;
    var yMax = 6.0;
    if (samples.isNotEmpty) {
      final ys = samples.map((e) => e.y).where((y) => y.abs() < 60).toList();
      if (ys.isNotEmpty) {
        yMin = ys.reduce(math.min);
        yMax = ys.reduce(math.max);
        if ((yMax - yMin).abs() < 1e-6) {
          yMin -= 2;
          yMax += 2;
        }
        final pad = (yMax - yMin) * 0.15;
        yMin -= pad;
        yMax += pad;
      }
    }

    final xMin = _kind == 5
        ? 0.5
        : (_kind == 2 ? 0.0 : (_kind == 6 ? -_a : -5.0));
    final xMax = _kind == 5
        ? 12.5
        : (_kind == 2 ? 5.0 : (_kind == 6 ? _a : 5.0));

    Offset map(double x, double y) => Offset(
          area.left + (x - xMin) / (xMax - xMin) * area.width,
          area.bottom - (y - yMin) / (yMax - yMin) * area.height,
        );

    for (final s in samples) {
      if (s.y < yMin - (yMax - yMin) || s.y > yMax + (yMax - yMin)) continue;
      pts.add(map(s.x, s.y));
    }

    if (_kind == 5) {
      LabPaint.polyline(canvas, pts, color: AppColors.info, width: 1.4);
      LabPaint.dots(canvas, pts, color: AppColors.primary, r: 3.4);
    } else {
      LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2.2);
    }

    // 取值点
    if (_kind == 0 || _kind == 1 || _kind == 2 || _kind == 3 || _kind == 6) {
      final y = _f(_x0);
      if (y.isFinite) {
        canvas.drawCircle(
            map(_x0, y), 4.5, Paint()..color = AppColors.warning);
      }
    }

    // 切线
    if (_kind == 4) {
      final y0 = _f(_x0);
      final k = _slope;
      final p1 = map(_x0 - 1.6, y0 - k * 1.6);
      final p2 = map(_x0 + 1.6, y0 + k * 1.6);
      LabPaint.dashed(canvas, p1, p2, color: AppColors.warning);
      canvas.drawCircle(
          map(_x0, y0), 4.5, Paint()..color = AppColors.warning);
      LabPaint.label(canvas, '切线', p2 + const Offset(6, -8),
          color: AppColors.warning, size: 11);
    }

    final snap = snapshot;
    final rows = <(String, String)>[];
    if (_kind == 0) {
      rows.add(('顶点 x', Num.f(snap.number('vertexX'))));
      rows.add(('顶点 y', Num.f(snap.number('vertexY'))));
      rows.add(('判别式 Δ', Num.f(snap.number('delta'))));
      rows.add(('f(x0)', Num.f(snap.number('y0'))));
    } else if (_kind == 4) {
      rows.add(('f(x0)', Num.f(snap.number('y0'))));
      rows.add(('切线斜率 k', Num.f(snap.number('slope'))));
      rows.add(('切线截距 b', Num.f(snap.number('tangentB'))));
    } else if (_kind == 5) {
      rows.add(('第 n 项 an', Num.f(snap.number('an'))));
      rows.add(('前 n 项和 Sn', Num.f(snap.number('sn'))));
      rows.add(('首项 a₁', Num.f(snap.number('a1'))));
      rows.add(('公差 d', Num.f(snap.number('d'))));
    } else if (_kind == 6) {
      rows.add(('离心率 e', Num.f(snap.number('ecc'), digits: 3)));
      rows.add(('焦距 c', Num.f(snap.number('focus'))));
      rows.add(('该点纵坐标', Num.f(snap.number('y0'))));
    } else {
      rows.add(('f(x0)', Num.f(snap.number('y0'))));
      if (_kind == 3) {
        rows.add(('周期 T', Num.f(snap.number('period'))));
        rows.add(('振幅 A', Num.f(snap.number('amp'))));
      } else {
        rows.add(('f(1)', Num.f(snap.number('f1'))));
        rows.add(('f(2)', Num.f(snap.number('f2'))));
      }
    }
    LabPaint.readoutRow(
      canvas,
      rows,
      area: Rect.fromLTWH(size.width * 0.06, size.height * 0.70,
          size.width * 0.88, size.height * 0.16),
      accent: AppColors.primary,
    );

    final feature = snap.text('feature');
    if (feature.isNotEmpty) {
      LabPaint.label(canvas, feature, Offset(size.width * 0.5, size.height * 0.93),
          color: AppColors.textDim, size: 11.5, center: true);
    }
  }

  @override
  String get deviceLabel => '函数图像';
}
