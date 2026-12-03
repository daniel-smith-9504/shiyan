import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 一次函数与反比例函数图像
///
/// 滑块控制 k 与 b，观察直线 y = kx + b 与双曲线 y = k/x 的形状变化，
/// 并在坐标系中标出与坐标轴的交点。
class LinearFunctionModel extends SimModel {
  double _k = 1.0;
  double _b = 0.0;
  double _c = 1.0;
  int _func = 0; // 0 = 一次函数, 1 = 反比例函数

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'func',
          label: '函数类型',
          min: 0,
          max: 1,
          value: 0,
          divisions: 2,
          optionLabels: const ['一次函数 y = kx + b', '反比例函数 y = k/x'],
          step: 1,
        ),
        SimControl(
          key: 'k',
          label: '系数 k',
          min: -3,
          max: 3,
          value: 1,
          step: 0.5,
        ),
        SimControl(
          key: 'b',
          label: '常数项 b',
          min: -4,
          max: 4,
          value: 0,
          step: 0.5,
        ),
        SimControl(
          key: 'c',
          label: '反比例函数 k',
          min: 0.5,
          max: 4,
          value: 1,
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'func':
        _func = value.round();
      case 'k':
        _k = value;
      case 'b':
        _b = value;
      case 'c':
        _c = value;
    }
  }

  /// 图像与 x 轴的交点（一次函数）
  double? get _xIntercept => _k.abs() < 1e-9 ? null : -_b / _k;

  /// 图像与 y 轴的交点
  double get _yIntercept => _b;

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'k': _k,
          'b': _b,
          'c': _c,
          'xIntercept': _xIntercept ?? 0,
          'yIntercept': _yIntercept,
          'func': _func.toDouble(),
        },
        texts: {
          'equation': _func == 0
              ? 'y = ${Num.f(_k, digits: 2)}x ${_b >= 0 ? '+' : '-'} ${Num.f(_b.abs(), digits: 2)}'
              : 'y = ${Num.f(_c, digits: 2)}/x',
          'note': _func == 0
              ? 'k 决定倾斜方向与陡峭程度，b 决定图像上下平移；k = 0 时平行于 x 轴'
              : 'k > 0 时图像在第一、三象限；k < 0 时图像在第二、四象限',
          'conclusion': _func == 0
              ? (_k > 0
                  ? 'k > 0，y 随 x 增大而增大'
                  : (_k < 0 ? 'k < 0，y 随 x 增大而减小' : 'k = 0，图像与 x 轴平行'))
              : '反比例函数是双曲线，不经过原点，两支分别在第一、三象限',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(
        size.width * 0.06, size.height * 0.08, size.width * 0.62, size.height * 0.72);
    final cx = area.left + area.width / 2;
    final cy = area.top + area.height / 2;
    final unit = math.min(area.width, area.height) / 2 / 4.5;

    // 网格与坐标轴
    LabPaint.gridIn(canvas, area, rows: 9, cols: 9);
    canvas.drawLine(Offset(area.left, cy), Offset(area.right, cy),
        Paint()..color = AppColors.chartAxis..strokeWidth = 1.4);
    canvas.drawLine(Offset(cx, area.top), Offset(cx, area.bottom),
        Paint()..color = AppColors.chartAxis..strokeWidth = 1.4);
    LabPaint.label(canvas, 'x', Offset(area.right - 6, cy - 8),
        color: AppColors.textFaint, size: 11);
    LabPaint.label(canvas, 'y', Offset(cx + 8, area.top + 6),
        color: AppColors.textFaint, size: 11);

    if (_func == 0) {
      // 一次函数图像
      final pts = <Offset>[];
      for (var i = 0; i <= 120; i++) {
        final x = -4.5 + 9 * i / 120;
        final y = _k * x + _b;
        if (y.abs() > 5) continue;
        pts.add(Offset(cx + x * unit, cy - y * unit));
      }
      LabPaint.polyline(canvas, pts, color: AppColors.primary, width: 2.4);
    } else {
      // 反比例函数图像
      for (final sign in [1.0, -1.0]) {
        final pts = <Offset>[];
        for (var i = 0; i <= 120; i++) {
          final x = sign * (0.2 + 4.3 * i / 120);
          final y = _c / x;
          if (y.abs() > 5) continue;
          pts.add(Offset(cx + x * unit, cy - y * unit));
        }
        LabPaint.polyline(canvas, pts, color: AppColors.success, width: 2.4);
      }
    }

    // 与坐标轴的交点
    final xi = _xIntercept;
    if (xi != null && xi.abs() <= 4.5) {
      final p = Offset(cx + xi * unit, cy);
      canvas.drawCircle(p, 5, Paint()..color = AppColors.warning);
      LabPaint.label(canvas, '(${Num.f(xi, digits: 2)}, 0)', Offset(p.dx, p.dy - 14),
          color: AppColors.warning, size: 10, center: true);
    }
    if (_b.abs() <= 4.5) {
      final p = Offset(cx, cy - _b * unit);
      canvas.drawCircle(p, 5, Paint()..color = AppColors.danger);
      LabPaint.label(canvas, '(0, ${Num.f(_b, digits: 2)})', Offset(p.dx + 26, p.dy),
          color: AppColors.danger, size: 10);
    }

    LabPaint.readoutRow(
      canvas,
      [
        ('系数 k', Num.f(_k, digits: 2)),
        ('常数 b', Num.f(_b, digits: 2)),
        ('与 x 轴交点', xi == null ? '无' : Num.f(xi, digits: 2)),
      ],
      area: Rect.fromLTWH(size.width * 0.7, size.height * 0.08, size.width * 0.28, 44),
      accent: AppColors.primary,
    );
  }

  @override
  String get deviceLabel => '直角坐标系';
}

