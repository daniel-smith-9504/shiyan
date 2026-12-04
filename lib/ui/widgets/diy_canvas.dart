import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/diy.dart';
import '../../engine/lab_paint.dart';

/// 把拼装好的器材画成一张示意图。
///
/// 不是精确的电路图，而是让学生一眼看出「我装了什么、它们怎么连」：
/// 电路走一圈、液体容器画剖面、力学装置挂起来。
class DiyCanvas extends StatelessWidget {
  const DiyCanvas({super.key, required this.parts});

  final List<String> parts;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: CustomPaint(painter: _DiyPainter(parts)),
      ),
    );
  }
}

class _DiyPainter extends CustomPainter {
  _DiyPainter(this.parts);

  final List<String> parts;

  bool get _hasCircuit =>
      parts.any((p) => p == 'battery' || p == 'power-supply') &&
      parts.any((p) =>
          p == 'resistor' || p == 'lamp' || p == 'motor' || p == 'rheostat');

  bool get _hasLiquid => parts.contains('beaker-water');

  bool get _hasMechanics =>
      parts.contains('spring') || parts.contains('pulley');

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    if (parts.isEmpty) {
      LabPaint.label(canvas, '从器材库挑几件器材，装置会出现在这里',
          Offset(size.width / 2, size.height / 2),
          color: AppColors.textFaint, size: 12, center: true);
      return;
    }
    if (_hasCircuit) {
      _paintCircuit(canvas, size);
    } else if (_hasLiquid) {
      _paintLiquid(canvas, size);
    } else if (_hasMechanics) {
      _paintMechanics(canvas, size);
    } else {
      _paintSimple(canvas, size);
    }
  }

  // ── 电路：一个长方形回路 ──
  void _paintCircuit(Canvas canvas, Size size) {
    final left = size.width * 0.16;
    final right = size.width * 0.84;
    final top = size.height * 0.22;
    final bottom = size.height * 0.8;
    final wire = Paint()
      ..color = AppColors.chartAxis
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // 回路
    canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), wire);

    // 电源（左侧）
    final midY = (top + bottom) / 2;
    final isBattery = parts.contains('battery');
    canvas.drawLine(Offset(left - 9, midY - 16), Offset(left - 9, midY + 16),
        Paint()
          ..color = AppColors.warning
          ..strokeWidth = 3);
    canvas.drawLine(Offset(left + 9, midY - 9), Offset(left + 9, midY + 9),
        Paint()
          ..color = AppColors.warning
          ..strokeWidth = 3);
    LabPaint.label(canvas, isBattery ? 'E' : 'E, r',
        Offset(left - 24, midY), color: AppColors.warning, size: 12, right: false);

    // 负载（沿上边排布）
    final loads = parts
        .where((p) =>
            p == 'resistor' ||
            p == 'lamp' ||
            p == 'motor' ||
            p == 'rheostat')
        .toList();
    for (var i = 0; i < loads.length; i++) {
      final t = (i + 1) / (loads.length + 1);
      final x = left + (right - left) * t;
      final part = PartLibrary.byId(loads[i]);
      final isLamp = loads[i] == 'lamp';
      final w = part?.unit == 'Ω' && loads[i] != 'motor' ? 14.0 : 18.0;
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, top), width: w * 1.8, height: w),
        Paint()
          ..color = isLamp ? AppColors.warning : AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      LabPaint.label(canvas, part?.name ?? '', Offset(x, top - 18),
          color: AppColors.textDim, size: 10, center: true);
    }

    // 仪表（沿下边）
    final meters = parts
        .where((p) => p == 'ammeter' || p == 'voltmeter')
        .toList();
    for (var i = 0; i < meters.length; i++) {
      final t = (i + 1) / (meters.length + 1);
      final x = left + (right - left) * t;
      final isA = meters[i] == 'ammeter';
      canvas.drawCircle(Offset(x, bottom), 12,
          Paint()
            ..color = AppColors.info
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      LabPaint.label(canvas, isA ? 'A' : 'V', Offset(x, bottom),
          color: AppColors.info, size: 12, center: true);
    }

    // 开关
    if (parts.contains('switch')) {
      final x = (left + right) / 2;
      canvas.drawLine(Offset(x - 12, bottom), Offset(x + 6, bottom - 12),
          Paint()
            ..color = AppColors.success
            ..strokeWidth = 2.4);
      LabPaint.label(canvas, '开关', Offset(x, bottom + 18),
          color: AppColors.success, size: 10, center: true);
    }

    // 电流方向
    LabPaint.arrow(canvas, Offset(right - 30, top), Offset(right - 8, top),
        color: AppColors.primary, width: 2);
    LabPaint.label(canvas, 'I', Offset(right - 40, top - 12),
        color: AppColors.primary, size: 11, center: true);
  }

  // ── 液体：烧杯剖面 + 重物 ──
  void _paintLiquid(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(size.width * 0.3, size.height * 0.26,
        size.width * 0.4, size.height * 0.52);
    LabPaint.beaker(canvas, rect, fillRatio: 0.78, liquid: AppColors.info);
    LabPaint.label(canvas, '液体 ρ', Offset(rect.left + 30, rect.top + 16),
        color: AppColors.info, size: 11);

    if (parts.contains('block')) {
      final block = Rect.fromCenter(
        center: Offset(rect.center.dx, rect.top + rect.height * 0.62),
        width: 38,
        height: 30,
      );
      canvas.drawRect(
        block,
        Paint()
          ..color = AppColors.warning.withValues(alpha: 0.85)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        block,
        Paint()
          ..color = AppColors.warning
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      LabPaint.label(canvas, '重物 m', Offset(block.center.dx, block.center.dy),
          color: AppColors.onPrimary, size: 10, center: true);
      // 浮力箭头
      LabPaint.arrow(canvas, block.center, block.topCenter.translate(0, -22),
          color: AppColors.success, width: 2);
      LabPaint.label(canvas, 'F浮', block.topCenter.translate(14, -24),
          color: AppColors.success, size: 10);
    }
    LabPaint.label(canvas, '水深 h', Offset(rect.right + 8, rect.top + rect.height * 0.7),
        color: AppColors.textDim, size: 10);
  }

  // ── 力学：支架 + 弹簧 + 重物 ──
  void _paintMechanics(Canvas canvas, Size size) {
    final topY = size.height * 0.18;
    final cx = size.width * 0.42;
    canvas.drawLine(Offset(size.width * 0.14, topY), Offset(size.width * 0.86, topY),
        Paint()
          ..color = AppColors.chartAxis
          ..strokeWidth = 3);
    LabPaint.label(canvas, '支架', Offset(size.width * 0.88, topY),
        color: AppColors.textDim, size: 10, left: true);

    var y = topY;
    if (parts.contains('spring')) {
      final spring = Path()..moveTo(cx, y);
      const turns = 7;
      const h = 8.0;
      for (var i = 0; i < turns * 2; i++) {
        spring.lineTo(cx + (i.isEven ? 16 : -16), y + h * (i + 1));
      }
      canvas.drawPath(
        spring,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      y += turns * 2 * h;
      LabPaint.label(canvas, '弹簧 k', Offset(cx + 34, topY + 30),
          color: AppColors.primary, size: 10);
    }

    if (parts.contains('pulley')) {
      canvas.drawCircle(Offset(cx, y + 16), 16,
          Paint()
            ..color = AppColors.info
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      LabPaint.label(canvas, '定滑轮', Offset(cx, y + 16),
          color: AppColors.info, size: 10, center: true);
      y += 34;
      canvas.drawLine(Offset(cx, y - 2), Offset(cx, y + 8),
          Paint()
            ..color = AppColors.chartAxis
            ..strokeWidth = 2);
    }

    if (parts.contains('block')) {
      final block = Rect.fromCenter(
          center: Offset(cx, y + 34), width: 36, height: 28);
      canvas.drawRect(block, Paint()..color = AppColors.warning);
      LabPaint.label(canvas, 'G', block.center, color: AppColors.onPrimary, size: 11, center: true);
      LabPaint.arrow(canvas, block.bottomCenter, block.bottomCenter.translate(0, 26),
          color: AppColors.danger, width: 2);
    }
  }

  // ── 其他器材：简单罗列 ──
  void _paintSimple(Canvas canvas, Size size) {
    var x = size.width * 0.2;
    final y = size.height * 0.5;
    for (final id in parts.take(5)) {
      final part = PartLibrary.byId(id);
      if (part == null) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 54, height: 54),
            const Radius.circular(8)),
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 54, height: 54),
            const Radius.circular(8)),
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      LabPaint.label(canvas, part.name, Offset(x, y),
          color: AppColors.text, size: 10, center: true);
      x += 70;
    }
    LabPaint.label(canvas, '这些器材还没有组成完整装置', Offset(size.width / 2, size.height * 0.8),
        color: AppColors.textFaint, size: 11, center: true);
  }

  @override
  bool shouldRepaint(_DiyPainter old) => !_sameParts(old.parts, parts);

  bool _sameParts(List<String> a, List<String> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((e) => e);
}
