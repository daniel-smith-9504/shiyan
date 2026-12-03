import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 细胞结构与功能
class CellStructureModel extends SimModel {
  int _index = 3;

  static const _names = ['细胞壁', '细胞膜', '细胞质', '细胞核', '线粒体', '叶绿体'];
  static const _functions = [
    '保护细胞，维持细胞形状',
    '控制物质进出细胞',
    '细胞内进行生命活动的场所',
    '含有遗传物质，控制细胞活动',
    '进行呼吸作用，释放能量',
    '进行光合作用，制造有机物',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'index',
          label: '结构',
          min: 0,
          max: 5,
          value: _index.toDouble(),
          divisions: 6,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'index') _index = value.round().clamp(0, 5);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'index': _index.toDouble()},
      texts: {
        'name': _names[_index],
        'function': _functions[_index],
        'conclusion': '${_names[_index]}：${_functions[_index]}',
        'law': '细胞膜具有选择透过性，细胞核内的遗传物质控制着细胞的生命活动',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.height * 0.3;
    // 细胞壁与细胞膜
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = AppColors.biology.withValues(alpha: 0.12));
    LabPaint.circle(canvas, Offset(cx, cy), r, color: AppColors.chartAxis, width: 4);
    LabPaint.circle(canvas, Offset(cx, cy), r - 8, color: AppColors.info, width: 2);
    // 细胞核
    canvas.drawCircle(Offset(cx - r * 0.2, cy), r * 0.28,
        Paint()..color = AppColors.primary.withValues(alpha: 0.55));
    LabPaint.circle(canvas, Offset(cx - r * 0.2, cy), r * 0.28, color: AppColors.primary);
    // 线粒体
    for (var i = 0; i < 3; i++) {
      final a = 0.6 + i * 0.9;
      final p = Offset(cx + math.cos(a) * r * 0.55, cy + math.sin(a) * r * 0.55);
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 26, height: 12),
        Paint()..color = AppColors.danger.withValues(alpha: 0.8),
      );
    }
    // 叶绿体
    for (var i = 0; i < 3; i++) {
      final a = 3.4 + i * 0.9;
      final p = Offset(cx + math.cos(a) * r * 0.55, cy + math.sin(a) * r * 0.55);
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 26, height: 12),
        Paint()..color = AppColors.success.withValues(alpha: 0.8),
      );
    }
    LabPaint.label(canvas, '${_names[_index]}：${_functions[_index]}',
        Offset(cx, cy + r + 30), color: AppColors.text, size: 12, center: true);
  }

  @override
  String get deviceLabel => '细胞结构';
}

