import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 阿伏加德罗常数与气体摩尔体积
class AvogadroModel extends SimModel {
  double _m = 16;
  double _v = 2.24;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'm',
          label: '气体质量',
          min: 2,
          max: 100,
          value: _m,
          unit: 'g',
          step: 2,
        ),
        SimControl(
          key: 'v',
          label: '标准状况下体积',
          min: 1,
          max: 60,
          value: _v,
          unit: 'L',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'm':
        _m = value;
      case 'v':
        _v = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    const na = 6.02e23;
    final n = _m / 16;
    final molecules = n * na;
    return SimSnapshot(
      numbers: {
        'm': _m,
        'v': _v,
        'n': n,
        'molecules': molecules,
        'density': _m / _v,
      },
      texts: {
        'formula': 'n = m/M，N = n × N_A',
        'conclusion': '物质的量 ${Num.f(n, digits: 2)} mol，含 '
            '${Num.f(molecules / 1e22, digits: 2)}×10²² 个分子',
        'law': '1 mol 任何物质都含有 6.02×10²³ 个微粒，标准状况下气体摩尔体积约为 22.4 L',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    // 分子
    for (var i = 0; i < 24; i++) {
      final a = i * 2.399;
      final r = size.height * 0.2 * math.sqrt((i + 1) / 24);
      final p = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r);
      LabPaint.circle(canvas, p, 4.5, color: AppColors.chemistry, fill: true);
    }
    LabPaint.readout(canvas, '物质的量', '${Num.f(_m / 16, digits: 2)} mol',
        at: Offset(size.width * 0.08, size.height * 0.14), accent: AppColors.primary);
    LabPaint.readout(canvas, '密度', '${Num.f(_m / _v, digits: 2)} g/L',
        at: Offset(size.width * 0.08, size.height * 0.28), accent: AppColors.info);
    LabPaint.readout(canvas, '体积', '${Num.f(_v, digits: 1)} L',
        at: Offset(size.width * 0.08, size.height * 0.42), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '摩尔与微粒';
}

/// 溶液的稀释
class DilutionModel extends SimModel {
  double _c1 = 1;
  double _v1 = 100;
  double _v2 = 500;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'c1',
          label: '原溶液浓度',
          min: 0.1,
          max: 5,
          value: _c1,
          unit: 'mol/L',
          step: 0.1,
        ),
        SimControl(
          key: 'v1',
          label: '原溶液体积',
          min: 10,
          max: 500,
          value: _v1,
          unit: 'mL',
          step: 10,
        ),
        SimControl(
          key: 'v2',
          label: '稀释后体积',
          min: 20,
          max: 1000,
          value: _v2,
          unit: 'mL',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'c1':
        _c1 = value;
      case 'v1':
        _v1 = value;
      case 'v2':
        _v2 = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final c2 = _c1 * _v1 / _v2;
    return SimSnapshot(
      numbers: {
        'c1': _c1,
        'v1': _v1,
        'v2': _v2,
        'c2': c2,
        'n': _c1 * _v1 / 1000,
      },
      texts: {
        'formula': 'c₁V₁ = c₂V₂',
        'conclusion': '稀释后浓度为 ${Num.f(c2, digits: 3)} mol/L，'
            '溶质的物质的量保持 ${Num.f(_c1 * _v1 / 1000, digits: 3)} mol 不变',
        'law': '加水稀释时溶质的物质的量不变，溶液体积增大，浓度相应减小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.76;
    final x0 = size.width * 0.12;
    final x1 = size.width * 0.88;
    // 烧杯 A
    LabPaint.beaker(canvas, Rect.fromLTWH(x0, size.height * 0.34, 90, baseY - size.height * 0.34),
        fillRatio: 0.8, liquid: AppColors.chemistry);
    // 水
    LabPaint.beaker(canvas, Rect.fromLTWH(x1 - 90, size.height * 0.34, 90, baseY - size.height * 0.34),
        fillRatio: 0.3, liquid: AppColors.info);
    LabPaint.arrow(canvas, Offset(x0 + 100, size.height * 0.55),
        Offset(x1 - 100, size.height * 0.55), color: AppColors.info, width: 3);
    LabPaint.label(canvas, '加水', Offset((x0 + x1) / 2, size.height * 0.5),
        color: AppColors.info, size: 12, center: true);
    LabPaint.readout(canvas, '原浓度', '${Num.f(_c1, digits: 1)} mol/L',
        at: Offset(x0, size.height * 0.14), accent: AppColors.chemistry);
    LabPaint.readout(canvas, '稀释后', '${Num.f(_c1 * _v1 / _v2, digits: 3)} mol/L',
        at: Offset(x1 - 110, size.height * 0.14), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '溶液稀释';
}

/// 元素周期律
class PeriodicModel extends SimModel {
  int _group = 1;

  static const _names = ['第 IA 族', '第 IIA 族', '第 VIIA 族', '第 0 族'];
  static const _symbols = ['Na', 'Mg', 'Cl', 'Ar'];
  static const _radius = [0.186, 0.160, 0.099, 0.098];
  static const _metal = ['活泼金属', '活泼金属', '非金属', '稀有气体'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'group',
          label: '元素',
          min: 0,
          max: 3,
          value: _group.toDouble(),
          divisions: 4,
          optionLabels: _symbols,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'group') _group = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'group': _group.toDouble(), 'radius': _radius[_group]},
      texts: {
        'symbol': _symbols[_group],
        'nature': _metal[_group],
        'conclusion': '${_symbols[_group]} 属于${_names[_group]}，'
            '原子半径约 ${Num.f(_radius[_group] * 100, digits: 0)} pm，属于${_metal[_group]}',
        'law': '同一周期从左到右金属性减弱、非金属性增强，原子半径逐渐减小',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final r = 20 + _radius[_group] * 120;
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = AppColors.chemistry.withValues(alpha: 0.3));
    LabPaint.circle(canvas, Offset(cx, cy), r, color: AppColors.chemistry, width: 2.4);
    LabPaint.circle(canvas, Offset(cx, cy), 3, color: AppColors.textDim, fill: true);
    LabPaint.label(canvas, _symbols[_group], Offset(cx, cy), color: AppColors.text, size: 16, center: true);
    LabPaint.label(canvas, _names[_group], Offset(cx, cy + r + 22),
        color: AppColors.textDim, size: 12, center: true);
  }

  @override
  String get deviceLabel => '元素周期律';
}

/// 反应热与放热吸热
class EnthalpyModel extends SimModel {
  int _reaction = 0;

  static const _names = ['镁条燃烧', 'Ba(OH)₂ 与 NH₄Cl', '稀盐酸与氢氧化钠'];
  static const _delta = [-610.0, 36.0, -57.3];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'reaction',
          label: '反应',
          min: 0,
          max: 2,
          value: _reaction.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'reaction') _reaction = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final d = _delta[_reaction];
    return SimSnapshot(
      numbers: {'reaction': _reaction.toDouble(), 'delta': d},
      texts: {
        'type': d < 0 ? '放热反应' : '吸热反应',
        'conclusion': '${_names[_reaction]}是${d < 0 ? '放热' : '吸热'}反应，'
            '反应热 ${Num.f(d.abs(), digits: 1)} kJ/mol',
        'law': '放热反应把能量释放给环境，吸热反应从环境吸收能量',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final d = _delta[_reaction];
    // 烧杯
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 44, cy - 46, 88, 108),
        fillRatio: 0.6, liquid: d < 0 ? AppColors.danger : AppColors.info);
    if (d < 0) {
      for (var i = 0; i < 5; i++) {
        final x = cx - 20 + (i * 31 % 42);
        final y = cy + 40 - (i * 17 % 40);
        LabPaint.circle(canvas, Offset(x, y), 3.4, color: AppColors.danger, fill: true);
      }
    } else {
      for (var i = 0; i < 6; i++) {
        final x = cx - 22 + (i * 17 % 44);
        final y = cy + 46 - (i * 21 % 60);
        LabPaint.circle(canvas, Offset(x, y), 3.4, color: AppColors.info, fill: true);
      }
    }
    LabPaint.readout(canvas, '反应类型', d < 0 ? '放热反应' : '吸热反应',
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.danger);
    LabPaint.readout(canvas, '反应热', '${Num.f(d.abs(), digits: 1)} kJ/mol',
        at: Offset(size.width * 0.1, size.height * 0.3), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '化学反应热';
}

/// 电解池
class ElectrolyticCellModel extends SimModel {
  int _electrode = 0;
  double _u = 6;

  static const _names = ['石墨', '铁'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'electrode',
          label: '电极材料',
          min: 0,
          max: 1,
          value: _electrode.toDouble(),
          divisions: 2,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'u',
          label: '电压',
          min: 2,
          max: 24,
          value: _u,
          unit: 'V',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'electrode':
        _electrode = value.round().clamp(0, 1);
      case 'u':
        _u = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final copper = _electrode == 0;
    return SimSnapshot(
      numbers: {'electrode': _electrode.toDouble(), 'u': _u},
      texts: {
        'cathode': '阴极：${copper ? '析出铜' : '析出铁'}',
        'anode': '阳极：析出氧气',
        'conclusion': copper
            ? '石墨作阳极被腐蚀，阴极析出红色的铜'
            : '铁作阴极析出银白色的铁，阳极仍是石墨',
        'law': '电解池中阴极发生还原反应，阳极发生氧化反应',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 60, cy - 40, 120, 110),
        fillRatio: 0.6, liquid: AppColors.chemistry);
    // 电极
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 46, cy - 46, 12, 70),
        Paint()..color = _electrode == 0 ? AppColors.chartAxis : AppColors.textDim);
    LabPaint.rect(canvas, Rect.fromLTWH(cx + 34, cy - 46, 12, 70),
        Paint()..color = _electrode == 0 ? AppColors.textDim : AppColors.chartAxis);
    LabPaint.label(canvas, '阴极', Offset(cx - 40, cy - 58),
        color: AppColors.success, size: 11, center: true);
    LabPaint.label(canvas, '阳极', Offset(cx + 40, cy - 58),
        color: AppColors.danger, size: 11, center: true);
    LabPaint.readout(canvas, '电源电压', '${Num.f(_u, digits: 1)} V',
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '电解池';
}

/// 电解质与离子反应
class IonModel extends SimModel {
  int _solute = 0;

  static const _names = ['NaCl', '蔗糖', '醋酸'];
  static const _conduct = [1.0, 0.0, 0.2];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'solute',
          label: '溶质',
          min: 0,
          max: 2,
          value: _solute.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'solute') _solute = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final strong = _solute == 0;
    final weak = _solute == 2;
    return SimSnapshot(
      numbers: {'solute': _solute.toDouble(), 'conduct': _conduct[_solute]},
      texts: {
        'ion': strong
            ? '电离为 Na+ 和 Cl-'
            : (weak ? '部分电离出 H+ 和 CH3COO-' : '在水中不电离，不导电'),
        'conclusion': strong
            ? 'NaCl 是强电解质，溶液能导电'
            : (weak ? '醋酸是弱电解质，导电能力较弱' : '蔗糖是非电解质，溶液不导电'),
        'law': '在水溶液里或熔融状态下能导电的化合物叫电解质，电解质在水溶液中电离出自由离子',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 50, cy - 44, 100, 104),
        fillRatio: 0.65, liquid: AppColors.chemistry);
    final n = (_conduct[_solute] * 12).round();
    for (var i = 0; i < n; i++) {
      final x = cx - 26 + (i * 23 % 52);
      final y = cy + 34 - (i * 17 % 60);
      LabPaint.circle(canvas, Offset(x, y), 4,
          color: i.isEven ? AppColors.danger : AppColors.info, fill: true);
    }
    // 电极
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 44, cy - 50, 8, 56), Paint()..color = AppColors.chartAxis);
    LabPaint.rect(canvas, Rect.fromLTWH(cx + 36, cy - 50, 8, 56), Paint()..color = AppColors.chartAxis);
    LabPaint.readout(canvas, '溶质', _names[_solute],
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.primary);
    LabPaint.readout(canvas, '导电能力', _conduct[_solute] > 0.9 ? '强' : (_conduct[_solute] > 0 ? '弱' : '不导电'),
        at: Offset(size.width * 0.1, size.height * 0.28), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '电解质';
}

/// 金属活动性顺序
class MetalActivityModel extends SimModel {
  int _metal = 0;

  static const _names = ['Cu', 'Fe', 'Mg'];
  static const _react = [false, true, true];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'metal',
          label: '放入的金属',
          min: 0,
          max: 2,
          value: _metal.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'metal') _metal = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final reacts = _react[_metal];
    return SimSnapshot(
      numbers: {'metal': _metal.toDouble()},
      texts: {
        'conclusion': reacts
            ? '${_names[_metal]}能与稀盐酸反应生成氢气，${_names[_metal]}的活动性比氢强'
            : '铜排在氢的后面，不能与稀盐酸反应生成氢气',
        'law': '金属活动性顺序中排在氢前面的金属能置换出稀酸中的氢',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 50, cy - 40, 100, 100),
        fillRatio: 0.6, liquid: AppColors.info);
    // 金属片
    final mColor = _metal == 0
        ? AppColors.warning
        : (_metal == 1 ? AppColors.textDim : AppColors.text);
    canvas.drawRect(Rect.fromLTWH(cx - 12, cy - 10, 24, 44), Paint()..color = mColor);
    if (_react[_metal]) {
      for (var i = 0; i < 8; i++) {
        final x = cx - 18 + (i * 19 % 36);
        final y = cy + 40 - (i * 13 % 50);
        LabPaint.circle(canvas, Offset(x, y), 3.4, color: AppColors.bg, fill: true);
      }
    }
    LabPaint.readout(canvas, '金属', _names[_metal],
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.primary);
    LabPaint.readout(canvas, '是否反应', _react[_metal] ? '生成氢气' : '不反应',
        at: Offset(size.width * 0.1, size.height * 0.28), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '金属活动性';
}

/// 常见的酸
class AcidModel extends SimModel {
  int _acid = 0;

  static const _names = ['稀盐酸', '稀硫酸', '浓硫酸'];
  static const _chars = ['有刺激性气味，能使石蕊变红', '有刺激性气味，能使石蕊变红', '有强腐蚀性，稀释时放出大量热'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'acid',
          label: '酸',
          min: 0,
          max: 2,
          value: _acid.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'acid') _acid = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'acid': _acid.toDouble()},
      texts: {
        'character': _chars[_acid],
        'conclusion': '${_names[_acid]}属于酸，能与活泼金属、指示剂和碱发生反应',
        'law': '酸能与活泼金属反应放出氢气，能使紫色石蕊变红，能与碱发生中和反应',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    // 试管
    final tube = Rect.fromLTWH(cx - 22, cy - 70, 44, 120);
    LabPaint.beaker(canvas, tube, fillRatio: 0.5, liquid: AppColors.chemistry);
    // 石蕊试纸
    canvas.drawRect(Rect.fromLTWH(cx + 40, cy - 40, 26, 60),
        Paint()..color = AppColors.danger.withValues(alpha: 0.6));
    LabPaint.label(canvas, '石蕊', Offset(cx + 53, cy + 36),
        color: AppColors.textDim, size: 10, center: true);
    LabPaint.readout(canvas, '酸', _names[_acid],
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.chemistry);
  }

  @override
  String get deviceLabel => '常见的酸';
}

