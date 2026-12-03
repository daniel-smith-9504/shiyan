import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 质量守恒定律
class MassConservationModel extends SimModel {
  double _m1 = 30;
  double _m2 = 30;
  bool _sealed = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm1',
          label: '药品 A 质量',
          min: 5,
          max: 100,
          value: _m1,
          unit: 'g',
          step: 5,
        ),
        SimControl(
          key: 'm2',
          label: '药品 B 质量',
          min: 5,
          max: 100,
          value: _m2,
          unit: 'g',
          step: 5,
        ),
        SimControl(
          key: 'sealed',
          label: '反应容器',
          min: 0,
          max: 1,
          value: 0,
          divisions: 2,
          optionLabels: const ['敞口烧杯', '密闭锥形瓶'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm1':
        _m1 = value;
      case 'm2':
        _m2 = value;
      case 'sealed':
        _sealed = value.round() == 1;
    }
  }

  @override
  SimSnapshot get snapshot {
    final before = _m1 + _m2;
    final gas = _sealed ? 0.0 : before * 0.2;
    final after = before - gas;
    return SimSnapshot(
      numbers: {
        'm1': _m1,
        'm2': _m2,
        'before': before,
        'after': after,
        'gas': gas,
        'sealed': _sealed ? 1 : 0,
      },
      texts: {
        'formula': '参加反应的各物质质量总和 = 生成物质量总和',
        'conclusion': _sealed
            ? '密闭容器中反应前后质量都是 ${Num.f(before, digits: 1)} g，总质量守恒'
            : '敞口容器中有 ${Num.f(gas, digits: 1)} g 气体逸出，剩余 ${Num.f(after, digits: 1)} g',
        'law': '化学反应前后物质的总质量不变，因为原子的种类、数目和质量都没有改变',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.74;
    if (_sealed) {
      // 锥形瓶
      final path = Path()
        ..moveTo(cx - 44, size.height * 0.34)
        ..lineTo(cx + 44, size.height * 0.34)
        ..lineTo(cx + 34, baseY)
        ..lineTo(cx - 34, baseY)
        ..close();
      canvas.drawPath(path, Paint()..color = AppColors.info.withValues(alpha: 0.18));
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.chartAxis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      LabPaint.rect(canvas, Rect.fromLTWH(cx - 16, size.height * 0.3, 32, 10),
          Paint()..color = AppColors.chartAxis);
    } else {
      LabPaint.beaker(canvas, Rect.fromLTWH(cx - 40, size.height * 0.36, 80, baseY - size.height * 0.36),
          fillRatio: 0.5, liquid: AppColors.info);
    }
    // 气泡
    for (var i = 0; i < 6; i++) {
      final x = cx - 24 + (i * 37 % 48);
      final y = baseY - 12 - (i * 23 % 60);
      LabPaint.circle(canvas, Offset(x, y), 3.4, color: AppColors.chemistry, fill: true);
    }
    LabPaint.readout(canvas, '反应前总质量', '${Num.f(_m1 + _m2, digits: 1)} g',
        at: Offset(size.width * 0.08, size.height * 0.12), accent: AppColors.warning);
    LabPaint.readout(canvas, '反应后质量', '${Num.f(_m1 + _m2 - (_sealed ? 0 : (_m1 + _m2) * 0.2), digits: 1)} g',
        at: Offset(size.width * 0.08, size.height * 0.26), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '质量守恒';
}

/// 酸碱指示剂
class IndicatorModel extends SimModel {
  double _ph = 7;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'ph',
          label: '溶液 pH',
          min: 0,
          max: 14,
          value: _ph,
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'ph') _ph = value;
  }

  String get _litmus => _ph < 7 ? '红色' : (_ph > 7 ? '蓝色' : '紫色');
  String get _phenolphthalein => _ph > 8.3 ? '红色' : '无色';

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'ph': _ph},
      texts: {
        'litmus': _litmus,
        'phenolphthalein': _phenolphthalein,
        'conclusion': _ph < 7
            ? '溶液显酸性，紫色石蕊变红'
            : (_ph > 7 ? '溶液显碱性，紫色石蕊变蓝' : '溶液显中性，石蕊仍呈紫色'),
        'law': '酸碱指示剂能帮助我们检验溶液的酸碱性，但不能测定具体 pH 数值',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final color = _ph < 7
        ? AppColors.danger
        : (_ph > 7 ? AppColors.info : AppColors.chemistry);
    // 试管
    final tube = Rect.fromLTWH(cx - 22, cy - 90, 44, 160);
    LabPaint.beaker(canvas, tube, fillRatio: 0.6, liquid: color);
    LabPaint.label(canvas, '石蕊：$_litmus', Offset(cx, cy - 110),
        color: AppColors.text, size: 13, center: true);
    LabPaint.label(canvas, '酚酞：$_phenolphthalein', Offset(cx, cy + 96),
        color: AppColors.textDim, size: 12, center: true);
    // pH 刻度条
    final bar = Rect.fromLTWH(size.width * 0.14, size.height * 0.82, size.width * 0.72, 12);
    final p = LinearGradient(
      colors: [AppColors.danger, AppColors.chemistry, AppColors.info],
    ).createShader(bar);
    canvas.drawRect(bar, Paint()..shader = p);
    final x = bar.left + bar.width * (_ph / 14);
    canvas.drawRect(Rect.fromLTWH(x - 2, bar.top - 6, 4, bar.height + 12),
        Paint()..color = AppColors.text);
    LabPaint.label(canvas, 'pH=${Num.f(_ph, digits: 1)}', Offset(x, bar.bottom + 22),
        color: AppColors.text, size: 12, center: true);
  }

  @override
  String get deviceLabel => '酸碱指示剂';
}

