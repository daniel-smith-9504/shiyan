import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// DIY 实验室的器材类别
enum PartCategory {
  source('电源', Icons.bolt_rounded),
  meter('仪表', Icons.speed_rounded),
  load('负载', Icons.precision_manufacturing_rounded),
  wire('导线', Icons.cable_rounded),
  structure('结构件', Icons.hardware_rounded),
  medium('介质', Icons.science_rounded),
  tool('工具', Icons.handyman_rounded);

  const PartCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// 一件器材
///
/// [inputs] 是该器材接入装置后带来的物理量（符号 → 数值 + 单位），
/// [outputs] 是它对外提供的读数。
class Part {
  const Part({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.inputs = const {},
    this.outputs = const {},
    this.min,
    this.max,
    this.unit = '',
    this.step = 0.1,
  });

  final String id;
  final String name;
  final PartCategory category;
  final String description;

  /// 该器材可配置的参数：符号 → (最小值, 最大值, 单位, 步长)
  final Map<String, PartParam> inputs;

  /// 该器材提供的读数：符号 → (名称, 单位)
  final Map<String, PartReading> outputs;

  final double? min;
  final double? max;
  final String unit;
  final double step;
}

/// 器材的一个可调参数
class PartParam {
  const PartParam({
    required this.symbol,
    required this.name,
    required this.min,
    required this.max,
    this.unit = '',
    this.step = 0.1,
    this.value,
  });

  final String symbol;
  final String name;
  final double min;
  final double max;
  final String unit;
  final double step;
  final double? value;

  double get defaultValue => value ?? (min + max) / 2;
}

/// 器材提供的一个读数
class PartReading {
  const PartReading({required this.symbol, required this.name, this.unit = ''});

  final String symbol;
  final String name;
  final String unit;
}

/// 用户拼装的实验
class DiyExperiment {
  const DiyExperiment({
    required this.id,
    required this.name,
    required this.parts,
    required this.createdAt,
    this.note = '',
    this.params = const {},
  });

  final String id;
  final String name;

  /// 已拼装的器材 id 列表（同一器材可重复使用，如多个电阻）
  final List<String> parts;

  final DateTime createdAt;
  final String note;

  /// 用户调整过的参数值，键由 [DiyCalculator.paramKey] 生成
  final Map<String, double> params;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parts': parts,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'note': note,
        'params': params,
      };

  factory DiyExperiment.fromJson(Map<String, dynamic> json) => DiyExperiment(
        id: json['id'] as String,
        name: json['name'] as String,
        parts: (json['parts'] as List? ?? const []).cast<String>(),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            (json['createdAt'] as num?)?.toInt() ?? 0),
        note: json['note'] as String? ?? '',
        params: ((json['params'] as Map?) ?? const {}).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      );
}

/// 拼装结果的计算结果
class DiyResult {
  const DiyResult({
    required this.readings,
    required this.equations,
    this.warnings = const [],
    this.valid = true,
  });

  /// 读数：符号 → (名称, 数值, 单位)
  final Map<String, DiyReading> readings;

  /// 推导过程中用到的公式，按顺序展示
  final List<String> equations;

  /// 装配不完整或参数冲突的提示
  final List<String> warnings;

  final bool valid;
}

/// 一个读数
class DiyReading {
  const DiyReading({
    required this.name,
    required this.value,
    this.unit = '',
  });

  final String name;
  final double value;
  final String unit;

  String get display {
    final v = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    return unit.isEmpty ? v : '$v $unit';
  }
}

/// 器材库与拼装计算
class PartLibrary {
  const PartLibrary._();

