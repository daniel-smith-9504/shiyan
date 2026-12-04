import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 声音的产生与传播：初中物理「声现象」核心实验。
///
/// 三个可调因素对应人教版八年级上册的三个结论：
/// 声音由物体振动产生、传播需要介质、真空不能传声。
class SoundGenerateModel extends SimModel {
  /// 振动频率
  double _freq = 200;

  /// 振幅
  double _amplitude = 3;

  /// 传播介质：0 空气 1 液体 2 固体 3 真空
  int _medium = 0;

  static const _mediumNames = ['空气', '液体', '固体', '真空'];

  /// 各介质中的声速（m/s）
  static const _mediumSpeed = [340.0, 1500.0, 5000.0, 0.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'freq',
          label: '振动频率',
          min: 20,
          max: 2000,
          value: _freq,
          unit: 'Hz',
          step: 10,
        ),
        SimControl(
          key: 'amplitude',
          label: '振幅',
          min: 0.5,
          max: 8,
          value: _amplitude,
          unit: 'mm',
          step: 0.5,
        ),
        SimControl(
          key: 'medium',
          label: '传播介质',
          min: 0,
          max: 3,
          value: _medium.toDouble(),
          divisions: 4,
          optionLabels: _mediumNames,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'freq') _freq = value;
    if (key == 'amplitude') _amplitude = value;
    if (key == 'medium') _medium = value.round().clamp(0, 3);
  }

  @override
  SimSnapshot get snapshot {
    final speed = _mediumSpeed[_medium];
    final vacuum = _medium == 3;
    final pitch = _freq < 300
        ? '低沉'
        : _freq < 800
            ? '适中'
            : '高亢';
    return SimSnapshot(
      numbers: {
        'freq': _freq,
        'amplitude': _amplitude,
        'medium': _medium.toDouble(),
        'speed': speed,
        'distance': vacuum ? 0 : speed * 0.5,
        'energy': _amplitude * _freq / 100,
      },
      texts: {
        'formula': '声音由物体振动产生，传播需要介质',
        'conclusion': vacuum
            ? '真空中不能传声，听不到任何声音'
            : '在${_mediumNames[_medium]}中声速约 ${Num.f(speed, digits: 0)} m/s，'
                '声音$pitch',
        'law': '真空不能传声；固体传声最快、气体最慢；频率越高音调越高',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    // 声源（音叉）
    final sx = size.width * 0.2;
    final vacuum = _medium == 3;
    final amp = _amplitude * 2.2;
    for (final dir in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(sx, cy),
        Offset(sx + dir * 18, cy - 42),
        Paint()
          ..color = AppColors.warning
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    // 振动示意
    final wave = Path();
    final reach = vacuum ? 0.0 : size.width * 0.62;
    for (double x = sx + 24; x <= sx + 24 + reach; x += 2) {
      final k = (x - sx) / 26;
      final decay = 1 - (x - sx) / (reach + 24);
      final y = cy + math.sin(k * math.pi * 2) * amp * decay;
      if (x == sx + 24) {
        wave.moveTo(x, y);
      } else {
        wave.lineTo(x, y);
      }
    }
    canvas.drawPath(
      wave,
      Paint()
        ..color = vacuum ? AppColors.textFaint : AppColors.info
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // 听者
    final ex = size.width * 0.8;
    canvas.drawCircle(Offset(ex, cy), 13, Paint()..color = AppColors.primary);
    LabPaint.label(canvas, '声源', Offset(sx, cy - 58),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.label(canvas, vacuum ? '真空罩' : _mediumNames[_medium],
        Offset((sx + ex) / 2, cy + 40),
        color: vacuum ? AppColors.danger : AppColors.textDim,
        size: 12,
        center: true);
    LabPaint.readoutRow(canvas, [
      ('频率', '${Num.f(_freq, digits: 0)} Hz'),
      ('声速', vacuum ? '0' : '${Num.f(_mediumSpeed[_medium], digits: 0)} m/s'),
    ], area: Rect.fromLTWH(size.width * 0.06, size.height * 0.72, size.width * 0.88, 44),
        accent: AppColors.info);
  }

  @override
  String get deviceLabel => '声音的产生与传播';
}

/// 回声测距：初中物理「声的传播」典型应用。
class EchoRangingModel extends SimModel {
  /// 障碍物距离
  double _distance = 34;

  /// 环境温度
  double _temp = 20;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'distance',
          label: '障碍物距离',
          min: 5,
          max: 200,
          value: _distance,
          unit: 'm',
          step: 1,
        ),
        SimControl(
          key: 'temp',
          label: '环境温度',
          min: 0,
          max: 40,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'distance') _distance = value;
    if (key == 'temp') _temp = value;
  }

  /// 空气中声速随温度升高而增大：v = 331 + 0.6t
  double get _speed => 331 + 0.6 * _temp;

  @override
  SimSnapshot get snapshot {
    final echoTime = 2 * _distance / _speed;
    final humanGap = 0.1;
    final canHear = echoTime > humanGap;
    return SimSnapshot(
      numbers: {
        'distance': _distance,
        'temp': _temp,
        'speed': _speed,
        'echoTime': echoTime,
        'gap': echoTime - humanGap,
      },
      texts: {
        'formula': 's = vt / 2',
        'conclusion': '声速 ${Num.f(_speed, digits: 0)} m/s，'
            '${Num.f(echoTime * 1000, digits: 0)} ms 后听到回声，'
            '${canHear ? '人耳可以分辨' : '回声与原声混在一起，无法分辨'}',
        'law': '人耳分辨回声的最短时间为 0.1 s，对应障碍物至少约 17 m 远',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final baseY = size.height * 0.66;
    // 声源
    final sx = size.width * 0.16;
    canvas.drawCircle(Offset(sx, baseY), 12, Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '声源', Offset(sx, baseY + 22),
        color: AppColors.warning, size: 11, center: true);
    // 障碍物（山墙）
    final wallX = size.width * 0.72;
    canvas.drawPath(
      Path()
        ..moveTo(wallX - 26, baseY)
        ..lineTo(wallX + 4, baseY - 88)
        ..lineTo(wallX + 34, baseY)
        ..close(),
      Paint()..color = AppColors.chartAxis,
    );
    LabPaint.label(canvas, '障碍物', Offset(wallX + 4, baseY + 22),
        color: AppColors.textDim, size: 11, center: true);
    // 往返路径
    final midY = baseY - 46;
    LabPaint.arrow(canvas, Offset(sx + 16, midY), Offset(wallX - 6, midY),
        color: AppColors.info, width: 2);
    LabPaint.arrow(canvas, Offset(wallX - 6, midY + 16), Offset(sx + 16, midY + 16),
        color: AppColors.info.withValues(alpha: 0.7), width: 2);
    // 回声波纹
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(wallX + 2, baseY - 88 + 14), 10.0 + i * 7,
          Paint()
            ..color = AppColors.success.withValues(alpha: 0.5 - i * 0.12)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4);
    }
    LabPaint.readoutRow(canvas, [
      ('往返时间', '${Num.f(2 * _distance / _speed * 1000, digits: 0)} ms'),
      ('声速', '${Num.f(_speed, digits: 0)} m/s'),
    ], area: Rect.fromLTWH(size.width * 0.06, size.height * 0.78, size.width * 0.88, 44),
        accent: AppColors.info);
  }

  @override
  String get deviceLabel => '回声测距';
}

/// 种子的结构与萌发：初中生物「种子的结构」核心实验。
class SeedGerminationModel extends SimModel {
  /// 水分
  double _water = 60;

  /// 适宜温度
  double _temp = 25;

  /// 空气
  double _air = 50;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'water',
          label: '含水量',
          min: 0,
          max: 100,
          value: _water,
          unit: '%',
          step: 5,
        ),
        SimControl(
          key: 'temp',
          label: '温度',
          min: 0,
          max: 60,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
        SimControl(
          key: 'air',
          label: '空气供应',
          min: 0,
          max: 100,
          value: _air,
          unit: '%',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'water') _water = value;
    if (key == 'temp') _temp = value;
    if (key == 'air') _air = value;
  }

  /// 萌发速率：水分、温度、空气三者共同决定
  double get _rate {
    final w = _water < 20
        ? _water / 20 * 0.5
        : _water > 90
            ? (100 - _water) / 10 * 0.6
            : 1.0;
    final t = _temp < 15
        ? _temp / 15 * 0.5
        : _temp > 40
            ? (60 - _temp) / 20 * 0.7
            : 1.0;
    final a = _air / 100;
    return w * t * a * 100;
  }

  @override
  SimSnapshot get snapshot {
    final rate = _rate;
    return SimSnapshot(
      numbers: {
        'water': _water,
        'temp': _temp,
        'air': _air,
        'rate': rate,
        'days': rate > 0 ? 20 * 60 / math.max(rate, 1) : 0,
      },
      texts: {
        'formula': '种子萌发的外界条件：适量水分、充足空气、适宜温度',
        'conclusion': rate < 5
            ? '条件不适宜，种子不能萌发'
            : '萌发速率 ${Num.f(rate, digits: 0)}%，约 ${Num.f(20 * 60 / rate, digits: 1)} 天发芽',
        'law': '种子萌发是自身发育的过程，与胚的完整性有关，胚是种子的主要部分',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.42;
    final cy = size.height * 0.46;
    // 种皮
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 150, height: 100),
      Paint()
        ..color = AppColors.success.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // 胚（子叶 + 胚芽）
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 8, cy + 6), width: 82, height: 54),
      Paint()..color = AppColors.warning.withValues(alpha: 0.75),
    );
    canvas.drawCircle(Offset(cx + 26, cy - 18), 14,
        Paint()..color = AppColors.biology);
    LabPaint.label(canvas, '胚', Offset(cx + 26, cy - 18),
        color: AppColors.bg, size: 11, center: true);
    LabPaint.label(canvas, '种皮', Offset(cx - 52, cy + 26),
        color: AppColors.textDim, size: 11, center: true);
    // 萌发进度
    final rate = (_rate / 100).clamp(0.0, 1.0);
    final rootLen = 10 + rate * 70;
    LabPaint.line(canvas, Offset(cx, cy + 44), Offset(cx - rootLen * 0.4, cy + 44 + rootLen),
        color: AppColors.success, width: 3);
    if (rate > 0.35) {
      LabPaint.line(canvas, Offset(cx - rootLen * 0.4, cy + 44 + rootLen),
          Offset(cx - rootLen * 0.75, cy + 44 + rootLen * 0.72),
          color: AppColors.success, width: 2.4);
    }
    LabPaint.readoutRow(canvas, [
      ('含水量', '${Num.f(_water, digits: 0)}%'),
      ('温度', '${Num.f(_temp, digits: 0)} ℃'),
      ('空气', '${Num.f(_air, digits: 0)}%'),
    ], area: Rect.fromLTWH(size.width * 0.06, size.height * 0.8, size.width * 0.88, 44),
        accent: AppColors.biology);
  }

  @override
  String get deviceLabel => '种子的萌发';
}