/// 空气的成分
class AirCompositionModel extends SimModel {
  int _component = 0;

  static const _names = ['氮气', '氧气', '稀有气体', '二氧化碳', '其他气体和杂质'];
  static const _percents = [78.0, 21.0, 0.94, 0.03, 0.03];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'component',
          label: '气体种类',
          min: 0,
          max: 4,
          value: 0,
          divisions: 5,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'component') _component = value.round().clamp(0, 4);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'component': _component.toDouble(), 'percent': _percents[_component]},
      texts: {
        'name': _names[_component],
        'conclusion': '空气中${_names[_component]}的体积分数约为 '
            '${Num.f(_percents[_component], digits: 2)}%',
        'law': '空气是混合物，按体积计算氮气约 78%、氧气约 21%',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final r = size.height * 0.28;
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = AppColors.info.withValues(alpha: 0.12));
    LabPaint.circle(canvas, Offset(cx, cy), r, color: AppColors.chartAxis, width: 2);
    // 分子
    for (var i = 0; i < 30; i++) {
      final ang = i * 2.399;
      final rr = r * 0.85 * math.sqrt((i + 1) / 30);
      final p = Offset(cx + math.cos(ang) * rr, cy + math.sin(ang) * rr);
      LabPaint.circle(canvas, p, 4, color: AppColors.chemistry, fill: true);
    }
    // 氧气比例高亮
    final o2 = (_percents[1] / 100 * 30).round();
    for (var i = 0; i < o2; i++) {
      final ang = i * 2.399 + 1.2;
      final rr = r * 0.85 * math.sqrt((i + 1) / 30);
      final p = Offset(cx + math.cos(ang) * rr, cy + math.sin(ang) * rr);
      LabPaint.circle(canvas, p, 4, color: AppColors.danger, fill: true);
    }
    LabPaint.label(canvas, '${_names[_component]} ${Num.f(_percents[_component], digits: 2)}%',
        Offset(cx, cy + r + 26), color: AppColors.primary, size: 13, center: true);
  }

  @override
  String get deviceLabel => '空气成分';
}

/// 原电池
class GalvanicModel extends SimModel {
  int _m1 = 0;
  int _m2 = 1;