/// 细胞呼吸
class RespirationModel extends SimModel {
  double _glucose = 2;
  double _oxygen = 6;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'glucose',
          label: '葡萄糖质量',
          min: 1,
          max: 10,
          value: _glucose,
          unit: 'g',
          step: 1,
        ),
        SimControl(
          key: 'oxygen',
          label: '氧气质量',
          min: 0,
          max: 20,
          value: _oxygen,
          unit: 'g',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'glucose':
        _glucose = value;
      case 'oxygen':
        _oxygen = value;
    }
  }

  bool get _aerobic => _oxygen >= _glucose * 6;

  @override
  SimSnapshot get snapshot {
    final co2 = _aerobic ? _glucose * 6 : _glucose * 2;
    final water = _aerobic ? _glucose * 3 : 0.0;
    final energy = _glucose * (_aerobic ? 15.9 : 2.5);
    return SimSnapshot(
      numbers: {
        'glucose': _glucose,
        'oxygen': _oxygen,
        'co2': co2,
        'water': water,
        'energy': energy,
        'aerobic': _aerobic ? 1 : 0,
      },
      texts: {
        'type': _aerobic ? '有氧呼吸' : '无氧呼吸',
        'conclusion': _aerobic
            ? '有氧呼吸生成 ${Num.f(co2, digits: 1)} g 二氧化碳，释放能量 '
                '${Num.f(energy, digits: 1)} kJ'
            : '氧气不足，进行无氧呼吸，生成 ${Num.f(co2, digits: 1)} g 二氧化碳，'
                '只释放 ${Num.f(energy, digits: 1)} kJ 能量',
        'law': '有氧呼吸释放的能量多，是动植物获取能量的主要方式',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 44, cy - 60, 88, 130),
        fillRatio: 0.55, liquid: AppColors.biology.withValues(alpha: 0.5));
    // 葡萄糖
    for (var i = 0; i < 5; i++) {
      final x = cx - 26 + (i * 19 % 52);
      final y = cy + 24 - (i * 13 % 34);
      LabPaint.circle(canvas, Offset(x, y), 4.5, color: AppColors.warning, fill: true);
    }
    // 气体
    for (var i = 0; i < 7; i++) {
      final x = cx - 20 + (i * 31 % 42);
      final y = cy - 10 - (i * 17 % 44);
      LabPaint.circle(canvas, Offset(x, y), 3.6, color: AppColors.info, fill: true);
    }
    LabPaint.label(canvas, _aerobic ? '有氧呼吸' : '无氧呼吸', Offset(cx, cy + 88),
        color: AppColors.primary, size: 13, center: true);
    LabPaint.readout(canvas, '释放能量', '${Num.f(_glucose * (_aerobic ? 15.9 : 2.5), digits: 1)} kJ',
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '细胞呼吸';
}

/// 反射弧与神经调节
class ReflexModel extends SimModel {
  int _stimulus = 0;

  static const _names = ['针刺手指', '碰到烫物', '听到铃声', '看到食物'];
  static const _paths = [
    '感受器 → 传入神经 → 神经中枢 → 传出神经 → 效应器',
    '感受器 → 传入神经 → 神经中枢 → 传出神经 → 效应器',
    '感受器 → 传入神经 → 神经中枢 → 传出神经 → 效应器',
    '感受器 → 传入神经 → 大脑皮层 → 传出神经 → 效应器',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'stimulus',
          label: '刺激类型',
          min: 0,
          max: 3,
          value: _stimulus.toDouble(),
          divisions: 4,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'stimulus') _stimulus = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot {
    final reflex = _stimulus <= 1;
    return SimSnapshot(
      numbers: {'stimulus': _stimulus.toDouble(), 'time': reflex ? 0.05 : 0.5},
      texts: {
        'path': _paths[_stimulus],
        'conclusion': reflex
            ? '这是非条件反射，反应快（约 ${Num.f(0.05, digits: 2)} s），神经中枢在脊髓'
            : '这是条件反射，需要大脑皮层参与，反应较慢（约 ${Num.f(0.5, digits: 2)} s）',
        'law': '反射是神经调节的基本方式，反射弧是完成反射的结构基础',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final y = size.height * 0.5;
    final x0 = size.width * 0.1;
    final x1 = size.width * 0.9;
    LabPaint.circle(canvas, Offset(x0, y), 16, color: AppColors.warning, fill: true);
    LabPaint.label(canvas, '感受器', Offset(x0, y + 34),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.circle(canvas, Offset(size.width * 0.42, y), 20,
        color: AppColors.primary.withValues(alpha: 0.6));
    LabPaint.circle(canvas, Offset(size.width * 0.42, y), 20, color: AppColors.primary);
    LabPaint.label(canvas, '神经中枢', Offset(size.width * 0.42, y + 38),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.circle(canvas, Offset(x1, y), 16, color: AppColors.info, fill: true);
    LabPaint.label(canvas, '效应器', Offset(x1, y + 34),
        color: AppColors.textDim, size: 11, center: true);
    LabPaint.arrow(canvas, Offset(x0 + 18, y), Offset(size.width * 0.42 - 22, y),
        color: AppColors.warning, width: 2);
    LabPaint.arrow(canvas, Offset(size.width * 0.42 + 22, y), Offset(x1 - 18, y),
        color: AppColors.primary, width: 2);
  }

  @override
  String get deviceLabel => '反射弧';
}

/// 伴性遗传
class SexLinkedModel extends SimModel {
  int _cross = 0;

  static const _names = [
    '正常女性 × 正常男性',
    '携带者女性 × 正常男性',
    '携带者女性 × 携带者男性',
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'cross',
          label: '杂交组合',
          min: 0,
          max: 2,
          value: _cross.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'cross') _cross = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final son = _cross == 0 ? 0.0 : 50.0;
    final daughter = _cross == 2 ? 25.0 : 0.0;
    return SimSnapshot(
      numbers: {
        'cross': _cross.toDouble(),
        'son': son,
        'daughter': daughter,
      },
      texts: {
        'conclusion': _cross == 0
            ? '子代中都不会患病，但女儿都是携带者'
            : (_cross == 1
                ? '儿子有 50% 患病，女儿都不患病但一半是携带者'
                : '儿子有 50% 患病，女儿有 25% 患病'),
        'law': '伴 X 隐性遗传的特点是男性患者多于女性，具有交叉遗传现象',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    // 父母
    LabPaint.circle(canvas, Offset(cx - 70, cy - 40), 24,
        color: AppColors.danger.withValues(alpha: 0.5), fill: true);
    LabPaint.circle(canvas, Offset(cx + 70, cy - 40), 24,
        color: AppColors.info.withValues(alpha: 0.5), fill: true);
    LabPaint.label(canvas, '女', Offset(cx - 70, cy - 40), color: AppColors.bg, size: 13, center: true);
    LabPaint.label(canvas, '男', Offset(cx + 70, cy - 40), color: AppColors.bg, size: 13, center: true);
    // 子代
    for (var i = 0; i < 4; i++) {
      final x = cx - 90 + i * 60;
      final male = i.isOdd;
      LabPaint.circle(canvas, Offset(x, cy + 50), 18,
          color: (male ? AppColors.info : AppColors.danger).withValues(alpha: 0.45), fill: true);
      LabPaint.label(canvas, male ? '男' : '女', Offset(x, cy + 50),
          color: AppColors.bg, size: 11, center: true);
    }
    LabPaint.line(canvas, Offset(cx - 70, cy - 14), Offset(cx - 90, cy + 30),
        color: AppColors.chartAxis, width: 1.4);
    LabPaint.line(canvas, Offset(cx + 70, cy - 14), Offset(cx + 90, cy + 30),
        color: AppColors.chartAxis, width: 1.4);
    LabPaint.label(canvas, _names[_cross], Offset(cx, cy + 92),
        color: AppColors.textDim, size: 12, center: true);
  }

  @override
  String get deviceLabel => '伴性遗传';
}

/// 生物多样性
class BiodiversityModel extends SimModel {
  double _area = 1000;
  int _species = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'area',
          label: '调查面积',
          min: 100,
          max: 10000,
          value: _area,
          unit: 'm²',
          step: 100,
        ),
        SimControl(
          key: 'species',
          label: '记录到的物种数',
          min: 1,
          max: 100,
          value: _species.toDouble(),
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'area':
        _area = value;
      case 'species':
        _species = value.round().clamp(1, 100);
    }
  }

  @override
  SimSnapshot get snapshot {
    final density = _species / (_area / 1000);
    return SimSnapshot(
      numbers: {
        'area': _area,
        'species': _species.toDouble(),
        'density': density,
      },
      texts: {
        'conclusion': '在 ${Num.f(_area, digits: 0)} m² 内记录到 $_species 种生物，'
            '每 1000 m² 约 ${Num.f(density, digits: 1)} 种',
        'law': '生物多样性包括基因多样性、物种多样性和生态系统多样性',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final area = Rect.fromLTWH(size.width * 0.14, size.height * 0.24,
        size.width * 0.72, size.height * 0.42);
    canvas.drawRect(area, Paint()..color = AppColors.biology.withValues(alpha: 0.1));
    LabPaint.rect(canvas, area, Paint()
      ..color = AppColors.chartAxis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    final n = _species.clamp(1, 40);
    for (var i = 0; i < n; i++) {
      final x = area.left + 10 + (i * 37 % (area.width - 20).toInt());
      final y = area.top + 10 + (i * 53 % (area.height - 20).toInt());
      LabPaint.circle(canvas, Offset(x, y), 4.2,
          color: AppColors.biology.withValues(alpha: 0.9), fill: true);
    }
    LabPaint.readout(canvas, '物种丰富度', '$_species 种',
        at: Offset(size.width * 0.14, size.height * 0.12), accent: AppColors.biology);
    LabPaint.readout(canvas, '单位面积物种数', '${Num.f(_species / (_area / 1000), digits: 1)} 种/1000m²',
        at: Offset(size.width * 0.5, size.height * 0.12), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '生物多样性';
}