  static const List<Part> all = [
    // ───── 电源 ─────
    Part(
      id: 'battery',
      name: '干电池组',
      category: PartCategory.source,
      description: '提供稳定的直流电动势',
      min: 1.5,
      max: 12,
      unit: 'V',
      step: 0.5,
      inputs: {
        'emf': PartParam(symbol: 'E', name: '电动势', min: 1.5, max: 12, unit: 'V', step: 0.5),
      },
      outputs: {
        'emf': PartReading(symbol: 'E', name: '电动势', unit: 'V'),
      },
    ),
    Part(
      id: 'power-supply',
      name: '学生电源',
      category: PartCategory.source,
      description: '可调直流电源，带内阻',
      min: 0,
      max: 12,
      unit: 'V',
      step: 0.5,
      inputs: {
        'emf': PartParam(symbol: 'E', name: '输出电压', min: 0, max: 12, unit: 'V', step: 0.5),
        'r': PartParam(symbol: 'r', name: '内阻', min: 0, max: 3, unit: 'Ω', step: 0.5),
      },
      outputs: {
        'emf': PartReading(symbol: 'E', name: '输出电压', unit: 'V'),
        'r': PartReading(symbol: 'r', name: '内阻', unit: 'Ω'),
      },
    ),
    // ───── 负载 ─────
    Part(
      id: 'resistor',
      name: '定值电阻',
      category: PartCategory.load,
      description: '欧姆定律负载',
      min: 1,
      max: 100,
      unit: 'Ω',
      step: 1,
      inputs: {
        'R': PartParam(symbol: 'R', name: '电阻值', min: 1, max: 100, unit: 'Ω', step: 1),
      },
      outputs: {
        'R': PartReading(symbol: 'R', name: '电阻值', unit: 'Ω'),
      },
    ),
    Part(
      id: 'lamp',
      name: '小灯泡',
      category: PartCategory.load,
      description: '可视为电阻性负载',
      min: 2,
      max: 30,
      unit: 'Ω',
      step: 1,
      inputs: {
        'R': PartParam(symbol: 'R', name: '灯丝电阻', min: 2, max: 30, unit: 'Ω', step: 1),
      },
      outputs: {
        'R': PartReading(symbol: 'R', name: '灯丝电阻', unit: 'Ω'),
      },
    ),
    Part(
      id: 'motor',
      name: '电动机',
      category: PartCategory.load,
      description: '把电能转化为机械能',
      min: 5,
      max: 50,
      unit: 'Ω',
      step: 1,
      inputs: {
        'R': PartParam(symbol: 'R', name: '线圈电阻', min: 5, max: 50, unit: 'Ω', step: 1),
      },
      outputs: {
        'R': PartReading(symbol: 'R', name: '线圈电阻', unit: 'Ω'),
      },
    ),
    Part(
      id: 'beaker-water',
      name: '烧杯（装水）',
      category: PartCategory.medium,
      description: '提供液体压强环境',
      min: 5,
      max: 50,
      unit: 'cm',
      step: 1,
      inputs: {
        'h': PartParam(symbol: 'h', name: '水深', min: 5, max: 50, unit: 'cm', step: 1),
        'rho': PartParam(symbol: 'ρ', name: '液体密度', min: 800, max: 1300, unit: 'kg/m³', step: 50),
      },
      outputs: {
        'rho': PartReading(symbol: 'ρ', name: '液体密度', unit: 'kg/m³'),
      },
    ),
    Part(
      id: 'spring',
      name: '轻质弹簧',
      category: PartCategory.structure,
      description: '提供弹力',
      min: 10,
      max: 200,
      unit: 'N/m',
      step: 5,
      inputs: {
        'k': PartParam(symbol: 'k', name: '劲度系数', min: 10, max: 200, unit: 'N/m', step: 5),
      },
      outputs: {
        'k': PartReading(symbol: 'k', name: '劲度系数', unit: 'N/m'),
      },
    ),
    Part(
      id: 'block',
      name: '重物',
      category: PartCategory.structure,
      description: '提供质量与重力，密度决定浮沉',
      min: 0.1,
      max: 10,
      unit: 'kg',
      step: 0.1,
      inputs: {
        'm': PartParam(symbol: 'm', name: '质量', min: 0.1, max: 10, unit: 'kg', step: 0.1),
        'rhoObj': PartParam(symbol: 'ρ物', name: '物体密度', min: 200, max: 8000, unit: 'kg/m³', step: 100),
      },
      outputs: {
        'm': PartReading(symbol: 'm', name: '质量', unit: 'kg'),
      },
    ),
    Part(
      id: 'pulley',
      name: '定滑轮',
      category: PartCategory.structure,
      description: '改变力的方向，不改变大小',
      min: 0,
      max: 2,
      unit: '',
      step: 1,
      inputs: {
        'n': PartParam(symbol: 'n', name: '承担动力的绳子段数', min: 1, max: 2, step: 1),
      },
      outputs: {},
    ),
    // ───── 仪表 ─────
    Part(
      id: 'ammeter',
      name: '电流表',
      category: PartCategory.meter,
      description: '测量通过电路的电流',
      min: 0,
      max: 3,
      unit: 'A',
      step: 0.1,
      inputs: {},
      outputs: {},
    ),
    Part(
      id: 'voltmeter',
      name: '电压表',
      category: PartCategory.meter,
      description: '测量两点间的电势差',
      min: 0,
      max: 15,
      unit: 'V',
      step: 0.1,
      inputs: {},
      outputs: {},
    ),
    Part(
      id: 'rheostat',
      name: '滑动变阻器',
      category: PartCategory.load,
      description: '可连续调节的电阻',
      min: 0,
      max: 20,
      unit: 'Ω',
      step: 1,
      inputs: {
        'R': PartParam(symbol: 'R', name: '接入电阻', min: 0, max: 20, unit: 'Ω', step: 1),
      },
      outputs: {
        'R': PartReading(symbol: 'R', name: '接入电阻', unit: 'Ω'),
      },
    ),
    // ───── 导线与工具 ─────
    Part(
      id: 'wire',
      name: '导线',
      category: PartCategory.wire,
      description: '忽略电阻的理想导线',
      min: 0,
      max: 0,
      unit: '',
      step: 1,
      inputs: {},
      outputs: {},
    ),
    Part(
      id: 'switch',
      name: '开关',
      category: PartCategory.tool,
      description: '控制电路通断',
      min: 0,
      max: 1,
      unit: '',
      step: 1,
      inputs: {},
      outputs: {},
    ),
  ];