/// 血液与血液循环：初中生物「人体内物质的运输」。
class BloodCirculationModel extends SimModel {
  /// 心率
  double _heartRate = 72;

  /// 每搏输出量
  double _stroke = 70;

  /// 血红蛋白浓度
  double _hemoglobin = 130;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'heartRate',
          label: '心率',
          min: 40,
          max: 180,
          value: _heartRate,
          unit: '次/分',
          step: 1,
        ),
        SimControl(
          key: 'stroke',
          label: '每搏输出量',
          min: 40,
          max: 120,
          value: _stroke,
          unit: 'mL',
          step: 1,
        ),
        SimControl(
          key: 'hemoglobin',
          label: '血红蛋白',
          min: 60,
          max: 200,
          value: _hemoglobin,
          unit: 'g/L',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'heartRate') _heartRate = value;
    if (key == 'stroke') _stroke = value;
    if (key == 'hemoglobin') _hemoglobin = value;
  }

  @override
  SimSnapshot get snapshot {
    final perMinute = _heartRate * _stroke;
    final perDay = perMinute * 60 * 24 / 1000;
    final carry = _hemoglobin * 1.34 * 0.25;
    return SimSnapshot(
      numbers: {
        'heartRate': _heartRate,
        'stroke': _stroke,
        'hemoglobin': _hemoglobin,
        'perMinute': perMinute,
        'perDay': perDay,
        'carry': carry,
      },
      texts: {
        'formula': '每分钟输出量 = 心率 × 每搏输出量',
        'conclusion': '每分钟泵血 ${Num.f(perMinute / 1000, digits: 2)} L，'
            '一天约 ${Num.f(perDay, digits: 0)} L，'
            '血红蛋白 ${Num.f(_hemoglobin, digits: 0)} g/L',
        'law': '血液由血浆、红细胞、白细胞和血小板组成，红细胞运输氧，'
            '血小板止血和加速凝血',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.44;
    // 心脏（左右两室）
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - 30, cy), width: 90, height: 110),
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = AppColors.danger.withValues(alpha: 0.75),
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + 30, cy), width: 90, height: 110),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = AppColors.info.withValues(alpha: 0.75),
    );
    LabPaint.label(canvas, '左心室', Offset(cx - 30, cy + 68),
        color: AppColors.danger, size: 11, center: true);
    LabPaint.label(canvas, '右心室', Offset(cx + 30, cy + 68),
        color: AppColors.info, size: 11, center: true);
    // 搏动
    final beat = 0.5 + 0.5 * math.sin(_heartRate / 12);
    LabPaint.label(canvas, '心率 ${Num.f(_heartRate, digits: 0)} 次/分',
        Offset(cx, cy - 74), color: AppColors.text, size: 13, center: true);
    // 红细胞
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + beat * 0.4;
      final r = 74 + 6 * beat;
      canvas.drawCircle(
        Offset(cx + math.cos(a) * r, cy + math.sin(a) * r * 0.8), 5,
        Paint()..color = AppColors.danger,
      );
    }
    LabPaint.readoutRow(canvas, [
      ('每分钟', '${Num.f(_heartRate * _stroke / 1000, digits: 2)} L'),
      ('每天', '${Num.f(_heartRate * _stroke * 60 * 24 / 1000, digits: 0)} L'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '血液与循环';
}

/// 生态系统的食物链：初中生物「生态系统」核心实验。
class FoodChainModel extends SimModel {
  /// 太阳能输入
  double _sun = 100;

  /// 链条长度
  int _length = 3;

  /// 干扰（捕食压力）
  double _disturb = 0;

  static const _levels = ['生产者', '初级消费者', '次级消费者', '三级消费者'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'sun',
          label: '太阳能输入',
          min: 20,
          max: 500,
          value: _sun,
          unit: 'kJ',
          step: 10,
        ),
        SimControl(
          key: 'length',
          label: '食物链长度',
          min: 2,
          max: 4,
          value: _length.toDouble(),
          divisions: 3,
          optionLabels: ['2 级', '3 级', '4 级'],
          step: 1,
        ),
        SimControl(
          key: 'disturb',
          label: '环境扰动',
          min: 0,
          max: 80,
          value: _disturb,
          unit: '%',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'sun') _sun = value;
    if (key == 'length') _length = value.round().clamp(2, 4);
    if (key == 'disturb') _disturb = value;
  }

  @override
  SimSnapshot get snapshot {
    final levels = <double>[];
    var e = _sun * (1 - _disturb / 100);
    for (var i = 0; i < _length; i++) {
      levels.add(e);
      e = e * 0.2;
    }
    final top = levels.last;
    return SimSnapshot(
      numbers: {
        'sun': _sun,
        'length': _length.toDouble(),
        'disturb': _disturb,
        'level1': levels[0],
        'level2': levels.length > 1 ? levels[1] : 0,
        'level3': levels.length > 2 ? levels[2] : 0,
        'top': top,
        'efficiency': _sun == 0 ? 0 : levels[0] / _sun * 100,
      },
      texts: {
        'formula': '能量沿食物链逐级递减，传递效率 10% ~ 20%',
        'conclusion': '链顶能量仅 ${Num.f(top, digits: 1)} kJ，'
            '是输入的 ${Num.f(_sun == 0 ? 0 : top / _sun * 100, digits: 2)}%',
        'law': '食物链中只有生产者和消费者，起点必须是生产者；'
            '一条食物链通常只有 4~5 个环节',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final n = _length;
    final w = size.width * 0.8 / n;
    final y = size.height * 0.44;
    final colors = [
      AppColors.biology,
      AppColors.warning,
      AppColors.info,
      AppColors.technology,
    ];
    for (var i = 0; i < n; i++) {
      final x = size.width * 0.1 + w * (i + 0.5);
      final e = _sun * math.pow(0.2, i).toDouble() * (1 - _disturb / 100);
      final r = 14 + 22 * (1 - i / n);
      canvas.drawCircle(Offset(x, y), r, Paint()..color = colors[i % 4]);
      LabPaint.label(canvas, _levels[i], Offset(x, y + r + 16),
          color: AppColors.textDim, size: 11, center: true);
      LabPaint.label(canvas, Num.f(e, digits: 1), Offset(x, y),
          color: AppColors.bg, size: 11, center: true, weight: FontWeight.w700);
      if (i > 0) {
        LabPaint.arrow(canvas, Offset(x - w + r - 2, y), Offset(x - r - 2, y),
            color: AppColors.textFaint, width: 1.6);
      }
    }
    // 太阳
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.16), 18,
        Paint()..color = AppColors.warning);
    LabPaint.label(canvas, '太阳能', Offset(size.width * 0.1, size.height * 0.16 + 32),
        color: AppColors.warning, size: 11, center: true);
    LabPaint.readoutRow(canvas, [
      ('输入', '${Num.f(_sun, digits: 0)} kJ'),
      ('链顶', '${Num.f(_sun * math.pow(0.2, n - 1).toDouble() * (1 - _disturb / 100), digits: 1)} kJ'),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.78, size.width * 0.84, 44),
        accent: AppColors.biology);
  }

  @override
  String get deviceLabel => '食物链与能量流动';
}

/// 化学反应的基本类型：初中化学「化学反应基本类型」。
class ReactionTypeModel extends SimModel {
  /// 选中的反应
  int _type = 0;

  /// 两种反应物的相对分子质量
  double _mrA = 24;

  static const _names = ['化合反应', '分解反应', '置换反应', '复分解反应'];

  /// 每个类型的方程式与特点
  static const _equations = [
    ('A + B → AB', '由两种或两种以上物质生成另一种物质，产物只有一种'),
    ('AB → A + B', '由一种反应物生成两种或两种以上其他物质'),
    ('A + BC → AC + B', '一种单质与一种化合物反应，生成另一种单质和另一种化合物'),
    ('AB + CD → AD + CB', '两种化合物互相交换成分，生成另外两种化合物'),
  ];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'type',
          label: '反应类型',
          min: 0,
          max: 3,
          value: _type.toDouble(),
          divisions: 4,
          optionLabels: _names,
          step: 1,
        ),
        SimControl(
          key: 'mrA',
          label: '相对分子质量',
          min: 2,
          max: 200,
          value: _mrA,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'type') _type = value.round().clamp(0, 3);
    if (key == 'mrA') _mrA = value;
  }

  @override
  SimSnapshot get snapshot {
    final eq = _equations[_type];
    return SimSnapshot(
      numbers: {
        'type': _type.toDouble(),
        'mrA': _mrA,
        'mrSum': _mrA * (_type == 0 ? 2 : 1),
        'consumed': _type == 1 ? _mrA : _mrA * 0.5,
      },
      texts: {
        'formula': eq.$1,
        'conclusion': '${_names[_type]}：${eq.$2}',
        'law': '基本反应类型有化合、分解、置换、复分解四种；'
            '氧化还原反应不属于基本反应类型',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cy = size.height * 0.42;
    // 反应物
    final reactant = Rect.fromLTWH(size.width * 0.1, cy - 44, 76, 76);
    final product = Rect.fromLTWH(size.width * 0.7, cy - 44, 76, 76);
    _box(canvas, reactant, '反应物', AppColors.info);
    _box(canvas, product, '生成物', AppColors.warning);
    // 箭头
    LabPaint.arrow(canvas, Offset(reactant.right + 10, cy),
        Offset(product.left - 10, cy), color: AppColors.text, width: 2.4);
    // 方程式
    LabPaint.label(canvas, _equations[_type].$1, Offset(size.width * 0.5, cy - 62),
        color: AppColors.primary, size: 15, center: true, weight: FontWeight.w700);
    // 类型名
    LabPaint.label(canvas, _names[_type], Offset(size.width * 0.5, cy + 74),
        color: AppColors.text, size: 14, center: true);
    LabPaint.readout(canvas, '特点', _equations[_type].$2,
        at: Offset(size.width * 0.08, size.height * 0.74),
        accent: AppColors.warning, width: size.width * 0.84, valueSize: 12);
  }

  void _box(Canvas canvas, Rect area, String text, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(8)),
      Paint()..color = color.withValues(alpha: 0.18),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(area, const Radius.circular(8)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    LabPaint.label(canvas, text, area.center, color: color, size: 13, center: true);
  }

  @override
  String get deviceLabel => '化学反应基本类型';
}

/// 人体的三道防线：初中生物「免疫与健康」。
class ImmunityModel extends SimModel {
  /// 病原体侵入量
  double _pathogen = 20;

  /// 疫苗接种（产生抗体）
  double _vaccine = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'pathogen',
          label: '病原体数量',
          min: 0,
          max: 100,
          value: _pathogen,
          unit: '个',
          step: 5,
        ),
        SimControl(
          key: 'vaccine',
          label: '抗体水平',
          min: 0,
          max: 100,
          value: _vaccine,
          unit: '%',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'pathogen') _pathogen = value;
    if (key == 'vaccine') _vaccine = value;
  }

  /// 各道防线的清除量
  double get _first => _pathogen * 0.3;
  double get _second => _first * 0.5;
  double get _third => _second * (1 - _vaccine / 100);

  /// 体内残留的病原体
  double get _remain => _pathogen - (_first - _second) - (_second - _third);

  @override
  SimSnapshot get snapshot {
    final first = _first;
    final second = _second;
    final third = _third;
    final remain = _remain;
    return SimSnapshot(
      numbers: {
        'pathogen': _pathogen,
        'vaccine': _vaccine,
        'first': first,
        'second': second,
        'third': third,
        'remain': remain,
        'rate': _pathogen == 0 ? 0 : (1 - remain / _pathogen) * 100,
      },
      texts: {
        'formula': '三道防线：皮肤黏膜 → 体液杀菌物质 → 免疫细胞与抗体',
        'conclusion': '清除率 ${Num.f(_pathogen == 0 ? 0 : (1 - remain / _pathogen) * 100, digits: 0)}%，'
            '体内残留 ${Num.f(remain, digits: 1)} 个病原体',
        'law': '第三道防线具有特异性，只对特定抗原起作用，接种疫苗可预防传染病',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    // 三层同心屏障
    final radii = [size.height * 0.34, size.height * 0.24, size.height * 0.14];
    final colors = [AppColors.warning, AppColors.info, AppColors.danger];
    final names = ['皮肤和黏膜', '体液杀菌物质', '抗体和免疫细胞'];
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(cx, size.height * 0.42), radii[i],
          Paint()
            ..color = colors[i].withValues(alpha: 0.16)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(Offset(cx, size.height * 0.42), radii[i],
          Paint()
            ..color = colors[i]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
    // 侵入的病原体
    for (var i = 0; i < 10; i++) {
      final a = i * 0.9;
      final r = size.height * 0.3 + (i % 3) * 12;
      canvas.drawCircle(
        Offset(cx + math.cos(a) * r * 1.5, size.height * 0.42 + math.sin(a) * r),
        4,
        Paint()..color = AppColors.textFaint,
      );
    }
    for (var i = 0; i < 3; i++) {
      LabPaint.label(canvas, names[i],
          Offset(size.width * 0.2 + i * size.width * 0.3, size.height * 0.86),
          color: colors[i], size: 11, center: true);
    }
    LabPaint.readoutRow(canvas, [
      ('清除率', '${Num.f(_pathogen == 0 ? 0 : (1 - _remain / _pathogen) * 100, digits: 0)}%'),
      ('残留', Num.f(_remain, digits: 1)),
    ], area: Rect.fromLTWH(size.width * 0.08, size.height * 0.68, size.width * 0.84, 44),
        accent: AppColors.danger);
  }

  @override
  String get deviceLabel => '人体的三道防线';
}
