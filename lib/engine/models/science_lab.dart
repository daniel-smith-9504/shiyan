import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 声音的高与响：小学阶段的声音启蒙装置
class SoundLabModel extends SimModel {
  double _freq = 440;
  double _volume = 60;
  double _distance = 5;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'freq',
          label: '振动频率',
          min: 100,
          max: 1200,
          value: _freq,
          unit: 'Hz',
          step: 10,
        ),
        SimControl(
          key: 'volume',
          label: '振幅',
          min: 10,
          max: 100,
          value: _volume,
          unit: '%',
          step: 1,
        ),
        SimControl(
          key: 'distance',
          label: '听者距离',
          min: 1,
          max: 50,
          value: _distance,
          unit: 'm',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'freq') _freq = value;
    if (key == 'volume') _volume = value;
    if (key == 'distance') _distance = value;
  }

  /// 距离每翻一倍，声压约下降 6 dB
  double get _level => _volume - 6 * math.log(_distance) / math.ln10;

  @override
  SimSnapshot get snapshot {
    final pitch = _freq < 300
        ? '低沉'
        : _freq < 800
            ? '适中'
            : '高亢';
    return SimSnapshot(
      numbers: {
        'freq': _freq,
        'volume': _volume,
        'distance': _distance,
        'level': _level,
        'echo': 2 * _distance / 340,
      },
      texts: {
        'formula': '频率决定音调，振幅决定响度',
        'conclusion': '频率 ${Num.f(_freq, digits: 0)} Hz，声音$pitch；'
            '在 ${Num.f(_distance, digits: 0)} m 处听起来约 ${Num.f(_level, digits: 0)} dB',
        'law': '频率越高音调越高，振幅越大响度越大；声音在传播中会逐渐减弱',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    // 声源
    final sx = size.width * 0.18;
    canvas.drawCircle(Offset(sx, cy), 16, Paint()..color = AppColors.warning);
    // 声波
    final amp = size.height * 0.09 * (_volume / 100);
    final wave = Path();
    for (var x = sx + 22.0; x <= size.width * 0.72; x += 2) {
      final k = (x - sx) / (size.width * 0.06);
      final y = cy + math.sin(k * math.pi * 2) * amp * math.exp(-x / (size.width * 1.4));
      if (x == sx + 22.0) {
        wave.moveTo(x, y);
      } else {
        wave.lineTo(x, y);
      }
    }
    canvas.drawPath(
      wave,
      Paint()
        ..color = AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 听者
    final ex = size.width * 0.78;
    canvas.drawCircle(Offset(ex, cy), 12, Paint()..color = AppColors.primary);
    LabPaint.label(canvas, '声源', Offset(sx, cy - 30),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.label(canvas, '听者', Offset(ex, cy - 26),
        color: AppColors.primary, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('频率', '${Num.f(_freq, digits: 0)} Hz'),
      ('响度', '${Num.f(_level, digits: 0)} dB'),
    ], area: Rect.fromLTWH(size.width * 0.05, size.height * 0.72, size.width * 0.9, 44),
        accent: AppColors.info);
  }

  @override
  String get deviceLabel => '声音的传播';
}

/// 科学史卡片：按顺序推进的历史节点
class TimelineModel extends SimModel {
  TimelineModel(this.cards);

  /// 每张卡片为（标题, 正文）
  final List<(String, String)> cards;

  /// 当前卡片下标，-1 表示还没开始
  int _index = -1;

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '推进到下一个节点',
          icon: Icons.skip_next_rounded,
          primary: true,
          run: () {
            if (_index < cards.length - 1) _index++;
          },
        ),
        SimAction(
          label: '回到起点',
          icon: Icons.restart_alt_rounded,
          run: () => _index = -1,
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final started = _index >= 0;
    final card = started ? cards[_index] : ('尚未开始', '点击「推进到下一个节点」开始这段科学史');
    return SimSnapshot(
      numbers: {
        'index': (_index + 1).toDouble(),
        'count': cards.length.toDouble(),
      },
      texts: {
        'title': card.$1,
        'content': card.$2,
        'conclusion': started
            ? '第 ${_index + 1}/${cards.length} 个节点：${card.$1}'
            : '一共 ${cards.length} 个历史节点',
        'law': '科学结论往往在长期实验与争论中逐步修正',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final started = _index >= 0;
    final card = started ? cards[_index] : ('尚未开始', '点击「推进到下一个节点」开始这段科学史');
    final area = Rect.fromLTWH(
        size.width * 0.06, size.height * 0.16, size.width * 0.88, size.height * 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(10)),
      Paint()..color = AppColors.bgElevated,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(10)),
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // 时间轴点
    final n = cards.length;
    for (var i = 0; i < n; i++) {
      final x = size.width * 0.12 + i * (size.width * 0.76 / (n - 1));
      final y = size.height * 0.1;
      canvas.drawCircle(Offset(x, y), 5,
          Paint()..color = i <= _index ? AppColors.primary : AppColors.divider);
    }
    LabPaint.label(canvas, card.$1, Offset(area.left + 16, area.top + 22),
        color: AppColors.primary, size: 16, left: true, weight: FontWeight.w700);
    _wrapText(canvas, card.$2, Offset(area.left + 16, area.top + 52),
        area.width - 32, 14);
  }

  void _wrapText(Canvas canvas, String text, Offset at, double maxWidth, double size) {
    const perLine = 22;
    final lines = <String>[];
    for (var i = 0; i < text.length; i += perLine) {
      lines.add(text.substring(i, math.min(i + perLine, text.length)));
    }
    var y = at.dy;
    for (final line in lines) {
      LabPaint.label(canvas, line, Offset(at.dx, y),
          color: AppColors.textDim, size: size, left: true);
      y += size * 1.6;
    }
  }

  @override
  String get deviceLabel => '科学史时间线';
}

/// 烷烃的燃烧：有机化学实验室
class AlkaneCombustionModel extends SimModel {
  double _c = 2;
  double _h = 6;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'c',
          label: '碳原子个数',
          min: 1,
          max: 8,
          value: _c,
          unit: '个',
          step: 1,
        ),
        SimControl(
          key: 'h',
          label: '氢原子个数',
          min: 2,
          max: 18,
          value: _h,
          unit: '个',
          step: 2,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'c') _c = value.roundToDouble();
    if (key == 'h') _h = value.roundToDouble();
  }

  @override
  SimSnapshot get snapshot {
    final mr = 12 * _c + _h;
    final o2 = _c + _h / 4;
    return SimSnapshot(
      numbers: {
        'c': _c,
        'h': _h,
        'mr': mr,
        'o2': o2,
        'co2': _c,
        'h2o': _h / 2,
        'co2Mass': 44 * _c,
        'h2oMass': 9 * _h,
      },
      texts: {
        'formula': 'C$_c H$_h + ($o2) O₂ → $_c CO₂ + ${_h / 2} H₂O',
        'conclusion': 'C$_c H$_h 的相对分子质量为 $mr，完全燃烧需要 $o2 mol 氧气',
        'law': '烷烃通式 CnH2n+2，完全燃烧时每摩尔消耗 (n + 1/2) mol 氧气',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    // 分子结构
    final cy = size.height * 0.3;
    final r = 9.0;
    final spacing = r * 2.4;
    for (var i = 0; i < _c; i++) {
      final x = size.width * 0.2 + i * spacing;
      canvas.drawCircle(Offset(x, cy), r, Paint()..color = AppColors.chemistry);
      LabPaint.label(canvas, 'C', Offset(x, cy), color: AppColors.bg, size: 11, center: true);
      if (i < _c - 1) {
        LabPaint.line(canvas, Offset(x + r, cy), Offset(x + spacing - r, cy),
            color: AppColors.textDim, width: 2);
      }
    }
    LabPaint.readoutRow(canvas, [
      ('相对分子质量', (12 * _c + _h).toStringAsFixed(0)),
      ('耗氧量', '${Num.f(_c + _h / 4, digits: 2)} mol'),
      ('生成 CO₂', '${Num.f(_c, digits: 0)} mol'),
    ], area: Rect.fromLTWH(size.width * 0.06, size.height * 0.56, size.width * 0.88, 44),
        accent: AppColors.chemistry);
  }

  @override
  String get deviceLabel => '烷烃燃烧';
}

/// 酯化反应：有机化学实验室
class EsterificationModel extends SimModel {
  double _acid = 1;
  double _alcohol = 1;
  bool _heating = false;
  double _progress = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'acid',
          label: '乙酸物质的量',
          min: 0.2,
          max: 2,
          value: _acid,
          unit: 'mol',
          step: 0.1,
        ),
        SimControl(
          key: 'alcohol',
          label: '乙醇物质的量',
          min: 0.2,
          max: 2,
          value: _alcohol,
          unit: 'mol',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'acid') _acid = value;
    if (key == 'alcohol') _alcohol = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _heating ? '停止加热' : '加热并加浓硫酸',
          icon: Icons.local_fire_department_rounded,
          primary: true,
          run: () => _heating = !_heating,
        ),
      ];

  @override
  void step(double dt) {
    if (!_heating) return;
    final limit = math.min(_acid, _alcohol);
    if (_progress >= limit - 1e-6) return;
    _progress = math.min(limit, _progress + dt * 0.5);
  }

  @override
  void reset() {
    _progress = 0;
    _heating = false;
  }

  @override
  SimSnapshot get snapshot {
    final limit = math.min(_acid, _alcohol);
    final rate = limit == 0 ? 0.0 : _progress / limit;
    return SimSnapshot(
      numbers: {
        'acid': _acid,
        'alcohol': _alcohol,
        'ester': _progress,
        'water': _progress,
        'rate': rate * 100,
      },
      texts: {
        'formula': 'CH3COOH + C2H5OH ⇌ CH3COOC2H5 + H₂O',
        'conclusion': '生成乙酸乙酯 ${Num.f(_progress, digits: 2)} mol，'
            '转化率 ${Num.f(rate * 100, digits: 0)}%',
        'law': '酯化反应属于可逆反应，浓硫酸作催化剂和吸水剂，升高温度能加快反应速率',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final tube = Rect.fromLTWH(
        size.width * 0.14, size.height * 0.22, size.width * 0.26, size.height * 0.46);
    LabPaint.beaker(canvas, tube,
        fillRatio: (_progress / math.max(_acid, _alcohol)).clamp(0.05, 1.0),
        liquid: AppColors.chemistry);
    if (_heating) {
      LabPaint.label(canvas, '加热中', Offset(tube.center.dx, tube.bottom + 18),
          color: AppColors.danger, size: 12, center: true);
    }
    // 分层：上层油层
    final layerH = tube.height * 0.18 * (_progress / math.max(_acid, _alcohol)).clamp(0.0, 1.0);
    if (layerH > 1) {
      canvas.drawRect(
        Rect.fromLTWH(tube.left + 2, tube.top + 4, tube.width - 4, layerH),
        Paint()..color = AppColors.warning.withValues(alpha: 0.6),
      );
    }
    LabPaint.readoutRow(canvas, [
      ('乙酸乙酯', '${Num.f(_progress, digits: 2)} mol'),
      ('转化率', '${Num.f(_progress / math.max(_acid, _alcohol) * 100, digits: 0)}%'),
    ], area: Rect.fromLTWH(size.width * 0.48, size.height * 0.3, size.width * 0.46, 44),
        accent: AppColors.chemistry);
  }

  @override
  String get deviceLabel => '酯化反应';
}

/// 运动中的能量：体育运动实验室
class SportEnergyModel extends SimModel {
  double _mass = 60;
  double _speed = 5;
  double _minutes = 30;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'mass',
          label: '体重',
          min: 30,
          max: 90,
          value: _mass,
          unit: 'kg',
          step: 1,
        ),
        SimControl(
          key: 'speed',
          label: '运动速度',
          min: 1,
          max: 12,
          value: _speed,
          unit: 'm/s',
          step: 0.5,
        ),
        SimControl(
          key: 'minutes',
          label: '运动时长',
          min: 5,
          max: 120,
          value: _minutes,
          unit: '分钟',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'mass') _mass = value;
    if (key == 'speed') _speed = value;
    if (key == 'minutes') _minutes = value;
  }

  @override
  SimSnapshot get snapshot {
    final momentum = _mass * _speed;
    final kinetic = 0.5 * _mass * _speed * _speed;
    // 跑步的机械功率近似
    final power = _mass * _speed * _speed * 0.6;
    final energy = power * _minutes * 60;
    return SimSnapshot(
      numbers: {
        'mass': _mass,
        'speed': _speed,
        'minutes': _minutes,
        'momentum': momentum,
        'kinetic': kinetic,
        'power': power,
        'energy': energy,
        'calorie': energy / 4184,
      },
      texts: {
        'formula': 'P ≈ mv²，E = Pt',
        'conclusion': '动量 ${Num.f(momentum, digits: 0)} kg·m/s，'
            '功率约 ${Num.f(power, digits: 0)} W，'
            '${_minutes.toStringAsFixed(0)} 分钟消耗约 ${Num.f(energy / 4184, digits: 0)} 千卡',
        'law': '运动时身体的化学能转化为机械能和热能，速度提高一倍，功率约提高到四倍',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final ground = size.height * 0.7;
    LabPaint.line(canvas, Offset(0, ground), Offset(size.width, ground),
        color: AppColors.chartAxis, width: 2);
    final px = size.width * 0.2 + size.width * 0.001 * _speed * 10;
    final scale = size.height * 0.0016 * _mass;
    // 跑步的人
    canvas.drawCircle(Offset(px, ground - scale * 3.1), scale * 0.55,
        Paint()..color = AppColors.primary);
    canvas.drawRect(Rect.fromLTWH(px - scale * 0.3, ground - scale * 2.5, scale * 0.6, scale * 1.6),
        Paint()..color = AppColors.primary.withValues(alpha: 0.85));
    // 速度线
    for (var i = 0; i < 4; i++) {
      final y = ground - scale * (1.4 + i * 0.5);
      LabPaint.dashed(canvas, Offset(px - scale * 3.4, y), Offset(px - scale * 1.2, y),
          color: AppColors.info.withValues(alpha: 0.7));
    }
    LabPaint.readoutRow(canvas, [
      ('动量', Num.f(_mass * _speed, digits: 0)),
      ('功率', '${Num.f(_mass * _speed * _speed * 0.6, digits: 0)} W'),
      ('消耗', '${Num.f(_mass * _speed * _speed * 0.6 * _minutes * 60 / 4184, digits: 0)} kcal'),
    ], area: Rect.fromLTWH(size.width * 0.06, size.height * 0.76, size.width * 0.88, 44),
        accent: AppColors.info);
  }

  @override
  String get deviceLabel => '运动能量消耗';
}

/// 材料燃烧鉴别：家庭与生活科学
class MaterialBurnModel extends SimModel {
  /// 0 棉 1 麻 2 羊毛 3 涤纶 4 塑料
  static const _materials = ['棉', '麻', '羊毛', '涤纶', '塑料'];

  /// 每种材料的燃烧特征：烟、灰烬、熔缩、气味
  static const _traits = [
    ('火焰呈蓝色', '灰烬细灰无熔珠', '不熔缩', '像烧纸的味道'),
    ('火焰明亮', '灰烬多且有硬块', '不熔缩', '有草腥味'),
    ('火焰明亮并有黑烟', '灰烬黑色结块', '不熔缩', '有烧毛发的味道'),
    ('火焰明亮并熔缩', '熔出光亮塑料小球', '熔缩成珠', '有甜腻的味道'),
    ('火焰明亮并有黑烟', '熔出黑色硬块', '熔缩成珠', '有刺鼻的味道'),
  ];

  int _material = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'material',
          label: '待鉴别材料',
          min: 0,
          max: 4,
          value: _material.toDouble(),
          divisions: 5,
          optionLabels: _materials,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'material') {
      _material = value.round().clamp(0, _materials.length - 1);
    }
  }

  @override
  SimSnapshot get snapshot {
    final t = _traits[_material];
    return SimSnapshot(
      numbers: {
        'material': _material.toDouble(),
        'smoke': _material == 3 || _material == 4 ? 1 : 0,
        'melt': _material == 3 || _material == 4 ? 1 : 0,
      },
      texts: {
        'material': _materials[_material],
        'flame': t.$1,
        'ash': t.$2,
        'shape': t.$3,
        'odor': t.$4,
        'conclusion': '${_materials[_material]} 燃烧时${t.$1}，${t.$2}，${t.$3}，${t.$4}',
        'law': '棉、麻、羊毛是天然纤维，主要成分是纤维素或蛋白质；涤纶、塑料是合成材料，燃烧时会熔缩成珠',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.3;
    final base = size.height * 0.72;
    // 坩埚
    canvas.drawPath(
      Path()
        ..moveTo(cx - 36, base - 40)
        ..lineTo(cx + 36, base - 40)
        ..lineTo(cx + 24, base)
        ..lineTo(cx - 24, base)
        ..close(),
      Paint()..color = AppColors.bgElevated,
    );
    // 火焰
    final flameH = 30 + _material * 5.0;
    canvas.drawPath(
      Path()
        ..moveTo(cx, base - 40 - flameH)
        ..lineTo(cx + 12, base - 40)
        ..lineTo(cx - 12, base - 40)
        ..close(),
      Paint()..color = AppColors.warning.withValues(alpha: 0.85),
    );
    // 烟
    if (_material == 3 || _material == 4) {
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(cx + (i - 1) * 9, base - 50 - flameH - i * 11), (6 - i).toDouble(),
          Paint()..color = AppColors.textFaint.withValues(alpha: 0.6),
        );
      }
    }
    LabPaint.label(canvas, _materials[_material], Offset(cx, base + 20),
        color: AppColors.text, size: 14, center: true, weight: FontWeight.w700);
    LabPaint.readoutRow(canvas, [
      ('火焰', _traits[_material].$1),
      ('灰烬', _traits[_material].$2),
    ], area: Rect.fromLTWH(size.width * 0.5, size.height * 0.28, size.width * 0.44, 44),
        accent: AppColors.warning);
  }

  @override
  String get deviceLabel => '纤维燃烧鉴别';
}