/// 三角形面积与勾股定理探究
///
/// 拖动顶点改变三角形形状，实时计算三边长、面积与各角，
/// 验证勾股定理并演示「勾股定理的面积证明法」。
class TriangleModel extends SimModel {
  double _ax = -2.0;
  double _ay = -1.5;
  double _bx = 2.5;
  double _by = -1.5;
  double _cx = 0.0;
  double _cy = 2.5;
  int _shape = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
            key: 'shape', label: '三角形形状', min: 0, max: 3, value: 0,
            divisions: 4,
            optionLabels: const ['一般三角形', '直角三角形', '等腰三角形', '等边三角形'],
            step: 1),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'shape') _setShape(value.round());
  }

  @override
  List<SimAction> get actions => [
        SimAction(label: '一般三角形', icon: Icons.change_history, run: () => _setShape(0)),
        SimAction(label: '直角三角形', icon: Icons.change_history, run: () => _setShape(1)),
        SimAction(label: '等腰三角形', icon: Icons.vertical_align_center, run: () => _setShape(2)),
        SimAction(label: '等边三角形', icon: Icons.hexagon_outlined, run: () => _setShape(3)),
      ];

  void _setShape(int shape) {
    _shape = shape;
    switch (shape) {
      case 0:
        _ax = -2.0; _ay = -1.5; _bx = 2.5; _by = -1.5; _cx = 0.0; _cy = 2.5;
      case 1:
        _ax = -2.0; _ay = -1.5; _bx = 2.0; _by = -1.5; _cx = 2.0; _cy = 1.5;
      case 2:
        _ax = -2.0; _ay = -1.5; _bx = 2.0; _by = -1.5; _cx = 0.0; _cy = 2.2;
      case 3:
        _ax = -2.2; _ay = -1.3; _bx = 2.2; _by = -1.3; _cx = 0.0; _cy = 2.5;
    }
  }

  double get _aLen => math.sqrt((_bx - _cx) * (_bx - _cx) + (_by - _cy) * (_by - _cy));
  double get _bLen => math.sqrt((_ax - _cx) * (_ax - _cx) + (_ay - _cy) * (_ay - _cy));
  double get _cLen => math.sqrt((_bx - _ax) * (_bx - _ax) + (_by - _ay) * (_by - _ay));

  double get _area {
    final s = (_aLen + _bLen + _cLen) / 2;
    return math.sqrt(math.max(0, s * (s - _aLen) * (s - _bLen) * (s - _cLen)));
  }

  /// 三个内角（度）
  List<double> get _angles {
    double angleAt(double ax, double ay, double bx, double by, double cx, double cy) {
      final v1 = math.sqrt((ax - bx) * (ax - bx) + (ay - by) * (ay - by));
      final v2 = math.sqrt((ax - cx) * (ax - cx) + (ay - cy) * (ay - cy));
      final dot = (bx - ax) * (cx - ax) + (by - ay) * (cy - ay);
      final cos = dot / (v1 * v2).clamp(1e-9, double.infinity);
      return math.acos(cos.clamp(-1.0, 1.0)) * 180 / math.pi;
    }

    return [
      angleAt(_ax, _ay, _bx, _by, _cx, _cy),
      angleAt(_bx, _by, _ax, _ay, _cx, _cy),
      angleAt(_cx, _cy, _ax, _ay, _bx, _by),
    ];
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'a': _aLen,
          'b': _bLen,
          'c': _cLen,
          'area': _area,
          'angleA': _angles[0],
          'angleB': _angles[1],
          'angleC': _angles[2],
          'pythagoras': _aLen * _aLen + _bLen * _bLen - _cLen * _cLen,
          'shape': _shape.toDouble(),
        },
        texts: {
          'note': '任一直角三角形都满足 a² + b² = c²；任意三角形三内角之和等于 180°',
          'conclusion': '当前三角形面积 ${Num.f(_area, digits: 2)}，'
              '三边长分别为 ${Num.f(_aLen, digits: 2)}、${Num.f(_bLen, digits: 2)}、${Num.f(_cLen, digits: 2)}',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(
        size.width * 0.06, size.height * 0.08, size.width * 0.56, size.height * 0.72);
    final cx = area.left + area.width / 2;
    final cy = area.top + area.height / 2;
    final unit = math.min(area.width, area.height) / 2 / 4.0;

    LabPaint.gridIn(canvas, area, rows: 8, cols: 8);
    canvas.drawLine(Offset(area.left, cy), Offset(area.right, cy),
        Paint()..color = AppColors.chartAxis..strokeWidth = 1.4);
    canvas.drawLine(Offset(cx, area.top), Offset(cx, area.bottom),
        Paint()..color = AppColors.chartAxis..strokeWidth = 1.4);

    final pa = Offset(cx + _ax * unit, cy - _ay * unit);
    final pb = Offset(cx + _bx * unit, cy - _by * unit);
    final pc = Offset(cx + _cx * unit, cy - _cy * unit);

    // 填充三角形
    final path = Path()..moveTo(pa.dx, pa.dy);
    path.lineTo(pb.dx, pb.dy);
    path.lineTo(pc.dx, pc.dy);
    path.close();
    canvas.drawPath(path, Paint()..color = AppColors.primary.withValues(alpha: 0.18));

    // 三边
    LabPaint.polyline(canvas, [pa, pb], color: AppColors.primary, width: 2.4);
    LabPaint.polyline(canvas, [pb, pc], color: AppColors.success, width: 2.4);
    LabPaint.polyline(canvas, [pc, pa], color: AppColors.danger, width: 2.4);

    // 顶点
    for (final (p, name, color) in [
      (pa, 'A', AppColors.primary),
      (pb, 'B', AppColors.success),
      (pc, 'C', AppColors.danger),
    ]) {
      canvas.drawCircle(p, 5, Paint()..color = color);
      LabPaint.label(canvas, name, Offset(p.dx + 12, p.dy - 10),
          color: color, size: 12, weight: FontWeight.w700);
    }

    // 边长标注
    LabPaint.label(canvas, 'c = ${Num.f(_cLen, digits: 2)}',
        Offset((pa.dx + pb.dx) / 2, (pa.dy + pb.dy) / 2 + 14),
        color: AppColors.primary, size: 10, center: true);
    LabPaint.label(canvas, 'a = ${Num.f(_aLen, digits: 2)}',
        Offset((pb.dx + pc.dx) / 2 + 12, (pb.dy + pc.dy) / 2),
        color: AppColors.success, size: 10, center: true);
    LabPaint.label(canvas, 'b = ${Num.f(_bLen, digits: 2)}',
        Offset((pc.dx + pa.dx) / 2 - 14, (pc.dy + pa.dy) / 2),
        color: AppColors.danger, size: 10, center: true);

    LabPaint.readoutRow(
      canvas,
      [
        ('面积', Num.f(_area, digits: 2)),
        ('∠A', '${Num.f(_angles[0], digits: 1)}°'),
        ('∠B', '${Num.f(_angles[1], digits: 1)}°'),
        ('∠C', '${Num.f(_angles[2], digits: 1)}°'),
      ],
      area: Rect.fromLTWH(size.width * 0.64, size.height * 0.08, size.width * 0.34, 44),
      accent: AppColors.primary,
    );

    // 勾股定理验证条
    final barX = size.width * 0.64;
    final barY = size.height * 0.28;
    final barW = size.width * 0.34;
    final barH = size.height * 0.2;
    LabPaint.label(canvas, '勾股定理验证', Offset(barX, barY - 8),
        color: AppColors.textDim, size: 11);
    final sqA = _aLen * _aLen;
    final sqB = _bLen * _bLen;
    final sqC = _cLen * _cLen;
    final maxSq = math.max(math.max(sqA, sqB), sqC).clamp(1e-9, double.infinity);
    final rows = [
      ('a²', sqA, AppColors.success),
      ('b²', sqB, AppColors.info),
      ('c²', sqC, AppColors.danger),
    ];
    for (var i = 0; i < rows.length; i++) {
      final y = barY + i * (barH / 3.4);
      LabPaint.label(canvas, rows[i].$1, Offset(barX, y + 8),
          color: AppColors.textDim, size: 11);
      final w = barW * 0.62 * (rows[i].$2 / maxSq);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(barX + 28, y, math.max(2, w), 14),
            const Radius.circular(3)),
        Paint()..color = rows[i].$3,
      );
      LabPaint.label(canvas, Num.f(rows[i].$2, digits: 2),
          Offset(barX + 32 + math.max(2, w), y + 8),
          color: AppColors.textDim, size: 10);
    }
  }

  @override
  String get deviceLabel => '几何画板';
}