/// 中和反应
class NeutralizationModel extends SimModel {
  double _acid = 50;
  double _base = 50;
  final double _cAcid = 100;
  final double _cBase = 100;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'acid',
          label: '盐酸体积',
          min: 10,
          max: 200,
          value: _acid,
          unit: 'mL',
          step: 10,
        ),
        SimControl(
          key: 'base',
          label: '氢氧化钠体积',
          min: 10,
          max: 200,
          value: _base,
          unit: 'mL',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'acid':
        _acid = value;
      case 'base':
        _base = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final nAcid = _acid * _cAcid / 1000;
    final nBase = _base * _cBase / 1000;
    final diff = nAcid - nBase;
    return SimSnapshot(
      numbers: {
        'acid': _acid,
        'base': _base,
        'nAcid': nAcid,
        'nBase': nBase,
        'ph': 7 + diff * 10,
      },
      texts: {
        'state': diff.abs() < 0.005 ? '恰好完全反应' : (diff > 0 ? '盐酸过量' : '氢氧化钠过量'),
        'conclusion': 'n(HCl) = ${Num.f(nAcid, digits: 3)} mol，'
            'n(NaOH) = ${Num.f(nBase, digits: 3)} mol，'
            '${diff.abs() < 0.005 ? '溶液呈中性' : (diff > 0 ? '溶液显酸性' : '溶液显碱性')}',
        'law': '酸和碱发生中和反应生成盐和水，反应实质是 H+ 与 OH- 结合成水分子',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    LabPaint.beaker(canvas, Rect.fromLTWH(cx - 60, cy - 46, 120, 108),
        fillRatio: 0.55, liquid: AppColors.chemistry);
    final nAcid = _acid * _cAcid / 1000;
    final nBase = _base * _cBase / 1000;
    final diff = nAcid - nBase;
    // H+ 与 OH- 粒子
    for (var i = 0; i < 5; i++) {
      final x = cx - 24 + (i * 21 % 48);
      final y = cy + 40 - (i * 15 % 50);
      LabPaint.circle(canvas, Offset(x, y), 4, color: AppColors.danger, fill: true);
    }
    for (var i = 0; i < 5; i++) {
      final x = cx - 18 + (i * 27 % 40);
      final y = cy + 36 - (i * 19 % 46);
      LabPaint.circle(canvas, Offset(x, y), 4, color: AppColors.info, fill: true);
    }
    LabPaint.readout(canvas, 'H+ 物质的量', '${Num.f(nAcid, digits: 3)} mol',
        at: Offset(size.width * 0.08, size.height * 0.14), accent: AppColors.danger);
    LabPaint.readout(canvas, 'OH- 物质的量', '${Num.f(nBase, digits: 3)} mol',
        at: Offset(size.width * 0.08, size.height * 0.28), accent: AppColors.info);
    LabPaint.readout(canvas, '结果',
        diff.abs() < 0.005 ? '恰好中和' : (diff > 0 ? '显酸性' : '显碱性'),
        at: Offset(size.width * 0.6, size.height * 0.14), accent: AppColors.success);
  }

  @override
  String get deviceLabel => '中和反应';
}

/// 碳单质
class CarbonModel extends SimModel {
  int _type = 0;

  static const _names = ['金刚石', '石墨', '活性炭'];
  static const _use = ['切割玻璃、钻头', '作电极、铅笔芯', '净水和防毒面具'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '碳单质',
          min: 0,
          max: 2,
          value: _type.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'type') _type = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final structure = _type == 0 ? '正四面体空间网状结构' : (_type == 1 ? '层状结构' : '疏松多孔结构');
    return SimSnapshot(
      numbers: {'type': _type.toDouble()},
      texts: {
        'structure': structure,
        'conclusion': '${_names[_type]}是碳元素形成的单质，结构是$structure，'
            '用途有${_use[_type]}',
        'law': '同种元素可以组成不同的单质，碳单质的物理性质差异源于碳原子排列方式不同',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    if (_type == 0) {
      for (var i = 0; i < 12; i++) {
        final a = i * 0.9;
        final r = 30 + (i % 3) * 22;
        final p = Offset(cx + math.cos(a) * r * 0.7, cy + math.sin(a) * r * 0.7);
        LabPaint.circle(canvas, p, 5, color: AppColors.chemistry, fill: true);
      }
    } else if (_type == 1) {
      for (var row = 0; row < 4; row++) {
        for (var col = 0; col < 5; col++) {
          LabPaint.circle(canvas, Offset(cx - 48 + col * 24, cy - 40 + row * 26), 5,
              color: AppColors.chemistry, fill: true);
        }
      }
    } else {
      for (var i = 0; i < 16; i++) {
        final a = i * 1.7;
        final r = 12 + (i % 5) * 14;
        LabPaint.circle(canvas, Offset(cx + math.cos(a) * r, cy + math.sin(a) * r * 0.8), 5,
            color: AppColors.chemistry, fill: true);
      }
    }
    LabPaint.label(canvas, _names[_type], Offset(cx, size.height * 0.84),
        color: AppColors.primary, size: 15, center: true);
  }

  @override
  String get deviceLabel => '碳单质';
}
