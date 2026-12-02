import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 显微镜观察
class MicroscopeModel extends SimModel {
  int _eyepiece = 1;
  int _objective = 1;

  static const _slides = ['人口腔上皮细胞', '洋葱鳞片叶表皮', '人血涂片', '水绵叶绿体'];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'e',
          label: '目镜',
          min: 0,
          max: 2,
          value: 1,
          divisions: 3,
          optionLabels: const ['5×', '10×', '15×'],
          step: 1,
        ),
        SimControl(
          key: 'o',
          label: '物镜',
          min: 0,
          max: 3,
          value: 1,
          divisions: 4,
          optionLabels: const ['4×', '10×', '40×', '100×'],
          step: 1,
        ),
        SimControl(
          key: 's',
          label: '观察标本',
          min: 0,
          max: 3,
          value: 0,
          divisions: 4,
          optionLabels: _slides,
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'e':
        _eyepiece = value.round().clamp(0, 2);
      case 'o':
        _objective = value.round().clamp(0, 3);
      case 's':
        _slideIndex = value.round().clamp(0, 3);
    }
  }

  int _slideIndex = 0;

  int get total => [5, 10, 15][_eyepiece] * [4, 10, 40, 100][_objective];

  @override
  SimSnapshot get snapshot => SimSnapshot(
        numbers: {
          'total': total.toDouble(),
          'field': (180 / total).toDouble(),
          'cells': (8 * total / 400).toDouble(),
          'e': _eyepiece.toDouble(),
          'o': _objective.toDouble(),
          's': _slideIndex.toDouble(),
        },
        texts: {
          'slide': _slides[_slideIndex],
          'direction': '显微镜下像是倒立的放大像（上下左右都颠倒）',
          'law': '放大倍数 = 目镜倍数 × 物镜倍数；放大倍数越大，视野越小，看到的细胞数越少',
        },
      );

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final top = size.height * 0.12;
    final bottom = size.height * 0.44;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(cx - 26, top, cx + 26, bottom),
          const Radius.circular(6)),
      Paint()..color = AppColors.bgPanel,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(cx - 26, top, cx + 26, bottom),
          const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.chartAxis,
    );
    canvas.drawRect(Rect.fromLTRB(cx - 30, top - 12, cx + 30, top + 4),
        Paint()..color = AppColors.textDim);
    LabPaint.label(canvas, '目镜 ${[5, 10, 15][_eyepiece]}×', Offset(cx, top - 16),
        color: AppColors.text, size: 12, center: true);
    for (int idx = 0; idx < 4; idx++) {
      final obj = [4, 10, 40, 100][idx];
      final ox = cx - 48 + idx * 32.0;
      final isSel = obj == [4, 10, 40, 100][_objective];
      final barrelH = isSel ? 30.0 : 20.0;
      canvas.drawRect(
        Rect.fromLTRB(ox - 8, bottom, ox + 8, bottom + barrelH),
        Paint()..color = isSel ? AppColors.primary : AppColors.chartAxis,
      );
      LabPaint.label(canvas, '$obj×', Offset(ox, bottom + barrelH + 12),
          color: isSel ? AppColors.primary : AppColors.textFaint,
          size: 10,
          center: true);
    }
    final vY = size.height * 0.72;
    final r = size.height * 0.2;
    canvas.drawCircle(Offset(cx, vY), r, Paint()..color = AppColors.bgElevated);
    canvas.drawCircle(
      Offset(cx, vY),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.chartAxis,
    );
    final cellCount = math.max(2, (8 * total / 400).round());
    for (int i = 0; i < cellCount; i++) {
      final ang = i * 2.399 + _slideIndex;
      final rr = r * 0.72 * math.sqrt((i + 1) / cellCount);
      final p = Offset(cx + math.cos(ang) * rr, vY + math.sin(ang) * rr);
      canvas.drawCircle(p, 6, Paint()..color = AppColors.biology.withValues(alpha: 0.85));
    }
    LabPaint.label(canvas, '${_slides[_slideIndex]} 视野', Offset(cx, vY + r + 12),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '总放大倍数', '$total ×',
        at: Offset(size.width * 0.06, size.height * 0.12), accent: AppColors.primary);
    LabPaint.readout(canvas, '视野直径', '${Num.f(180 / total, digits: 2)} mm',
        at: Offset(size.width * 0.06, size.height * 0.28), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '显微镜';
}

