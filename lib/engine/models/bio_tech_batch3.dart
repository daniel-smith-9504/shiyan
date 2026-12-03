import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 基因突变与自然选择
class MutationModel extends SimModel {
  double _rate = 0.01;
  double _population = 1000;
  double _selection = 0.2;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'rate',
          label: '突变率',
          min: 0.001,
          max: 0.1,
          value: _rate,
          unit: '%',
          step: 0.001,
        ),
        SimControl(
          key: 'population',
          label: '种群数量',
          min: 100,
          max: 5000,
          value: _population,
          step: 100,
        ),
        SimControl(
          key: 'selection',
          label: '选择压力',
          min: 0,
          max: 0.8,
          value: _selection,
          step: 0.05,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'rate':
        _rate = value;
      case 'population':
        _population = value;
      case 'selection':
        _selection = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final mutants = _population * _rate;
    final survived = mutants * (1 - _selection) + _population * _rate * _selection;
    return SimSnapshot(
      numbers: {
        'rate': _rate,
        'population': _population,
        'selection': _selection,
        'mutants': mutants,
        'survived': survived,
      },
      texts: {
        'conclusion': '每代约有 ${Num.f(mutants, digits: 1)} 个个体发生突变，'
            '其中 ${Num.f(survived, digits: 1)} 个能存活下来',
        'law': '突变是不定向的，自然选择是定向的，有利变异逐代积累是生物进化的实质',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final total = 40;
    final mutants = (total * _rate / 0.1).round().clamp(0, total);
    for (var i = 0; i < total; i++) {
      final col = i % 10;
      final row = i ~/ 10;
      final p = Offset(cx - 90 + col * 20, cy - 50 + row * 24);
      final isMutant = i < mutants;
      LabPaint.circle(canvas, p, 7,
          color: isMutant ? AppColors.danger : AppColors.primary, fill: true);
    }
    LabPaint.readout(canvas, '突变个体', '${Num.f(_population * _rate, digits: 1)} 个',
        at: Offset(size.width * 0.08, size.height * 0.14), accent: AppColors.danger);
    LabPaint.readout(canvas, '选择压力', '${Num.f(_selection * 100, digits: 0)} %',
        at: Offset(size.width * 0.08, size.height * 0.28), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '突变与选择';
}

/// 遗传密码与蛋白质合成
class ProteinSynthesisModel extends SimModel {
  int _base = 0;

  static const _dna = ['ATG GCT TGA', 'TGG CCT AGT'];
  static const _amino = ['甲硫氨酸—丙氨酸', '色氨酸—脯氨酸—丝氨酸'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'base',
          label: 'DNA 模板链片段',
          min: 0,
          max: 1,
          value: _base.toDouble(),
          divisions: 2,
          optionLabels: const ['片段一', '片段二'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'base') _base = value.round().clamp(0, 1);
  }

  @override
  SimSnapshot get snapshot {
    final codons = _dna[_base].split(' ');
    final stop = codons.last;
    final aa = _amino[_base];
    return SimSnapshot(
      numbers: {'base': _base.toDouble(), 'codons': codons.length.toDouble()},
      texts: {
        'codons': 'mRNA 密码子：${codons.join(' — ')}',
        'stop': stop == 'TGA' ? '终止密码子不编码氨基酸' : '继续编码氨基酸',
        'conclusion': '翻译得到 $aa，共 ${codons.length - 1} 个氨基酸',
        'law': '密码子有 64 种，3 个碱基决定 1 个氨基酸，mRNA 上的碱基顺序决定蛋白质中氨基酸的顺序',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final codons = _dna[_base].split(' ');
    final x0 = size.width * 0.14;
    final w = size.width * 0.72;
    for (var i = 0; i < codons.length; i++) {
      final r = Rect.fromLTWH(x0 + i * (w / 3), size.height * 0.24, w / 3 - 6, 34);
      canvas.drawRect(r, Paint()..color = AppColors.primary.withValues(alpha: 0.35));
      LabPaint.label(canvas, codons[i], Offset(r.center.dx, r.center.dy),
          color: AppColors.text, size: 12, center: true);
    }
    LabPaint.arrow(canvas, Offset(size.width * 0.5, size.height * 0.42),
        Offset(size.width * 0.5, size.height * 0.56), color: AppColors.chartAxis, width: 2);
    for (var i = 0; i < codons.length - 1; i++) {
      final r = Rect.fromLTWH(
          x0 + i * (w / 3) + 10, size.height * 0.6, w / 3 - 26, 28);
      canvas.drawRect(r, Paint()..color = AppColors.success.withValues(alpha: 0.35));
    }
    LabPaint.label(canvas, '氨基酸', Offset(size.width * 0.5, size.height * 0.74),
        color: AppColors.textDim, size: 12, center: true);
  }

  @override
  String get deviceLabel => '翻译过程';
}

/// 群落演替
class SuccessionModel extends SimModel {
  int _year = 0;

  static const _stages = ['裸地阶段', '草本阶段', '灌木阶段', '乔木阶段'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'year',
          label: '演替时间',
          min: 0,
          max: 3,
          value: _year.toDouble(),
          divisions: 4,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'year') _year = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot {
    final primary = _year >= 3;
    return SimSnapshot(
      numbers: {'year': _year.toDouble(), 'species': (_year + 1) * 4.0},
      texts: {
        'stage': _stages[_year],
        'type': primary ? '初生演替' : '初生演替进行中',
        'conclusion': '目前处于${_stages[_year]}，物种数增加到 ${(_year + 1) * 4} 种',
        'law': '群落演替分为初生演替和次生演替，火灾后的草原属于次生演替，速度更快',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.78;
    LabPaint.line(canvas, Offset(size.width * 0.08, baseY),
        Offset(size.width * 0.92, baseY), color: AppColors.chartAxis, width: 3);
    // 草
    for (var i = 0; i < 8; i++) {
      final x = size.width * 0.12 + i * 26;
      final h = 10.0 + (i % 3) * 6;
      LabPaint.line(canvas, Offset(x, baseY), Offset(x + 3, baseY - h),
          color: AppColors.success, width: 2);
    }
    // 灌木
    if (_year >= 2) {
      for (var i = 0; i < 3; i++) {
        final x = size.width * 0.4 + i * 46;
        canvas.drawCircle(Offset(x, baseY - 22), 18,
            Paint()..color = AppColors.biology.withValues(alpha: 0.7));
      }
    }
    // 乔木
    if (_year >= 3) {
      for (var i = 0; i < 2; i++) {
        final x = size.width * 0.68 + i * 70;
        LabPaint.line(canvas, Offset(x, baseY), Offset(x, baseY - 46),
            color: AppColors.textDim, width: 5);
        canvas.drawCircle(Offset(x, baseY - 62), 26,
            Paint()..color = AppColors.success.withValues(alpha: 0.8));
      }
    }
    LabPaint.readout(canvas, '演替阶段', _stages[_year],
        at: Offset(size.width * 0.1, size.height * 0.14), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '群落演替';
}

/// 生态系统中的能量流动
class EnergyFlowModel extends SimModel {
  double _producer = 10000;
  double _efficiency = 0.2;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'producer',
          label: '生产者固定的太阳能',
          min: 1000,
          max: 50000,
          value: _producer,
          unit: 'J',
          step: 1000,
        ),
        SimControl(
          key: 'efficiency',
          label: '传递效率',
          min: 0.05,
          max: 0.25,
          value: _efficiency,
          step: 0.01,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'producer':
        _producer = value;
      case 'efficiency':
        _efficiency = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final primary = _producer * _efficiency;
    final secondary = primary * _efficiency;
    final tertiary = secondary * _efficiency;
    return SimSnapshot(
      numbers: {
        'producer': _producer,
        'efficiency': _efficiency,
        'primary': primary,
        'secondary': secondary,
        'tertiary': tertiary,
      },
      texts: {
        'conclusion': '初级消费者获得 ${Num.f(primary, digits: 0)} J，'
            '次级消费者 ${Num.f(secondary, digits: 0)} J，最高营养级 '
            '${Num.f(tertiary, digits: 0)} J',
        'law': '能量沿食物链逐级递减，传递效率只有 10% 到 20%，因此食物链一般不超过 4 到 5 个营养级',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final x = size.width * 0.16;
    final w = size.width * 0.68;
    final levels = [
      ('生产者', _producer, AppColors.success),
      ('初级消费者', _producer * _efficiency, AppColors.warning),
      ('次级消费者', _producer * _efficiency * _efficiency, AppColors.danger),
    ];
    for (var i = 0; i < levels.length; i++) {
      final bw = w * (0.4 + 0.6 * math.pow(_efficiency * 4, i));
      final y = size.height * 0.28 + i * 44;
      canvas.drawRect(Rect.fromLTWH(x, y, bw.clamp(30.0, w), 26),
          Paint()..color = levels[i].$3.withValues(alpha: 0.65));
      LabPaint.label(canvas, levels[i].$1, Offset(x + 8, y + 13),
          color: AppColors.bg, size: 11, left: true);
    }
    LabPaint.readout(canvas, '最高营养级能量',
        '${Num.f(_producer * math.pow(_efficiency, 3), digits: 0)} J',
        at: Offset(size.width * 0.56, size.height * 0.2), accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '能量流动';
}

/// 蒸腾作用
class TranspirationModel extends SimModel {
  double _light = 0.8;
  double _humidity = 0.5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'light',
          label: '光照强度',
          min: 0,
          max: 1,
          value: _light,
          step: 0.1,
        ),
        SimControl(
          key: 'humidity',
          label: '空气湿度',
          min: 0.1,
          max: 1,
          value: _humidity,
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'light':
        _light = value;
      case 'humidity':
        _humidity = value;
    }
  }

  @override
  SimSnapshot get snapshot {
    final rate = _light * (1 - _humidity) * 100;
    return SimSnapshot(
      numbers: {
        'light': _light,
        'humidity': _humidity,
        'rate': rate,
      },
      texts: {
        'conclusion': '蒸腾速率约为 ${Num.f(rate, digits: 0)}%，'
            '${rate > 50 ? '蒸腾旺盛' : '蒸腾较弱'}',
        'law': '蒸腾作用散失水分并拉动水分和无机盐向上运输，气孔开度随光照增强而增大',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.44;
    final baseY = size.height * 0.78;
    LabPaint.line(canvas, Offset(cx, baseY), Offset(cx, size.height * 0.38),
        color: AppColors.success, width: 4);
    // 叶片
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, size.height * 0.36), width: 110, height: 46),
        Paint()..color = AppColors.success.withValues(alpha: 0.7));
    // 蒸腾的水汽
    final n = (_light * (1 - _humidity) * 8).round();
    for (var i = 0; i < n; i++) {
      final x = cx - 40 + (i * 23 % 80);
      final y = size.height * 0.2 - (i * 13 % 40);
      LabPaint.circle(canvas, Offset(x, y), 3.6,
          color: AppColors.info.withValues(alpha: 0.9), fill: true);
    }
    LabPaint.readout(canvas, '蒸腾速率', '${Num.f(_light * (1 - _humidity) * 100, digits: 0)} %',
        at: Offset(size.width * 0.62, size.height * 0.2), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '蒸腾作用';
}

/// 食物的消化与营养吸收
class DigestionModel extends SimModel {
  int _food = 0;

  static const _names = ['米饭', '馒头', '牛奶'];
  static const _carb = [80.0, 70.0, 4.0];
  static const _protein = [7.0, 8.0, 3.0];
  static const _fat = [1.0, 2.0, 3.5];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'food',
          label: '食物',
          min: 0,
          max: 2,
          value: _food.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'food') _food = value.round().clamp(0, 2);
  }

  @override
  SimSnapshot get snapshot {
    final carb = _carb[_food];
    final protein = _protein[_food];
    final fat = _fat[_food];
    final energy = carb * 4 + protein * 4 + fat * 9;
    // 按供能多少判断主要供能物质
    final main = fat * 9 >= carb * 4 && fat * 9 >= protein * 4
        ? '脂肪'
        : (carb * 4 >= protein * 4 ? '糖类' : '蛋白质');
    return SimSnapshot(
      numbers: {
        'food': _food.toDouble(),
        'carb': carb,
        'protein': protein,
        'fat': fat,
        'energy': energy,
      },
      texts: {
        'main': main,
        'conclusion': '每 100 g ${_names[_food]}含能量约 ${Num.f(energy, digits: 0)} kJ，'
            '主要供能物质是$main',
        'law': '糖类、脂肪和蛋白质都能为人体供能，其中糖类是主要供能物质，脂肪是储能物质',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    // 消化道示意
    final path = Path()
      ..moveTo(cx - 90, cy - 40)
      ..quadraticBezierTo(cx, cy - 70, cx + 90, cy - 30)
      ..quadraticBezierTo(cx + 60, cy + 10, cx, cy)
      ..quadraticBezierTo(cx - 60, cy - 10, cx - 90, cy - 40);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );
    LabPaint.label(canvas, '消化道', Offset(cx, cy + 44),
        color: AppColors.textDim, size: 12, center: true);
    final carb = _carb[_food];
    final protein = _protein[_food];
    final fat = _fat[_food];
    LabPaint.readout(canvas, '糖类', '${Num.f(carb, digits: 0)} g',
        at: Offset(size.width * 0.08, size.height * 0.16), accent: AppColors.warning);
    LabPaint.readout(canvas, '蛋白质', '${Num.f(protein, digits: 0)} g',
        at: Offset(size.width * 0.08, size.height * 0.3), accent: AppColors.primary);
    LabPaint.readout(canvas, '脂肪', '${Num.f(fat, digits: 1)} g',
        at: Offset(size.width * 0.08, size.height * 0.44), accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '食物与消化';
}

/// 病毒与细菌的比较
class VirusModel extends SimModel {
  int _type = 0;

  static const _names = ['病毒', '细菌'];
  static const _size = [0.1, 2.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '观察对象',
          min: 0,
          max: 1,
          value: _type.toDouble(),
          divisions: 2,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'type') _type = value.round().clamp(0, 1);
  }

  @override
  SimSnapshot get snapshot {
    final virus = _type == 0;
    return SimSnapshot(
      numbers: {'type': _type.toDouble(), 'size': _size[_type]},
      texts: {
        'structure': virus ? '没有细胞结构，只有蛋白质外壳和内部遗传物质' : '有细胞结构，有细胞壁和细胞膜',
        'conclusion': virus
            ? '病毒没有细胞结构，必须寄生在活细胞内才能生活和繁殖'
            : '细菌是单细胞生物，有细胞结构，能独立生活',
        'law': '病毒只能寄生在活细胞中，靠宿主的物质和能量生存繁殖',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    if (_type == 0) {
      // 病毒：多面体外形
      final path = Path();
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final p = Offset(cx + math.cos(a) * 34, cy + math.sin(a) * 34);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = AppColors.chemistry.withValues(alpha: 0.4));
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.chemistry
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      LabPaint.circle(canvas, Offset(cx, cy), 10, color: AppColors.danger, fill: true);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4 + 0.2;
        LabPaint.line(canvas,
            Offset(cx + math.cos(a) * 34, cy + math.sin(a) * 34),
            Offset(cx + math.cos(a) * 46, cy + math.sin(a) * 46),
            color: AppColors.chemistry, width: 2);
      }
    } else {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 90, height: 50),
          Paint()..color = AppColors.biology.withValues(alpha: 0.3));
      LabPaint.ellipse(canvas, Offset(cx, cy), 45, 25, AppColors.biology, width: 2.4);
      LabPaint.circle(canvas, Offset(cx - 12, cy), 9, color: AppColors.primary, fill: true);
    }
    LabPaint.label(canvas, _names[_type], Offset(cx, size.height * 0.84),
        color: AppColors.primary, size: 15, center: true);
  }

  @override
  String get deviceLabel => '病毒与细菌';
}

/// 细胞分裂与生长
class CellDivisionModel extends SimModel {
  int _stage = 0;

  static const _stages = ['间期', '前期', '中期', '后期', '末期'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'stage',
          label: '分裂时期',
          min: 0,
          max: 4,
          value: _stage.toDouble(),
          divisions: 5,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'stage') _stage = value.round().clamp(0, 4);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {'stage': _stage.toDouble(), 'chromosomes': 4.0},
      texts: {
        'stage': _stages[_stage],
        'conclusion': '有丝分裂中染色体的行为在间期复制、后期平均分配到两个子细胞',
        'law': '有丝分裂时染色体数目不变，DNA 分子数目在间期加倍后又恢复到原来的数目',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    // 细胞
    canvas.drawCircle(Offset(cx, cy), 60, Paint()..color = AppColors.biology.withValues(alpha: 0.12));
    LabPaint.circle(canvas, Offset(cx, cy), 60, color: AppColors.chartAxis, width: 2.4);
    // 染色体
    if (_stage <= 1) {
      for (var i = 0; i < 4; i++) {
        final x = cx - 30 + i * 20;
        LabPaint.line(canvas, Offset(x, cy - 20), Offset(x, cy + 20),
            color: AppColors.primary, width: 3);
      }
    } else if (_stage == 2) {
      for (var i = 0; i < 4; i++) {
        final x = cx - 30 + i * 20;
        LabPaint.circle(canvas, Offset(x, cy), 5, color: AppColors.primary, fill: true);
      }
    } else {
      for (var i = 0; i < 2; i++) {
        for (var j = 0; j < 2; j++) {
          final x = cx - 34 + i * 68;
          final y = cy - 18 + j * 36;
          LabPaint.line(canvas, Offset(x, y - 12), Offset(x, y + 12),
              color: AppColors.danger, width: 3);
        }
      }
    }
    LabPaint.readout(canvas, '时期', _stages[_stage],
        at: Offset(size.width * 0.1, size.height * 0.16), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '有丝分裂';
}

/// 声音传感器
class SoundSensorModel extends SimModel {
  double _level = 30;
  int _kind = 0;

  static const _names = ['普通说话', '大声喊叫', '轻微响动'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'level',
          label: '声音强度',
          min: 0,
          max: 120,
          value: _level,
          unit: 'dB',
          step: 5,
        ),
        SimControl(
          key: 'kind',
          label: '声源',
          min: 0,
          max: 2,
          value: _kind.toDouble(),
          divisions: 3,
          optionLabels: _names,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'level':
        _level = value;
      case 'kind':
        _kind = value.round().clamp(0, 2);
    }
  }

  @override
  SimSnapshot get snapshot {
    final harm = _level > 85;
    return SimSnapshot(
      numbers: {'level': _level, 'kind': _kind.toDouble()},
      texts: {
        'state': harm ? '超过安全值，有损听力' : '在安全范围内',
        'conclusion': '当前 ${Num.f(_level, digits: 0)} dB，'
            '${harm ? '长时间会损伤听力' : '对听力没有危害'}',
        'law': '为了保护听力，声音不应超过 90 dB，超过 50 dB 的环境会影响睡眠和正常工作',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.5;
    // 声波
    final path = Path();
    for (var i = 0; i <= 80; i++) {
      final x = size.width * 0.12 + size.width * 0.76 * i / 80;
      final amp = 6 + _level / 8;
      final y = cy + amp * math.sin(i * 0.5);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 麦克风
    canvas.drawCircle(Offset(size.width * 0.86, cy), 16,
        Paint()..color = AppColors.technology.withValues(alpha: 0.6));
    LabPaint.circle(canvas, Offset(size.width * 0.86, cy), 16, color: AppColors.technology, width: 2);
    LabPaint.readout(canvas, '声音强度', '${Num.f(_level, digits: 0)} dB',
        at: Offset(size.width * 0.12, size.height * 0.16), accent: AppColors.technology);
    LabPaint.readout(canvas, '安全', _level > 85 ? '超出安全值' : '安全',
        at: Offset(size.width * 0.12, size.height * 0.3),
        accent: _level > 85 ? AppColors.danger : AppColors.success);
  }

  @override
  String get deviceLabel => '声音传感器';
}

/// 加速度传感器
class AccelSensorModel extends SimModel {
  double _a = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'a',
          label: '加速度',
          min: -20,
          max: 20,
          value: _a,
          unit: 'm/s²',
          step: 0.5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'a') _a = value;
  }

  @override
  SimSnapshot get snapshot {
    final force = _a.abs() * 65;
    return SimSnapshot(
      numbers: {'a': _a, 'force': force},
      texts: {
        'direction': _a > 0 ? '向前加速' : (_a < 0 ? '向后加速' : '静止或匀速'),
        'conclusion': '传感器测得加速度 ${Num.f(_a, digits: 1)} m/s²，'
            '相当于 ${Num.f(force, digits: 0)} N 的作用力',
        'law': '加速度传感器能测量物体速度变化的快慢，手机计步就是利用了这一原理',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    // 手机
    canvas.drawRect(Rect.fromLTWH(cx - 26, cy - 46, 52, 92),
        Paint()..color = AppColors.technology.withValues(alpha: 0.35));
    LabPaint.rect(canvas, Rect.fromLTWH(cx - 26, cy - 46, 52, 92),
        Paint()
          ..color = AppColors.technology
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    // 惯性块
    final off = _a / 20 * 20;
    canvas.drawCircle(Offset(cx - off, cy), 10, Paint()..color = AppColors.danger);
    // 加速度指示
    final bar = Rect.fromLTWH(size.width * 0.16, size.height * 0.82, size.width * 0.68, 12);
    canvas.drawRect(bar, Paint()..color = AppColors.bgElevated);
    final mid = bar.center.dx;
    final w = (_a / 20) * bar.width / 2;
    canvas.drawRect(
        Rect.fromLTWH(_a >= 0 ? mid : mid + w, bar.top, w.abs(), bar.height),
        Paint()..color = AppColors.primary);
    LabPaint.readout(canvas, '加速度', '${Num.f(_a, digits: 1)} m/s²',
        at: Offset(size.width * 0.12, size.height * 0.16), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '加速度传感器';
}