  static const _names = ['铜', '锌'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm1',
          label: '电极 1',
          min: 0,
          max: 1,
          value: _m1.toDouble(),
          divisions: 2,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'm2',
          label: '电极 2',
          min: 0,
          max: 1,
          value: _m2.toDouble(),
          divisions: 2,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm1':
        _m1 = value.round().clamp(0, 1);
      case 'm2':
        _m2 = value.round().clamp(0, 1);
    }
  }

  @override
  SimSnapshot get snapshot {
    final valid = _m1 != _m2;
    final neg = valid ? '锌' : '';
    final pos = valid ? '铜' : '';
    return SimSnapshot(
      numbers: {
        'm1': _m1.toDouble(),
        'm2': _m2.toDouble(),
        'voltage': valid ? 1.1 : 0,
      },
      texts: {
        'negative': valid ? '$neg 是负极' : '',
        'positive': valid ? '$pos 是正极' : '',
        'electron': valid ? '电子由$neg经外电路流向$pos' : '',
        'conclusion': valid
            ? '构成原电池，电压约 1.1 V，$neg 作负极，$pos 作正极'
            : '两个电极材料相同，不能构成原电池',
        'law': '较活泼的金属作负极发生氧化反应，电子由负极经外电路流向正极',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    final lx = size.width * 0.32;
    final rx = size.width * 0.68;
    // 烧杯
    LabPaint.beaker(canvas, Rect.fromLTWH(lx - 26, cy - 30, rx - lx + 52, size.height * 0.3),
        fillRatio: 0.6, liquid: AppColors.info);
    // 电极
    LabPaint.rect(canvas, Rect.fromLTWH(lx - 8, cy - 60, 16, 70),
        Paint()..color = _names[_m1] == '铜' ? AppColors.warning : AppColors.chartAxis);
    LabPaint.rect(canvas, Rect.fromLTWH(rx - 8, cy - 60, 16, 70),
        Paint()..color = _names[_m2] == '铜' ? AppColors.warning : AppColors.chartAxis);
    LabPaint.label(canvas, _names[_m1], Offset(lx, cy - 74),
        color: AppColors.text, size: 12, center: true);
    LabPaint.label(canvas, _names[_m2], Offset(rx, cy - 74),
        color: AppColors.text, size: 12, center: true);
    // 外电路
    LabPaint.line(canvas, Offset(lx, cy - 60), Offset(lx, cy - 96),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(rx, cy - 60), Offset(rx, cy - 96),
        color: AppColors.chartAxis, width: 2);
    LabPaint.line(canvas, Offset(lx, cy - 96), Offset(rx, cy - 96),
        color: AppColors.chartAxis, width: 2);
    if (_m1 != _m2) {
      final fromLeft = _m1 == 1;
      LabPaint.arrow(canvas,
          Offset(fromLeft ? lx : rx, cy - 96), Offset(fromLeft ? rx - 12 : lx + 12, cy - 96),
          color: AppColors.danger, width: 2.4);
      LabPaint.label(canvas, 'e', Offset((lx + rx) / 2, cy - 112),
          color: AppColors.danger, size: 12, center: true);
    }
  }

  @override
  String get deviceLabel => '原电池';
}

/// 燃烧与灭火
class CombustionModel extends SimModel {
  double _temp = 20;
  double _oxygen = 21;
  bool _ignited = false;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'temp',
          label: '温度',
          min: 0,
          max: 800,
          value: _temp,
          unit: '°C',
          step: 10,
        ),
        SimControl(
          key: 'oxygen',
          label: '氧气浓度',
          min: 0,
          max: 100,
          value: _oxygen,
          unit: '%',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'temp':
        _temp = value;
      case 'oxygen':
        _oxygen = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '点火',
          icon: Icons.local_fire_department_rounded,
          primary: true,
          run: () => _ignited = true,
        ),
      ];

  bool get _burning => _ignited && _temp >= 300 && _oxygen >= 16;

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'temp': _temp,
        'oxygen': _oxygen,
        'ignited': _ignited ? 1 : 0,
      },
      texts: {
        'state': _burning
            ? '正在燃烧'
            : (_ignited
                ? '未燃烧：${_temp < 300 ? '温度未达到着火点' : '氧气浓度太低'}'
                : '未点火'),
        'conclusion': _burning
            ? '温度 ${Num.f(_temp, digits: 0)} °C、氧气 ${Num.f(_oxygen, digits: 0)}%，燃烧充分'
            : '燃烧需要同时满足可燃物、温度达到着火点和与氧气接触三个条件',
        'law': '灭火可以破坏燃烧条件：降温、隔绝氧气或移走可燃物',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.76;
    LabPaint.line(canvas, Offset(size.width * 0.1, baseY),
        Offset(size.width * 0.9, baseY), color: AppColors.chartAxis, width: 3);
    // 木块
    canvas.drawRect(Rect.fromLTWH(cx - 40, baseY - 34, 80, 34),
        Paint()..color = AppColors.warning.withValues(alpha: 0.5));
    if (_burning) {
      for (var i = 0; i < 5; i++) {
        final x = cx - 26 + i * 13;
        final h = 30 + (i % 3) * 12;
        LabPaint.arrow(canvas, Offset(x, baseY - 34), Offset(x + 6, baseY - 34 - h),
            color: AppColors.danger, width: 3);
      }
    }
    LabPaint.readout(canvas, '温度', '${Num.f(_temp, digits: 0)} °C',
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.warning);
    LabPaint.readout(canvas, '氧气浓度', '${Num.f(_oxygen, digits: 0)} %',
        at: Offset(size.width * 0.1, size.height * 0.28), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '燃烧与灭火';
}