/// 植物光合作用与呼吸作用
class PhotosynthesisModel extends SimModel {
  double _light = 0.8;
  double _co2 = 400;
  double _temp = 25;
  double _oxygen = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'light',
          label: '光照强度',
          min: 0,
          max: 1,
          value: _light,
          unit: '%',
          step: 0.05,
        ),
        SimControl(
          key: 'co2',
          label: 'CO₂ 浓度',
          min: 100,
          max: 1000,
          value: _co2,
          unit: 'ppm',
          step: 10,
        ),
        SimControl(
          key: 'temp',
          label: '温度',
          min: 5,
          max: 45,
          value: _temp,
          unit: '°C',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'light':
        _light = value;
      case 'co2':
        _co2 = value;
      case 'temp':
        _temp = value;
    }
  }

  @override
  void step(double dt) {
    _oxygen += (netRate() * dt / 100);
  }

  double netRate() {
    // 光合速率：受光强、CO₂ 浓度、温度限制
    final lightFactor = _light;
    final co2Factor = (_co2 / 400).clamp(0.2, 2.0);
    final tempFactor = _temp < 5
        ? 0.1
        : _temp > 40
            ? math.max(0.2, 1 - (_temp - 40) * 0.08)
            : 1.0;
    final photo = 10 * lightFactor * co2Factor * tempFactor;
    // 呼吸速率：随温度升高
    final resp = 1.5 + (_temp - 20) * 0.12;
    return photo - resp;
  }

  @override
  SimSnapshot get snapshot {
    final net = netRate();
    return SimSnapshot(
      numbers: {
        'net': net,
        'oxygen': _oxygen,
        'light': _light,
        'co2': _co2,
        'temp': _temp,
      },
      texts: {
        'formula': '光合作用：6CO2 + 6H2O →(光照、叶绿体) C6H12O6 + 6O2',
        'conclusion': net > 0
            ? '当前条件下光合作用强于呼吸作用，氧气不断积累'
            : (net < 0
                ? '当前条件下呼吸作用强于光合作用，氧气减少'
                : '光合作用与呼吸作用强度相等'),
        'law': '光是光合作用的必要条件；适当提高温度和 CO₂ 浓度能提高光合作用强度',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final baseY = size.height * 0.78;
    // 土壤
    LabPaint.line(canvas, Offset(0, baseY), Offset(size.width, baseY),
        color: AppColors.chartAxis, width: 3);
    // 茎
    LabPaint.line(canvas, Offset(cx, baseY), Offset(cx, baseY - size.height * 0.34),
        color: AppColors.biology, width: 5);
    // 叶
    final leafY = baseY - size.height * 0.3;
    for (final dir in [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(cx, leafY)
        ..quadraticBezierTo(cx + dir * 60, leafY - 34, cx + dir * 92, leafY + 4)
        ..quadraticBezierTo(cx + dir * 60, leafY + 26, cx, leafY);
      canvas.drawPath(p, Paint()..color = AppColors.biology.withValues(alpha: 0.75));
    }
    // 阳光
    final sunN = (_light * 8).round();
    for (var i = 0; i < sunN; i++) {
      final x = size.width * 0.16 + i * (size.width * 0.68 / 8);
      LabPaint.arrow(canvas, Offset(x, size.height * 0.04), Offset(x, leafY - 26),
          color: AppColors.warning, width: 1.6);
    }
    // 气体交换
    LabPaint.arrow(canvas, Offset(cx - 40, baseY - 6), Offset(cx - 40, baseY + 26),
        color: AppColors.info, width: 2);
    LabPaint.label(canvas, 'CO₂', Offset(cx - 40, baseY + 36),
        color: AppColors.info, size: 11, center: true);
    LabPaint.arrow(canvas, Offset(cx + 40, baseY + 26), Offset(cx + 40, baseY - 6),
        color: AppColors.success, width: 2);
    LabPaint.label(canvas, 'O₂', Offset(cx + 40, baseY + 36),
        color: AppColors.success, size: 11, center: true);
    LabPaint.readout(canvas, '净光合速率', Num.f(netRate(), digits: 2),
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.biology);
    LabPaint.readout(canvas, '氧气积累', Num.f(_oxygen, digits: 2),
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.success);
  }

  @override
  String get deviceLabel => '光合作用';
}

/// 遗传与性状分离
class GeneticsModel extends SimModel {
  int _gen = 0;
  int _aa = 1;
  int _aA = 1;
  int _aa2 = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'gen',
          label: '杂交世代',
          min: 0,
          max: 2,
          value: 0,
          divisions: 3,
          optionLabels: const ['P', 'F₁', 'F₂'],
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'gen') {
      _gen = value.round();
      _update();
    }
  }

  void _update() {
    switch (_gen) {
      case 0:
        _aa = 1;
        _aA = 1;
        _aa2 = 0;
      case 1:
        _aa = 0;
        _aA = 1;
        _aa2 = 0;
      case 2:
        _aa = 1;
        _aA = 2;
        _aa2 = 1;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '随机抽取后代',
          icon: Icons.casino_rounded,
          primary: true,
          run: () {
            _gen = (_gen + 1) % 3;
            _update();
          },
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final total = _aa + _aA + _aa2;
    final dominant = ((_aa + _aA) / total * 100).toDouble();
    return SimSnapshot(
      numbers: {
        'aa': _aa.toDouble(),
        'Aa': _aA.toDouble(),
        'aa2': _aa2.toDouble(),
        'dominant': dominant,
        'gen': _gen.toDouble(),
      },
      texts: {
        'formula': 'Aa × Aa → AA : Aa : aa = 1 : 2 : 1',
        'conclusion': 'F₂ 代中显性性状与隐性性状的比接近 3 : 1',
        'law': '在完整显性遗传中，杂合子自交后分离比为 3 : 1，基因型比为 1 : 2 : 1',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final total = _aa + _aA + _aa2;
    final barH = size.height * 0.28;
    final baseY = size.height * 0.62;
    final w = size.width * 0.7;
    final x0 = size.width * 0.15;
    var x = x0;
    final segs = [
      (_aa.toDouble(), AppColors.biology, 'AA'),
      (_aA.toDouble(), AppColors.warning, 'Aa'),
      (_aa2.toDouble(), AppColors.info, 'aa'),
    ];
    for (final s in segs) {
      final sw = w * (s.$1 / total);
      canvas.drawRect(Rect.fromLTWH(x, baseY - barH, sw, barH), Paint()..color = s.$2);
      LabPaint.label(canvas, s.$3, Offset(x + sw / 2, baseY - barH / 2),
          color: AppColors.bg, size: 13, center: true, weight: FontWeight.w600);
      LabPaint.label(canvas, s.$1.toInt().toString(), Offset(x + sw / 2, baseY - barH - 12),
          color: s.$2, size: 12, center: true);
      x += sw;
    }
    LabPaint.label(canvas, ['P 代：AA × Aa', 'F₁ 代：全是 Aa', 'F₂ 代：出现性状分离'][_gen],
        Offset(size.width * 0.5, baseY + 24), color: AppColors.textDim, size: 13, center: true);
    // 亲本图
    final py = size.height * 0.26;
    final cx = size.width * 0.5;
    LabPaint.circle(canvas, Offset(cx - 70, py), 26,
        color: _gen == 0 ? AppColors.biology : AppColors.textFaint);
    LabPaint.circle(canvas, Offset(cx + 70, py), 26,
        color: _gen == 0 ? AppColors.warning : AppColors.textFaint);
    LabPaint.label(canvas, ['AA', 'Aa', 'Aa'][_gen], Offset(cx - 70, py),
        color: AppColors.bg, size: 14, center: true, weight: FontWeight.w600);
    LabPaint.label(canvas, ['Aa', 'Aa', 'Aa'][_gen], Offset(cx + 70, py),
        color: AppColors.bg, size: 14, center: true, weight: FontWeight.w600);
    LabPaint.readout(canvas, '显性性状占比', '${Num.f((_aa + _aA) / total * 100, digits: 1)} %',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.biology);
  }

  @override
  String get deviceLabel => '性状分离';
}

/// 生态系统能量流动
class EcosystemModel extends SimModel {
  double _sun = 100;
  double _producer = 10;
  double _herbivore = 2;
  double _carnivore = 0.4;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'sun',
          label: '太阳能输入',
          min: 20,
          max: 200,
          value: _sun,
          unit: 'kJ',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'sun') _sun = value;
  }

  @override
  void step(double dt) {
    _producer += (_sun * 0.1 - _producer * 0.08) * dt;
    _herbivore += (_producer * 0.1 - _herbivore * 0.2) * dt;
    _carnivore += (_herbivore * 0.15 - _carnivore * 0.2) * dt;
    _producer = _producer.clamp(0, 999);
    _herbivore = _herbivore.clamp(0, 999);
    _carnivore = _carnivore.clamp(0, 999);
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'sun': _sun,
        'producer': _producer,
        'herbivore': _herbivore,
        'carnivore': _carnivore,
        'efficiency': (_carnivore / _sun * 100),
      },
      texts: {
        'formula': '能量传递效率 = 下一营养级同化量 / 上一营养级同化量 × 100%',
        'conclusion': '能量沿食物链逐级递减，传递效率一般介于 10% ~ 20%',
        'law': '生态系统中的能量流动是单向的、逐级递减的',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final levels = [
      ('太阳能', _sun, AppColors.warning, 0.10),
      ('生产者', _producer, AppColors.biology, 0.24),
      ('初级消费者', _herbivore, AppColors.info, 0.40),
      ('次级消费者', _carnivore, AppColors.technology, 0.56),
    ];
    for (var i = 0; i < levels.length; i++) {
      final (name, val, color, yRatio) = levels[i];
      final y = size.height * yRatio;
      final w = size.width * 0.5 * (val / (_sun <= 0 ? 1 : _sun)).clamp(0.04, 1.0);
      final x = size.width * 0.2;
      canvas.drawRect(Rect.fromLTWH(x, y, w, size.height * 0.09),
          Paint()..color = color.withValues(alpha: 0.75));
      LabPaint.label(canvas, name, Offset(x - 8, y + size.height * 0.045),
          color: AppColors.textDim, size: 11, right: true);
      LabPaint.label(canvas, Num.f(val, digits: 1), Offset(x + w + 8, y + size.height * 0.045),
          color: color, size: 12, left: true);
      if (i < levels.length - 1) {
        LabPaint.arrow(canvas, Offset(x + w * 0.5, y + size.height * 0.09),
            Offset(x + w * 0.5, y + size.height * 0.14), color: AppColors.chartAxis);
      }
    }
    LabPaint.readout(canvas, '总能量', '${Num.f(_sun, digits: 0)} kJ',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.warning);
    LabPaint.readout(canvas, '最高营养级效率',
        '${Num.f(_carnivore / (_sun == 0 ? 1 : _sun) * 100, digits: 2)} %',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.technology);
  }

  @override
  String get deviceLabel => '能量流动';
}
