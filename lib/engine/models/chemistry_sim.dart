import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/sim_base.dart';
import '../lab_paint.dart';
import '../numeric.dart';

/// 天平称量
class BalanceModel extends SimModel {
  /// 左盘：待称的药品
  double _massLeft = 0;
  /// 右盘：砝码
  double _massRight = 0;
  /// 游码示数
  double _rider = 0;
  /// 平衡螺母的补偿量：未调节时横梁不平衡
  double _nut = 0.8;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'left',
          label: '左盘药品质量',
          min: 0,
          max: 100,
          value: _massLeft,
          unit: 'g',
          step: 0.1,
        ),
        SimControl(
          key: 'right',
          label: '右盘砝码质量',
          min: 0,
          max: 100,
          value: _massRight,
          unit: 'g',
          step: 0.1,
        ),
        SimControl(
          key: 'rider',
          label: '游码示数',
          min: 0,
          max: 5,
          value: _rider,
          unit: 'g',
          step: 0.1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'left':
        _massLeft = value;
      case 'right':
        _massRight = value;
      case 'rider':
        _rider = value;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '调节平衡螺母',
          icon: Icons.tune_rounded,
          primary: true,
          run: () => _nut = 0,
        ),
        SimAction(
          label: '去皮',
          icon: Icons.backspace_outlined,
          run: () {
            _massLeft = 0;
            _massRight = 0;
            _rider = 0;
            _nut = 0;
          },
        ),
      ];

  /// 左右两边的质量差：正数表示左盘下沉
  double get _diff => _massLeft - _massRight - _rider - _nut;

  @override
  SimSnapshot get snapshot {
    final diff = _diff;
    final balanced = diff.abs() < 0.05;
    return SimSnapshot(
      numbers: {
        'left': _massLeft,
        'right': _massRight,
        'rider': _rider,
        'diff': diff,
        'mass': _massRight + _rider,
      },
      texts: {
        'formula': 'm左 = m右 + m游码',
        'conclusion': balanced
            ? '天平已平衡，测得质量为 ${Num.f(_massRight + _rider, digits: 1)} g'
            : (diff > 0 ? '左盘下沉，请加砝码或移动游码' : '右盘下沉，请调节螺母使其水平'),
        'law': '使用天平时必须先调平：把游码移到标尺零刻度，调节平衡螺母使横梁水平',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final beamY = size.height * 0.34;
    final tilt = (_diff / 20).clamp(-0.12, 0.12);
    final halfW = size.width * 0.34;
    final d = Offset(halfW * math.sin(tilt), halfW * math.cos(tilt));
    final l = Offset(cx - d.dx, beamY - d.dy);
    final r = Offset(cx + d.dx, beamY + d.dy);
    // 横梁
    LabPaint.line(canvas, l, r, color: AppColors.textDim, width: 4);
    // 指针
    LabPaint.line(canvas, Offset(cx, beamY), Offset(cx + tilt * 120, beamY + 42),
        color: AppColors.warning, width: 2);
    // 支柱
    LabPaint.line(canvas, Offset(cx, beamY + 6), Offset(cx, size.height * 0.78),
        color: AppColors.chartAxis, width: 5);
    LabPaint.line(canvas, Offset(cx - 30, size.height * 0.78),
        Offset(cx + 30, size.height * 0.78), color: AppColors.chartAxis, width: 4);
    // 托盘
    for (final p in [l, r]) {
      LabPaint.line(canvas, Offset(p.dx, p.dy), Offset(p.dx, p.dy + 16),
          color: AppColors.chartAxis, width: 1.4);
      LabPaint.line(canvas, Offset(p.dx - 34, p.dy + 16), Offset(p.dx + 34, p.dy + 16),
          color: AppColors.chartAxis, width: 3);
      LabPaint.label(canvas, '${Num.f(p.dx == l.dx ? _massLeft : _massRight, digits: 1)} g',
          Offset(p.dx, p.dy + 30), color: AppColors.textDim, size: 11, center: true);
    }
    // 游码标尺
    final rulerRect = Rect.fromLTWH(cx - halfW * 0.6, beamY - 14, halfW * 1.2, 10);
    LabPaint.ruler(canvas, rulerRect, divisions: 10, color: AppColors.chartAxis);
    final riderX = rulerRect.left + rulerRect.width * (_rider / 5);
    LabPaint.rect(canvas, Rect.fromLTWH(riderX - 4, beamY - 18, 8, 14),
        Paint()..color = AppColors.info);
    LabPaint.label(canvas, '游码', Offset(riderX, beamY - 24),
        color: AppColors.info, size: 10, center: true);
    LabPaint.readout(canvas, '左盘', '${Num.f(_massLeft, digits: 1)} g',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.warning);
    LabPaint.readout(canvas, '右盘 + 游码', '${Num.f(_massRight + _rider, digits: 1)} g',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.info);
  }

  @override
  String get deviceLabel => '托盘天平';
}

/// 溶液配制：质量分数
class SolutionModel extends SimModel {
  double _solute = 50;
  double _water = 200;
  bool _stirred = false;
  double _stirProgress = 0;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'solute',
          label: '溶质质量 m₁',
          min: 5,
          max: 200,
          value: _solute,
          unit: 'g',
          step: 5,
        ),
        SimControl(
          key: 'water',
          label: '水质量 m₂',
          min: 20,
          max: 400,
          value: _water,
          unit: 'g',
          step: 10,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'solute':
        _solute = value;
        _stirred = false;
        _stirProgress = 0;
      case 'water':
        _water = value;
        _stirred = false;
        _stirProgress = 0;
    }
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: '搅拌',
          icon: Icons.rotate_right_rounded,
          primary: true,
          run: () => _stirred = true,
        ),
      ];

  @override
  void step(double dt) {
    if (_stirred && _stirProgress < 1) {
      _stirProgress = math.min(1.0, _stirProgress + dt * 0.8);
    }
  }

  @override
  SimSnapshot get snapshot {
    final total = _solute + _water;
    final w = _solute / total;
    return SimSnapshot(
      numbers: {
        'solute': _solute,
        'water': _water,
        'total': total,
        'fraction': w * 100,
      },
      texts: {
        'formula': '溶质质量分数 = m(溶质) / m(溶液) × 100%',
        'state': _stirProgress >= 1 ? '已完全溶解' : '溶解中',
        'conclusion': _stirProgress >= 1
            ? '配制完成，溶液的溶质质量分数为 ${Num.f(w * 100, digits: 1)}%'
            : '尚未完全溶解，请搅拌',
        'law': '溶液质量 = 溶质质量 + 溶剂质量；注意分母是溶液质量而不是溶剂质量',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final beaker = Rect.fromLTWH(
        size.width * 0.32, size.height * 0.22, size.width * 0.26, size.height * 0.46);
    LabPaint.beaker(canvas, beaker, fillRatio: 0.55, liquid: AppColors.chemistry);
    // 未溶解的固体颗粒（限制在液体区域内）
    if (_stirProgress < 1) {
      final n = (14 * (1 - _stirProgress)).round();
      final liquidTop = beaker.bottom - beaker.height * 0.55;
      final liquidBottom = beaker.bottom - 6;
      for (var i = 0; i < n; i++) {
        final ang = i * 2.399;
        final rr = 0.3 + (i % 4) * 0.13;
        final x = beaker.center.dx + math.cos(ang) * beaker.width * rr * 0.55;
        final y = liquidBottom - math.sin(ang).abs() * (liquidBottom - liquidTop) * 0.8;
        LabPaint.circle(canvas, Offset(x, y), 3.2,
            color: AppColors.textFaint, fill: true);
      }
    }
    LabPaint.label(canvas, '烧杯（${Num.f(_water, digits: 0)} g 水 + ${Num.f(_solute, digits: 0)} g 溶质）',
        beaker.center + const Offset(0, 40), color: AppColors.textDim, size: 11, center: true);
    // 搅拌棒
    if (_stirProgress > 0) {
      final sx = beaker.center.dx + math.sin(_stirProgress * 12) * 16;
      LabPaint.line(canvas, Offset(sx, beaker.top - 26), Offset(sx, beaker.bottom - 10),
          color: AppColors.textDim, width: 3);
    }
    LabPaint.readout(canvas, '溶液质量', '${Num.f(_solute + _water, digits: 0)} g',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.info);
    LabPaint.readout(canvas, '质量分数',
        '${Num.f(_solute / (_solute + _water) * 100, digits: 1)} %',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.chemistry);
    LabPaint.readout(canvas, '状态',
        _stirProgress >= 1 ? '已完全溶解' : '溶解中',
        at: Offset(size.width * 0.03, size.height * 0.38), accent: AppColors.success);
  }

  @override
  String get deviceLabel => '溶液配制';
}

/// 金属与酸反应
class ReactionModel extends SimModel {
  int _metal = 0;
  double _acid = 20;
  double _rate = 0;
  double _total = 0;
  double _h2 = 0;

  static const _metals = ['锌', '镁', '铁', '铜'];
  static const _reactivity = [3.2, 4.0, 0.4, 0.0];

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'metal',
          label: '金属种类',
          min: 0,
          max: 3,
          value: 0,
          divisions: 4,
          optionLabels: _metals,
          step: 1,
        ),
        SimControl(
          key: 'acid',
          label: '稀盐酸质量',
          min: 10,
          max: 100,
          value: _acid,
          unit: 'g',
          step: 5,
        ),
      ];

  @override
  void setParam(String key, double value) {
    switch (key) {
      case 'metal':
        _metal = value.round();
        _reset();
      case 'acid':
        _acid = value;
        _reset();
    }
  }

  void _reset() {
    _rate = 0;
    _total = 0;
    _h2 = 0;
  }

  @override
  void step(double dt) {
    final h = math.min(dt, 0.05);
    final rate = _instantRate;
    if (rate <= 0) return;
    _rate = rate;
    final d = math.min(rate * h, _acid - _total);
    _total += d;
    // Zn/Mg/Fe 各 1 mol 产生 1 mol H2（按 65/24/56 g 对应）
    const molPerGram = [0.0154, 0.0417, 0.0179, 0.0];
    _h2 += d * molPerGram[_metal] * 22.4;
  }

  /// 瞬时反应速率：随盐酸浓度降低而减慢
  double get _instantRate {
    final k = _reactivity[_metal];
    if (k <= 0) return 0;
    final conc = math.max(0.0, 1 - _total / _acid);
    return k * conc;
  }

  @override
  SimSnapshot get snapshot {
    return SimSnapshot(
      numbers: {
        'rate': _instantRate,
        'reacted': _total,
        'h2': _h2,
        'acid': _acid,
        'metal': _metal.toDouble(),
      },
      texts: {
        'formula': 'Zn + 2HCl = ZnCl₂ + H₂↑',
        'conclusion': _reactivity[_metal] <= 0
            ? '铜排在氢后面，不能与稀盐酸反应'
            : '${_metals[_metal]}与稀盐酸反应，'
                '${_metals[_metal] == '镁' ? '反应最剧烈' : (_metals[_metal] == '锌' ? '反应较剧烈' : '反应较缓慢')}',
        'law': '金属活动性顺序：K Ca Na Mg Al Zn Fe Sn Pb (H) Cu Hg Ag Pt Au；排在氢前面的金属能置换出稀酸里的氢',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final beaker = Rect.fromLTWH(
        size.width * 0.32, size.height * 0.24, size.width * 0.26, size.height * 0.44);
    LabPaint.beaker(canvas, beaker, fillRatio: 0.5, liquid: AppColors.info);
    // 金属片
    for (var i = 0; i < 3; i++) {
      LabPaint.rect(
          canvas,
          Rect.fromLTWH(
              beaker.left + 20 + i * 17, beaker.bottom - 26 - i * 6, 15, 9),
          Paint()..color = const Color(0xFF9AAAC0));
    }
    LabPaint.label(canvas, _metals[_metal], Offset(beaker.left + 38, beaker.bottom - 44),
        color: AppColors.text, size: 11, center: true);
    // 气泡
    final n = (_rate * 8).round().clamp(0, 12);
    for (var i = 0; i < n; i++) {
      final ph = (i * 37 % 100) / 100;
      final t = (_simT * 0.8 + ph) % 1.0;
      final p = Offset(
        beaker.left + 24 + (i * 23 % 100) / 100 * (beaker.width - 48),
        beaker.bottom - 20 - t * (beaker.height - 50),
      );
      LabPaint.circle(canvas, p, 2.6, color: AppColors.text.withValues(alpha: 0.7));
    }
    LabPaint.label(canvas, '${_metals[_metal]} + 稀盐酸', beaker.center + const Offset(0, 38),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '生成氢气 H₂', '${Num.f(_h2, digits: 3)} L',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.success);
    LabPaint.readout(canvas, '反应速率', '${Num.f(_rate, digits: 2)} g/s',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.chemistry);
    LabPaint.readout(canvas, '活动性', _reactivity[_metal] > 0 ? '在氢前' : '在氢后',
        at: Offset(size.width * 0.03, size.height * 0.38),
        accent: _reactivity[_metal] > 0 ? AppColors.success : AppColors.danger);
  }

  double _simT = 0;

  @override
  void stepTime(double dt) {
    _simT += dt;
  }

  @override
  String get deviceLabel => '金属与酸反应';
}

/// 气体体积与压强
class GasModel extends SimModel {
  double _v = 2;
  double _t = 27;
  final double _p = 101.3;
  bool _sealed = true;

  @override
  List<SimControl> get controls => [
        SimControl(
          key: 'v',
          label: '气体体积 V',
          min: 0.5,
          max: 6,
          value: _v,
          unit: 'L',
          step: 0.1,
        ),
        SimControl(
          key: 't',
          label: '温度 T',
          min: -30,
          max: 120,
          value: _t,
          unit: '°C',
          step: 1,
        ),
      ];

  @override
  void setParam(String key, double value) {
    if (key == 'v') _v = value;
    if (key == 't') _t = value;
  }

  @override
  List<SimAction> get actions => [
        SimAction(
          label: _sealed ? '打开活塞' : '关闭活塞',
          icon: Icons.lock_open_rounded,
          primary: true,
          run: () => _sealed = !_sealed,
        ),
      ];

  @override
  SimSnapshot get snapshot {
    final tk = _t + 273.15;
    return SimSnapshot(
      numbers: {'v': _v, 't': _t, 'p': _p, 'k': tk},
      texts: {
        'formula': 'pV/T = C（一定质量的气体，温度与体积满足查理定律）',
        'conclusion': _sealed
            ? '密闭气体，温度升高时压强增大、体积增大'
            : '活塞打开，气体与大气相通，压强等于大气压',
        'law': '一定质量的气体，体积与压强成反比，与热力学温度成正比',
      },
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    LabPaint.panel(canvas, size);
    final cx = size.width * 0.5;
    final cy = size.height * 0.45;
    final r = size.height * 0.26;
    LabPaint.circle(canvas, Offset(cx, cy), r, color: AppColors.chartAxis, width: 2);
    LabPaint.circle(canvas, Offset(cx, cy), r * 0.55, color: AppColors.info.withValues(alpha: 0.2));
    // 活塞
    final py = cy - r * 0.3;
    LabPaint.line(canvas, Offset(cx - r * 0.7, py), Offset(cx + r * 0.7, py),
        color: AppColors.warning, width: 4);
    // 分子
    for (var i = 0; i < 14; i++) {
      final ang = i * 2.399;
      final rr = 0.25 + (i % 5) * 0.13;
      final p = Offset(cx + math.cos(ang) * r * rr, cy + math.sin(ang) * r * rr);
      LabPaint.circle(canvas, p, 3.4, color: AppColors.chemistry);
    }
    LabPaint.label(canvas, '密闭气缸', Offset(cx, cy + r + 18),
        color: AppColors.textDim, size: 12, center: true);
    LabPaint.readout(canvas, '体积 V', '${Num.f(_v, digits: 1)} L',
        at: Offset(size.width * 0.03, size.height * 0.06), accent: AppColors.info);
    LabPaint.readout(canvas, '温度 T', '${Num.f(_t, digits: 0)} °C',
        at: Offset(size.width * 0.03, size.height * 0.22), accent: AppColors.warning);
    LabPaint.readout(canvas, '压强 p', '${Num.f(_p, digits: 1)} kPa',
        at: Offset(size.width * 0.03, size.height * 0.38), accent: AppColors.primary);
  }

  @override
  String get deviceLabel => '气体状态';
}