  static Part? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<Part> byCategory(PartCategory c) =>
      all.where((p) => p.category == c).toList();
}

/// 拼装计算器。
///
/// 根据已拼装的器材，推导出电路或力学装置的各项读数与所用公式。
class DiyCalculator {
  const DiyCalculator._();

  /// 生成一个器材参数的覆盖键
  static String paramKey(int index, String partId, String key) =>
      '$index:$partId:$key';

  /// 计算拼装结果。
  ///
  /// [overrides] 里存的是用户在操作台上调过的参数值，
  /// 键由 [paramKey] 生成；没有覆盖的参数用器材的默认值。
  static DiyResult compute(
    List<String> partIds, {
    Map<String, double> overrides = const {},
  }) {
    final readings = <String, DiyReading>{};
    final equations = <String>[];
    final warnings = <String>[];

    var hasSource = false;
    var hasLoad = false;
    var hasMeter = false;
    double emf = 0;
    double internalR = 0;
    double totalR = 0;
    double mass = 0;
    double objectRho = 1000;
    double springK = 0;
    double waterDepth = 0;
    double liquidRho = 0;
    int beakerCount = 0;
    int ropeSegments = 1;

    double val(int index, Part part, String key) =>
        overrides[paramKey(index, part.id, key)] ??
        part.inputs[key]!.defaultValue;

    for (var i = 0; i < partIds.length; i++) {
      final id = partIds[i];
      final part = PartLibrary.byId(id);
      if (part == null) continue;
      switch (part.id) {
        case 'battery':
        case 'power-supply':
          hasSource = true;
          emf += val(i, part, 'emf');
          internalR += part.inputs.containsKey('r')
              ? overrides[paramKey(i, part.id, 'r')] ??
                  part.inputs['r']!.defaultValue
              : 0;
        case 'resistor':
        case 'lamp':
        case 'motor':
        case 'rheostat':
          hasLoad = true;
          totalR += val(i, part, 'R');
        case 'ammeter':
        case 'voltmeter':
          hasMeter = true;
        case 'beaker-water':
          waterDepth += val(i, part, 'h') / 100;
          liquidRho += val(i, part, 'rho');
          beakerCount++;
        case 'spring':
          springK += val(i, part, 'k');
        case 'block':
          mass += val(i, part, 'm');
          objectRho = val(i, part, 'rhoObj');
        case 'pulley':
          ropeSegments = val(i, part, 'n').round();
      }
    }

    // 多个烧杯时取平均值（同一杯液体，取第一个即可）
    if (beakerCount > 0) {
      liquidRho /= beakerCount;
      waterDepth /= beakerCount;
    }

    // ── 电路部分 ──
    if (hasSource && hasLoad) {
      final rTotal = totalR + internalR;
      final current = emf / rTotal;
      final uTerminal = current * totalR;
      final power = uTerminal * current;
      readings['current'] = DiyReading(name: '电路电流 I', value: current, unit: 'A');
      readings['voltage'] =
          DiyReading(name: '路端电压 U', value: uTerminal, unit: 'V');
      readings['power'] = DiyReading(name: '负载功率 P', value: power, unit: 'W');
      readings['resistance'] =
          DiyReading(name: '总电阻 R', value: rTotal, unit: 'Ω');
      equations.add('总电阻 R总 = R外 + r = '
          '${_f(totalR)} + ${_f(internalR)} = ${_f(rTotal)} Ω');
      equations.add('电流 I = E / R总 = ${_f(emf)} / ${_f(rTotal)} = ${_f(current)} A');
      equations.add('路端电压 U = I·R外 = ${_f(current)} × ${_f(totalR)} = '
          '${_f(uTerminal)} V');
      equations.add('负载功率 P = U·I = ${_f(uTerminal)} × ${_f(current)} = '
          '${_f(power)} W');
    } else if (hasSource && !hasLoad) {
      warnings.add('缺少负载（如电阻、小灯泡），无法计算电流');
    } else if (!hasSource && hasLoad) {
      warnings.add('缺少电源，电路无法工作');
    }

    if (hasMeter) {
      warnings.add('已接入电流表 / 电压表，可在实验页中读取对应示数');
    }

    // ── 力学部分 ──
    if (mass > 0) {
      final g = 9.8;
      final weight = mass * g;
      readings['weight'] = DiyReading(name: '重力 G', value: weight, unit: 'N');
      equations.add('重力 G = mg = ${_f(mass)} × 9.8 = ${_f(weight)} N');

      if (ropeSegments > 1) {
        final f = weight / ropeSegments;
        readings['tension'] = DiyReading(name: '绳中拉力 F', value: f, unit: 'N');
        equations.add('由动平衡 F·n = G，得 F = G/n = ${_f(weight)} / '
            '$ropeSegments = ${_f(f)} N');
      }
    }

    if (springK > 0 && mass > 0) {
      final extension = mass * 9.8 / springK;
      readings['extension'] =
          DiyReading(name: '弹簧伸长量 x', value: extension, unit: 'm');
      equations.add('由胡克定律 F = kx，得 x = mg/k = ${_f(mass * 9.8)} / '
          '${_f(springK)} = ${_f(extension)} m');
    }

    if (partIds.contains('beaker-water')) {
      final g = 9.8;
      final pressure = liquidRho * g * waterDepth;
      readings['pressure'] =
          DiyReading(name: '液体压强 p', value: pressure, unit: 'Pa');
      equations.add('液体压强 p = ρgh = ${_f(liquidRho)} × 9.8 × ${_f(waterDepth)} '
          '= ${_f(pressure)} Pa');

      if (mass > 0) {
        // 物体完全浸没时 V排 = V物 = m/ρ物
        final volume = mass / objectRho;
        final buoyancy = liquidRho * g * volume;
        readings['buoyancy'] =
            DiyReading(name: '浮力 F浮', value: buoyancy, unit: 'N');
        equations.add('物体体积 V = m/ρ物 = ${_f(mass)} / ${_f(objectRho)} = '
            '${_f(volume)} m³');
        equations.add('浮力 F浮 = ρ液·g·V排 = ${_f(liquidRho)} × 9.8 × '
            '${_f(volume)} = ${_f(buoyancy)} N');
        final state = buoyancy > mass * 9.8
            ? '上浮'
            : (buoyancy < mass * 9.8 ? '下沉' : '悬浮');
        readings['floatState'] =
            DiyReading(name: '浮沉状态', value: state.hashCode.toDouble());
        equations.add('比较 F浮 = ${_f(buoyancy)} N 与 G = ${_f(mass * 9.8)} N，'
            '物体将$state');
      }
    }

    if (readings.isEmpty) {
      warnings.add('还没有拼装任何器材，从左侧器材库中挑选吧');
    }

    return DiyResult(
      readings: readings,
      equations: equations,
      warnings: warnings,
      valid: !warnings.contains('还没有拼装任何器材，从左侧器材库中挑选吧'),
    );
  }

  static String _f(double v) {
    if (v == 0) return '0';
    final r = (v * 100).round() / 100;
    return r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toString();
  }

  /// 估算一个装置需要的最小器材集合，供「一键示例」使用
  static List<String> presets(PartCategory category) {
    switch (category) {
      case PartCategory.source:
        return const ['power-supply', 'resistor', 'ammeter', 'voltmeter', 'switch'];
      case PartCategory.load:
        return const ['power-supply', 'lamp', 'rheostat', 'ammeter', 'voltmeter'];
      case PartCategory.meter:
        return const ['power-supply', 'resistor', 'ammeter', 'voltmeter'];
      case PartCategory.wire:
        return const ['power-supply', 'resistor', 'ammeter'];
      case PartCategory.structure:
        return const ['block', 'spring', 'pulley'];
      case PartCategory.medium:
        return const ['beaker-water', 'block'];
      case PartCategory.tool:
        return const ['power-supply', 'switch', 'resistor'];
    }
  }

  /// 圆周长等常用换算，供 UI 展示
  static double circumference(double r) => 2 * math.pi * r;
}
