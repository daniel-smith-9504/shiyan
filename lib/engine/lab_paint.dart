import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// 仿真画布的公共绘制工具
class LabPaint {
  const LabPaint._();

  /// 面板底
  static void panel(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.bgPanel,
    );
  }

  /// 细网格
  static void grid(Canvas canvas, Size size, {double step = 28}) {
    final p = Paint()
      ..color = AppColors.divider.withValues(alpha: 0.55)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  /// 文字标签。at 为标签中心或左下角（center 决定）
  static void label(
    Canvas canvas,
    String text,
    Offset at, {
    Color color = AppColors.text,
    double size = 12,
    bool center = false,
    bool left = false,
    bool right = false,
    FontWeight weight = FontWeight.w400,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          fontFamily: 'KaiwuSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final o = center
        ? Offset(at.dx - tp.width / 2, at.dy - tp.height / 2)
        : left
            ? Offset(at.dx, at.dy - tp.height / 2)
            : right
                ? Offset(at.dx - tp.width, at.dy - tp.height / 2)
                : at;
    tp.paint(canvas, o);
  }

  /// 读数框：标题 + 数值
  static void readout(
    Canvas canvas,
    String title,
    String value, {
    required Offset at,
    Color accent = AppColors.primary,
    double width = 118,
    double titleSize = 11,
    double valueSize = 17,
  }) {
    const h = 44.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx, at.dy, width, h),
        const Radius.circular(8),
      ),
      Paint()..color = AppColors.bgElevated,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(at.dx, at.dy, width, h),
        const Radius.circular(8),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = accent.withValues(alpha: 0.55),
    );
    canvas.drawRect(
      Rect.fromLTWH(at.dx + 8, at.dy + 8, 3, h - 16),
      Paint()..color = accent,
    );
    label(canvas, title, Offset(at.dx + 17, at.dy + 11),
        color: AppColors.textDim, size: titleSize, left: true);
    label(canvas, value, Offset(at.dx + 17, at.dy + 24),
        color: accent, size: valueSize, weight: FontWeight.w600, left: true);
  }

  /// 坐标轴
  static void axes(
    Canvas canvas,
    Rect area, {
    String? xLabel,
    String? yLabel,
    double tick = 30,
  }) {
    final p = Paint()
      ..color = AppColors.chartAxis
      ..strokeWidth = 1.2;
    canvas.drawLine(area.bottomLeft, area.bottomRight, p);
    canvas.drawLine(area.bottomLeft, area.topLeft, p);
    final tp = Paint()
      ..color = AppColors.chartAxis
      ..strokeWidth = 1;
    for (double x = area.left + tick; x < area.right; x += tick) {
      canvas.drawLine(Offset(x, area.bottom), Offset(x, area.bottom - 4), tp);
    }
    for (double y = area.bottom - tick; y > area.top; y -= tick) {
      canvas.drawLine(Offset(area.left, y), Offset(area.left, y - 4), tp);
    }
    if (xLabel != null) {
      label(canvas, xLabel, Offset(area.right, area.bottom + 14),
          color: AppColors.textFaint, size: 11, center: true);
    }
    if (yLabel != null) {
      label(canvas, yLabel, Offset(area.left - 6, area.top),
          color: AppColors.textFaint, size: 11, left: true);
    }
  }

  /// 折线曲线
  static void polyline(
    Canvas canvas,
    List<Offset> pts, {
    Color color = AppColors.primary,
    double width = 2,
  }) {
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// 数据点
  static void dots(
    Canvas canvas,
    List<Offset> pts, {
    Color color = AppColors.primary,
    double r = 3,
  }) {
    final p = Paint()..color = color;
    for (final o in pts) {
      canvas.drawCircle(o, r, p);
    }
  }

  /// 矩形
  static void rect(
    Canvas canvas,
    Rect area,
    Paint paint, {
    double radius = 0,
  }) {
    if (radius > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(area, Radius.circular(radius)),
        paint,
      );
    } else {
      canvas.drawRect(area, paint);
    }
  }

  /// 实心/空心圆
  static void circle(
    Canvas canvas,
    Offset c,
    double r, {
    Color color = AppColors.text,
    bool fill = false,
    double width = 1.6,
  }) {
    final p = Paint()
      ..color = color
      ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawCircle(c, r, p);
  }

  /// 椭圆（画线圈绕组等）
  static void ellipse(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Color color, {
    bool fill = false,
    double width = 1.6,
  }) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
      Paint()
        ..color = color
        ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  /// 直线
  static void line(
    Canvas canvas,
    Offset a,
    Offset b, {
    Color color = AppColors.chartAxis,
    double width = 1.4,
  }) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 箭头
  static void arrow(
    Canvas canvas,
    Offset from,
    Offset to, {
    Color color = AppColors.textDim,
    double width = 1.6,
    double head = 8,
  }) {
    line(canvas, from, to, color: color, width: width);
    final d = to - from;
    final len = d.distance;
    if (len < 1e-6) return;
    final u = d / len;
    final n = Offset(-u.dy, u.dx);
    final base = to - u * head;
    canvas.drawLine(
      to,
      base + n * (head * 0.45),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      to,
      base - n * (head * 0.45),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  /// 虚线
  static void dashed(
    Canvas canvas,
    Offset a,
    Offset b, {
    Color color = AppColors.chartAxis,
    double width = 1.2,
    double dash = 5,
  }) {
    final total = (b - a).distance;
    if (total < 1e-6) return;
    final u = (b - a) / total;
    var t = 0.0;
    final p = Paint()
      ..color = color
      ..strokeWidth = width;
    while (t < total) {
      final t2 = math.min(t + dash, total);
      canvas.drawLine(a + u * t, a + u * t2, p);
      t = t2 + dash;
    }
  }

  /// 刻度尺（带刻度线）
  static void ruler(
    Canvas canvas,
    Rect area, {
    int divisions = 10,
    Color color = AppColors.textDim,
    bool horizontal = true,
  }) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.1;
    canvas.drawRect(area, p);
    for (var i = 1; i < divisions; i++) {
      final t = i / divisions;
      if (horizontal) {
        final x = area.left + area.width * t;
        canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), p);
      } else {
        final y = area.top + area.height * t;
        canvas.drawLine(Offset(area.left, y), Offset(area.right, y), p);
      }
    }
  }

  /// 器材：试管/烧杯轮廓
  static void beaker(
    Canvas canvas,
    Rect area, {
    double fillRatio = 0,
    Color liquid = AppColors.info,
  }) {
    final p = Paint()
      ..color = AppColors.chartAxis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(4)),
      p,
    );
    if (fillRatio > 0) {
      final h = area.height * fillRatio.clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(area.left + 2, area.bottom - h, area.width - 4, h),
        Paint()..color = liquid.withValues(alpha: 0.55),
      );
    }
  }
}