/// 统计图表：柱状图与折线图
///
/// 展示一组数据的频数分布，可切换统计图类型并观察平均数、中位数的变化。
class StatisticsModel extends SimModel {
  int _chartType = 0; // 0 柱状图 1 折线图
  int _groupCount = 5;

  static const _data = [12.0, 15.0, 18.0, 15.0, 20.0, 22.0, 18.0, 25.0, 20.0, 24.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'chart',
          label: '图表类型',
          min: 0,
          max: 1,
          value: 0,
          divisions: 2,
          optionLabels: const ['柱状图', '折线图'],
          step: 1,
        ),
        SimControl(
          key: 'group',
          label: '分组数',
          min: 3,
          max: 10,
          value: 5,
          divisions: 8,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'chart') _chartType = value.round();
    if (key == 'group') _groupCount = value.round();
  }

  /// 分组后的频数
  List<double> get _freq {
    final lo = 10.0;
    final hi = 26.0;
    final w = (hi - lo) / _groupCount;
    final freq = List<double>.filled(_groupCount, 0);
    for (final v in _data) {
      var i = ((v - lo) / w).floor();
      if (i >= _groupCount) i = _groupCount - 1;
      if (i < 0) i = 0;
      freq[i] += 1;
    }
    return freq;
  }

  double get _mean {
    final s = _data.reduce((a, b) => a + b);
    return s / _data.length;
  }

  double get _median {
    final sorted = [..._data]..sort();
    final n = sorted.length;
    return n.isOdd ? sorted[n ~/ 2] : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'mean': _mean,
          'median': _median,
          'count': _data.length.toDouble(),
          'max': _data.reduce(math.max),
          'min': _data.reduce(math.min),
          'chart': _chartType.toDouble(),
          'group': _groupCount.toDouble(),
        },
        texts: {
          'note': '柱状图能直观反映各组的频数分布，便于比较各组数据多少',
          'conclusion': '这组数据的平均数是 ${Num.f(_mean, digits: 2)}，'
              '中位数是 ${Num.f(_median, digits: 2)}，共 ${_data.length} 个数据',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(
        size.width * 0.08, size.height * 0.14, size.width * 0.56, size.height * 0.6);
    final freq = _freq;
    final maxF = freq.reduce(math.max).clamp(1, double.infinity);

    LabPaint.gridIn(canvas, area, rows: 4, cols: freq.length);
    LabPaint.axes(canvas, area, xLabel: '成绩分组', yLabel: '频数');

    final bw = area.width / freq.length;
    if (_chartType == 0) {
      for (var i = 0; i < freq.length; i++) {
        final h = area.height * freq[i] / maxF;
        final r = Rect.fromLTWH(
            area.left + i * bw + bw * 0.15, area.bottom - h, bw * 0.7, h);
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(3)),
          Paint()..color = AppColors.primary.withValues(alpha: 0.85),
        );
        LabPaint.label(canvas, freq[i].toInt().toString(),
            Offset(r.center.dx, r.top - 8),
            color: AppColors.textDim, size: 10, center: true);
      }
    } else {
      final pts = <Offset>[];
      for (var i = 0; i < freq.length; i++) {
        pts.add(Offset(area.left + (i + 0.5) * bw,
            area.bottom - area.height * freq[i] / maxF));
      }
      LabPaint.polyline(canvas, pts, color: AppColors.success, width: 2.6);
      for (final p in pts) {
        canvas.drawCircle(p, 4, Paint()..color = AppColors.warning);
      }
    }

    LabPaint.readoutRow(
      canvas,
      [
        ('平均数', Num.f(_mean, digits: 2)),
        ('中位数', Num.f(_median, digits: 2)),
        ('数据个数', '${_data.length}'),
      ],
      area: Rect.fromLTWH(size.width * 0.68, size.height * 0.12, size.width * 0.3, 44),
      accent: AppColors.primary,
    );

    // 原始数据点
    LabPaint.label(canvas, '原始数据（点图）', Offset(size.width * 0.68, size.height * 0.28),
        color: AppColors.textDim, size: 11);
    for (var i = 0; i < _data.length; i++) {
      final row = i ~/ 5;
      final col = i % 5;
      final px = size.width * 0.7 + col * size.width * 0.05;
      final py = size.height * 0.34 + row * size.height * 0.06;
      canvas.drawCircle(Offset(px, py), 4, Paint()..color = AppColors.info);
      LabPaint.label(canvas, _data[i].toInt().toString(), Offset(px, py + 12),
          color: AppColors.textFaint, size: 9, center: true);
    }
  }

  @override
  String get deviceLabel => '统计图表';
}

