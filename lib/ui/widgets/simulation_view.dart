import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';

/// 仿真画布：驱动模型步进并绘制装置
class SimulationView extends StatefulWidget {
  const SimulationView({
    super.key,
    required this.model,
    this.height = 320,
    this.onSnapshot,
    this.onTap,
  });

  final SimModel model;
  final double height;
  final void Function(SimSnapshot snapshot)? onSnapshot;

  /// 画布点击（用于交互式装置）
  final void Function(Offset point, Size size)? onTap;

  @override
  State<SimulationView> createState() => _SimulationViewState();
}

class _SimulationViewState extends State<SimulationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(days: 1),
    )..addListener(_onTick);
    _controller.forward();
  }

  void _onTick() {
    final now = _controller.lastElapsedDuration ?? Duration.zero;
    final dt = (now - _lastTick).inMicroseconds / 1e6;
    _lastTick = now;
    if (dt <= 0 || dt > 0.2) return;
    widget.model.step(dt);
    widget.model.stepTime(dt);
    widget.onSnapshot?.call(widget.model.snapshot);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        return GestureDetector(
          onTapUp: widget.onTap == null
              ? null
              : (details) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null) return;
                  final local = box.globalToLocal(details.globalPosition);
                  widget.onTap!(local, size);
                },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: CustomPaint(
              size: size,
              painter: _SimPainter(widget.model),
            ),
          ),
        );
      },
    );
  }
}

class _SimPainter extends CustomPainter {
  _SimPainter(this.model);

  final SimModel model;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.bgPanel);
    try {
      model.paint(canvas, size);
    } catch (e) {
      // 绘制异常时保留背景，不影响其他交互
      debugPrint('sim paint error: $e');
    }
  }

  @override
  bool shouldRepaint(covariant _SimPainter oldDelegate) => true;
}

/// 参数控制面板
class ControlPanel extends StatelessWidget {
  const ControlPanel({
    super.key,
    required this.model,
    required this.onChanged,
  });

  final SimModel model;
  final void Function(String key, double value) onChanged;

  @override
  Widget build(BuildContext context) {
    final controls = model.controls;
    if (controls.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in controls) ...[
          _ControlRow(control: c, onChanged: onChanged),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({required this.control, required this.onChanged});

  final SimControl control;
  final void Function(String key, double value) onChanged;

  @override
  Widget build(BuildContext context) {
    final divisions = control.divisions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                control.label,
                style: const TextStyle(color: AppColors.text, fontSize: 13),
              ),
            ),
            if (control.hint != null)
              Tooltip(
                message: control.hint!,
                child: const Icon(Icons.help_outline_rounded,
                    size: 14, color: AppColors.textFaint),
              ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.bgPanel,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                control.displayValue,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        if (divisions != null)
          Slider(
            value: control.value.clamp(control.min, control.max),
            min: control.min,
            max: control.max,
            divisions: divisions,
            onChanged: (v) => onChanged(control.key, v),
          )
        else
          Slider(
            value: control.value.clamp(control.min, control.max),
            min: control.min,
            max: control.max,
            onChanged: (v) => onChanged(control.key, v),
          ),
      ],
    );
  }
}

/// 操作按钮组
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.actions});

  final List<SimAction> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final a in actions)
          a.primary
              ? FilledButton.icon(
                  onPressed: a.run,
                  icon: a.icon == null ? const SizedBox.shrink() : Icon(a.icon, size: 18),
                  label: Text(a.label),
                )
              : OutlinedButton.icon(
                  onPressed: a.run,
                  icon: a.icon == null ? const SizedBox.shrink() : Icon(a.icon, size: 16),
                  label: Text(a.label),
                ),
      ],
    );
  }
}

/// 读数面板
class ReadoutPanel extends StatelessWidget {
  const ReadoutPanel({
    super.key,
    required this.snapshot,
    this.numbers = const [],
    this.texts = const [],
  });

  final SimSnapshot snapshot;
  final List<String> numbers;
  final List<String> texts;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (final k in numbers) {
      if (!snapshot.numbers.containsKey(k)) continue;
      items.add(_ReadoutItem(
        label: k,
        value: _fmt(snapshot.numbers[k]!),
      ));
    }
    for (final k in texts) {
      if (!snapshot.texts.containsKey(k)) continue;
      items.add(_ReadoutItem(
        label: k,
        value: snapshot.texts[k]!,
        isText: true,
      ));
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          items[i],
        ],
      ],
    );
  }

  static String _fmt(double v) {
    if (v == 0) return '0';
    final abs = v.abs();
    if (abs >= 10000 || abs < 0.001) {
      final exp = (math.log(abs) / math.ln10).floor();
      final mant = v / math.pow(10, exp);
      return '${mant.toStringAsFixed(2)}×10^$exp';
    }
    final s = v.toStringAsFixed(2);
    if (!s.contains('.')) return s;
    var out = s.replaceFirst(RegExp(r'0+$'), '');
    out = out.replaceFirst(RegExp(r'\.$'), '');
    return out;
  }
}

class _ReadoutItem extends StatelessWidget {
  const _ReadoutItem({
    required this.label,
    required this.value,
    this.isText = false,
  });

  final String label;
  final String value;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textDim, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isText ? AppColors.text : AppColors.primary,
                fontSize: isText ? 12.5 : 15,
                height: 1.5,
                fontWeight: isText ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