/// 圆的面积与周长
///
/// 拖动半径滑块，直观展示圆周长、面积随半径的变化，并对比「周长与直径」「面积与半径平方」的比例关系。
class CircleModel extends SimModel {
  double _r = 2.0;

  @override
  List<SimControl> get controls => [
        SimControl(
            key: 'r', label: '半径 r', min: 0.5, max: 5, value: 2, unit: 'cm', step: 0.5),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'r') _r = value;
  }

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'r': _r,
          'd': 2 * _r,
          'circumference': 2 * math.pi * _r,
          'area': math.pi * _r * _r,
          'ratio': 2 * math.pi,
        },
        texts: {
          'formula': 'C = 2πr = ${Num.f(2 * math.pi * _r, digits: 2)} cm；'
              'S = πr² = ${Num.f(math.pi * _r * _r, digits: 2)} cm²',
          'note': '圆的周长与半径成正比，面积与半径的平方成正比',
          'conclusion': 'C/d = π 恒为 ${Num.f(2 * math.pi, digits: 4)}，这是圆周率的意义',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.3;
    final cy = size.height * 0.48;
    final maxR = 5.0;
    final unit = (size.height * 0.32) / maxR;
    final r = _r * unit;

    // 方格背景，便于估算面积
    final gridArea = Rect.fromLTWH(cx - size.height * 0.32, cy - size.height * 0.32,
        size.height * 0.64, size.height * 0.64);
    LabPaint.gridIn(canvas, gridArea, rows: 10, cols: 10);

    canvas.drawCircle(cx == cx ? Offset(cx, cy) : Offset(cx, cy), r,
        Paint()..color = AppColors.primary.withValues(alpha: 0.2));
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = AppColors.primary);

    // 半径
    LabPaint.arrow(canvas, Offset(cx, cy), Offset(cx + r, cy),
        color: AppColors.danger, width: 2);
    LabPaint.label(canvas, 'r = ${Num.f(_r, digits: 1)}',
        Offset(cx + r / 2, cy - 12), color: AppColors.danger, size: 11, center: true);

    // 圆心
    canvas.drawCircle(Offset(cx, cy), 3, Paint()..color = AppColors.text);
    LabPaint.label(canvas, 'O', Offset(cx - 10, cy - 10),
        color: AppColors.textDim, size: 11);

    // 内接正方形（面积对比）
    final sq = r * math.sqrt(2);
    canvas.drawRect(Rect.fromLTWH(cx - sq / 2, cy - sq / 2, sq, sq),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.success);

    LabPaint.readoutRow(
      canvas,
      [
        ('周长 C', '${Num.f(2 * math.pi * _r, digits: 2)} cm'),
        ('面积 S', '${Num.f(math.pi * _r * _r, digits: 2)} cm²'),
      ],
      area: Rect.fromLTWH(size.width * 0.58, size.height * 0.14, size.width * 0.38, 44),
      accent: AppColors.primary,
    );

    LabPaint.label(canvas, '内接正方形面积 ${Num.f(sq * sq, digits: 2)} cm² < 圆面积',
        Offset(size.width * 0.58, size.height * 0.3),
        color: AppColors.success, size: 11);
  }

  @override
  String get deviceLabel => '圆规';
}
