import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';

/// 步骤可达性测试：为每个实验预设一段「用户操作序列」，
/// 按顺序执行后，每一步的完成条件都必须为真。
///
/// 这样可以保证学生真的能把每一步做完，不会出现卡死的步骤。
void main() {
  group('实验步骤可达性', () {
    for (final exp in Catalog.experiments) {
      test('${exp.id} 的每一步都能被完成', () {
        final script = _scripts[exp.id];
        if (script == null) return; // 未预设序列的实验跳过
        final factory = exp.modelFactory;
        expect(factory, isNotNull, reason: '${exp.id} 缺少仿真装置');

        final model = factory!() as dynamic;
        for (var i = 0; i < exp.steps.length; i++) {
          final step = exp.steps[i];
          final ops = script[i];
          for (final op in ops) {
            if (op is ParamOp) {
              model.setParam(op.key, op.value);
            } else if (op is ActionOp) {
              final actions = model.actions as List;
              final action =
                  actions.firstWhere((a) => a.label == op.label);
              action.run();
            } else if (op is TicksOp) {
              for (var t = 0; t < op.count; t++) {
                model.step(0.02);
                model.stepTime(0.02);
              }
            }
          }
          final ok = step.done?.call(model.snapshot) ?? false;
          expect(ok, isTrue,
              reason: '${exp.id} 第 ${i + 1} 步「${step.title}」无法完成');
        }
      });
    }
  });
}

/// 参数设置操作
class ParamOp {
  const ParamOp(this.key, this.value);
  final String key;
  final double value;
}

/// 点击按钮操作
class ActionOp {
  const ActionOp(this.label);
  final String label;
}

/// 推进仿真若干步
class TicksOp {
  const TicksOp(this.count);
  final int count;
}

ParamOp _p(String key, double value) => ParamOp(key, value);
ActionOp _a(String label) => ActionOp(label);
TicksOp _t(int count) => TicksOp(count);

/// 每个实验的「用户操作序列」，按步骤一一对应
final Map<String, List<List<Object>>> _scripts = {
  // ── 初中物理：原有实验 ──
  'phy-pendulum': [
    [_p('length', 1.0)],
    [_t(30)],
    [_t(300)],
    [_p('length', 2.0)],
    [_p('gravity', 1.6)],
  ],
  'phy-spring': [
    [_p('mass', 0.5), _p('k', 20.0)],
    [_a('释放振子'), _t(5)],
    [],
    [_p('k', 40.0)],
  ],
  'phy-projectile': [
    [_p('speed', 20.0)],
    [_a('发射'), _t(10)],
    [],
    [_p('angle', 45.0)],
  ],
  'phy-lever': [
    [_p('f1', 40.0), _p('l1', 2.0)],
    [],
    [_p('l2', 3.0)],
  ],
  'phy-buoyancy': [
    [_p('v', 100.0)],
    [_a('放入水中')],
    [_p('m', 200.0)],
  ],
  'phy-inertia': [
    [],
    [_a('快速拉动')],
  ],
  'phy-density': [
    [_p('m', 30.0)],
    [_p('m', 54.5)],
    [_p('v', 50.0)],
    [],
  ],
  'phy-specific-heat': [
    [_p('mass', 200.0), _p('power', 800.0)],
    [_a('开始加热'), _t(60)],
    [_a('停止加热'), _a('复位'), _p('substance', 1.0)],
    [],
  ],
  'phy-melting': [
    [_t(60)],
    [],
    [_t(1500)],
  ],
  'phy-joule': [
    [_p('r', 10.0), _p('i', 1.0)],
    [],
    [_p('r', 20.0)],
    [_p('i', 2.0)],
  ],
  'phy-lens': [
    [_p('u', 45.0), _t(1)],
    [_p('u', 20.0), _t(1)],
    [_p('u', 15.0)],
    [_p('u', 10.0), _t(1)],
  ],
  'phy-refraction': [
    [_p('angle', 0.0)],
    [_p('angle', 30.0)],
    [_p('angle', 60.0)],
  ],
  'phy-focal-length': [
    [_p('lens', 40.0), _p('screen', 70.0), _a('移动光源到同一高度')],
    [],
    [],
  ],
  'phy-circuit': [
    [],
    [_a('改为并联')],
    [_p('r2', 30.0)],
  ],
  'phy-ohm': [
    [_a('扫描电压'), _t(30)],
    [_t(10)],
    [_p('r', 20.0)],
  ],
  'phy-power': [
    [_p('u', 220.0)],
    [],
    [_p('i', 0.2)],
  ],
  // ── 高中物理：原有实验 ──
  'phy-senior-motion': [
    [_a('开始运动'), _t(120)],
    [],
    [_t(120)],
  ],
  'phy-senior-newton': [
    [_p('m', 1.0)],
    [_p('f', 3.0), _t(10)],
    [_p('m', 2.0)],
  ],
  'phy-senior-electro': [
    [_p('emf', 12.0), _p('r', 1.0), _p('load', 10.0)],
    [],
    [_p('load', 5.0)],
  ],
  'phy-induction': [
    [_p('speed', 30.0)],
    [_p('turns', 40.0)],
    [],
  ],
  // ── 化学：原有实验 ──
  'chem-balance': [
    [_a('调节平衡螺母')],
    [_p('left', 12.0)],
    [_p('right', 11.6), _p('rider', 0.4)],
  ],
  'chem-solution': [
    [_p('solute', 50.0), _p('water', 200.0)],
    [],
    [_a('搅拌'), _t(70)],
    [],
  ],
  'chem-metal': [
    [_p('metal', 1.0)],
    [_p('metal', 0.0)],
    [_p('metal', 2.0)],
    [_p('metal', 3.0)],
  ],
  'chem-gas': [
    [_p('v', 3.0)],
    [_p('t', 50.0)],
    [],
  ],
  // ── 生物：原有实验 ──
  'bio-microscope': [
    [_p('e', 1.0)],
    [_p('o', 2.0)],
    [_p('s', 0.0)],
    [_p('o', 3.0)],
  ],
  'bio-photosynthesis': [
    [_p('light', 0.8), _p('co2', 400.0), _p('temp', 25.0)],
    [_p('light', 0.2)],
    [_p('co2', 800.0)],
    [_p('temp', 10.0)],
  ],
  'bio-genetics': [
    [_p('gen', 0.0)],
    [_p('gen', 1.0)],
    [_p('gen', 2.0)],
  ],
  'bio-ecosystem': [
    [_p('sun', 100.0)],
    [],
    [_p('sun', 200.0)],
  ],
  // ── 科技：原有实验 ──
  'tech-ultrasonic': [
    [_p('distance', 40.0)],
    [_a('放下障碍物')],
    [_p('distance', 60.0)],
  ],
  'tech-lever': [
    [_p('l1', 3.0)],
    [_p('l2', 0.5)],
  ],
  'tech-electrolysis': [
    [_a('接通电源'), _t(3)],
    [_t(3)],
    [],
  ],
  // ── 初中物理：新增实验 ──
  'phy-pressure': [
    [_p('h', 0.5), _p('rho', 1000)],
    [],
    [_p('h', 1.0)],
    [_p('rho', 13600)],
  ],
  'phy-friction': [
    [_p('n', 20), _p('mu', 0.25)],
    [_a('水平拉动木块')],
    [_p('n', 40)],
    [_p('mu', 0.5)],
  ],
  'phy-incline': [
    [_p('g', 20), _p('h', 0.6)],
    [],
    [_p('mu', 0)],
    [_p('l', 2.0)],
  ],
  'phy-reflection': [
    [_p('angle', 0)],
    [_p('angle', 40)],
    [_p('mirror', 30)],
  ],
  'phy-mirror': [
    [_p('dist', 30)],
    [_p('dist', 50)],
    [_p('dist', 70)],
  ],
  'phy-dispersion': [
    [_p('angle', 50)],
    [_p('angle', 65)],
  ],
  'phy-rheostat': [
    [_p('v', 6), _p('rTotal', 20), _p('rUsed', 10)],
    [_p('rUsed', 20)],
    [_p('rUsed', 5)],
  ],
  // ── 科技 ──
  'tech-truss': [
    [_p('shape', 0)],
    [_a('施加荷载')],
    [_p('shape', 1), _a('施加荷载')],
  ],
  'tech-gear': [
    [_p('z1', 20), _p('z2', 40)],
    [],
    [_p('z2', 20)],
  ],
  'tech-light-control': [
    [_p('ambient', 0.2), _p('target', 0.6)],
    [_a('打开台灯'), _t(60)],
    [_p('ambient', 0.7)],
  ],
  'tech-infrared': [
    [_p('distance', 30)],
    [_a('放置障碍物')],
    [_p('distance', 15)],
  ],
  // ── 高中物理 ──
  'phy-senior-chase': [
    [_p('v1', 20), _p('v2', 15), _p('gap', 100)],
    [],
    [_p('v2', 25)],
  ],
  'phy-senior-uniform': [
    [_p('v0', 0), _p('a', 2)],
    [_a('开始运动'), _t(60)],
    [_t(60)],
    [_p('a', 5)],
  ],
  'phy-senior-coulomb': [
    [_p('q1', 2), _p('q2', 2), _p('r', 0.5)],
    [],
    [_p('r', 1.0)],
    [_p('q1', 4), _p('q2', 4)],
  ],
  'phy-senior-field': [
    [_p('q', 4), _p('x', 0.4)],
    [],
    [_p('x', 0.2)],
    [_p('q', 8)],
  ],
  'phy-senior-interference': [
    [_p('lambda', 600), _p('d', 0.2), _p('l', 1.0)],
    [],
    [_p('d', 0.1)],
    [_p('lambda', 700)],
  ],
  // ── 高中化学 ──
  'chem-mole': [
    [_p('mass', 36), _p('molar', 36.5)],
    [],
    [_p('molar', 18)],
  ],
  'chem-concentration': [
    [_p('c', 1.0), _p('v', 1.0)],
    [],
    [_p('v', 2.0)],
    [],
  ],
  'chem-redox': [
    [_p('reaction', 0)],
    [_p('reaction', 1)],
    [_p('reaction', 2)],
  ],
  'chem-rate': [
    [_p('concentration', 1.0), _p('temp', 25)],
    [_a('加入催化剂')],
    [_p('concentration', 2.0)],
    [_p('temp', 55)],
  ],
  'chem-equilibrium': [
    [_a('加入催化剂')],
    [_p('concentration', 2.0)],
    [],
  ],
  // ── 高中生物 ──
  'bio-dihybrid': [
    [_p('gen', 0)],
    [],
    [_p('gen', 1)],
  ],
  'bio-meiosis': [
    [_p('stage', 0)],
    [_p('stage', 1)],
    [_p('stage', 2)],
  ],
  'bio-population': [
    [_p('type', 1), _p('k', 500)],
    [_a('开始培养'), _t(60)],
    [_p('k', 1000)],
    [_p('type', 0)],
  ],
  'bio-enzyme': [
    [_p('temp', 37), _p('ph', 7.0)],
    [_a('加入淀粉酶')],
    [_p('temp', 70)],
    [_p('ph', 2.0)],
  ],
  'bio-carbon-cycle': [
    [_p('pool', 0)],
    [_p('pool', 1)],
    [_p('pool', 2)],
    [_p('pool', 3)],
  ],
  // ── 第二批扩充 ──
  'phy-force-vector': [
    [_p('f1', 30.0), _p('f2', 40.0)],
    [],
    [_p('angle', 30.0)],
    [_p('angle', 150.0)],
  ],
  'phy-work-power': [
    [_p('force', 20.0), _p('distance', 5.0)],
    [],
    [_p('time', 5.0)],
    [],
  ],
  'phy-energy': [
    [_p('mass', 2.0), _p('speed', 3.0)],
    [],
    [_p('height', 10.0)],
    [],
  ],
  'phy-pulley': [
    [_p('load', 60.0), _p('n', 3.0)],
    [],
    [_p('n', 5.0)],
    [_p('eta', 0.8)],
  ],
  'phy-fall': [
    [_p('h', 20.0)],
    [],
    [_p('h', 45.0)],
  ],
  'phy-electromagnet': [
    [_p('turns', 100.0), _p('current', 1.0)],
    [],
    [_p('current', 2.0)],
    [],
  ],
  'phy-household': [
    [_p('power', 1000.0), _p('count', 3.0)],
    [],
    [_p('count', 6.0)],
    [],
  ],
  'phy-senior-resist-law': [
    [_p('material', 0.0), _p('length', 2.0)],
    [],
    [_p('length', 10.0)],
    [_p('material', 1.0)],
  ],
  'phy-senior-circular': [
    [_p('r', 2.0), _p('v', 6.0)],
    [],
    [_p('r', 1.0)],
    [],
  ],
  'phy-senior-work-energy': [
    [_p('m', 1.0)],
    [_p('f', 5.0), _p('s', 3.0)],
    [_a('推小车'), _t(60)],
    [_t(60)],
  ],
  'phy-senior-newton3': [
    [_p('mass', 2.0), _p('force', 10.0)],
    [],
    [_p('force', 20.0)],
    [],
  ],
  'phy-senior-capacitor': [
    [_p('c', 100.0), _p('u', 12.0)],
    [],
    [_p('u', 24.0)],
    [],
  ],
  'phy-senior-motor': [
    [_p('u', 12.0), _p('i', 2.0)],
    [],
    [],
    [_p('i', 4.0)],
  ],
  'chem-mass-conservation': [
    [_p('m1', 30.0), _p('m2', 30.0)],
    [],
    [_p('sealed', 1.0)],
    [],
  ],
  'chem-indicator': [
    [_p('ph', 3.0)],
    [],
    [_p('ph', 7.0)],
    [_p('ph', 11.0)],
  ],
  'chem-air': [
    [_p('component', 0.0)],
    [],
    [_p('component', 1.0)],
    [],
  ],
  'chem-galvanic': [
    [_p('m1', 0.0), _p('m2', 1.0)],
    [],
    [],
    [_p('m2', 0.0)],
  ],
  'chem-combustion': [
    [_p('temp', 400.0), _p('oxygen', 21.0)],
    [_a('点火')],
    [_p('temp', 100.0)],
    [],
  ],
  'bio-cell-structure': [
    [_p('index', 3.0)],
    [],
    [_p('index', 4.0)],
    [_p('index', 5.0)],
  ],
  'bio-respiration': [
    [_p('glucose', 2.0), _p('oxygen', 12.0)],
    [],
    [_p('oxygen', 3.0)],
    [],
  ],
  'bio-reflex': [
    [_p('stimulus', 0.0)],
    [],
    [_p('stimulus', 2.0)],
    [],
  ],
  'bio-sex-linked': [
    [_p('cross', 0.0)],
    [],
    [_p('cross', 1.0)],
    [],
  ],
  'bio-biodiversity': [
    [_p('area', 1000.0), _p('species', 20.0)],
    [],
    [_p('area', 5000.0)],
    [_p('species', 60.0)],
  ],
  'tech-thermistor': [
    [_p('temp', 25.0)],
    [],
    [_p('temp', 75.0)],
    [],
  ],
  'tech-photoresistor': [
    [_p('light', 0.2)],
    [],
    [_p('light', 0.9)],
    [],
  ],
  'tech-pwm': [
    [_p('duty', 30.0)],
    [],
    [_p('duty', 80.0)],
    [],
  ],
  'tech-logic': [
    [_p('gate', 0.0)],
    [_p('a', 1.0), _p('b', 1.0)],
    [_p('gate', 1.0)],
    [],
  ],
  // ── 第三批扩充 ──
  'phy-shadow': [
    [_p('lightHeight', 3.0), _p('objectHeight', 1.0)],
    [],
    [_p('lightHeight', 2.0)],
    [],
  ],
  'phy-eye': [
    [_p('type', 0.0), _p('distance', 25.0)],
    [],
    [_p('type', 1.0)],
    [],
  ],
  'phy-series': [
    [_p('r1', 10.0), _p('r2', 20.0)],
    [],
    [],
    [_p('v', 6.0)],
  ],
  'phy-parallel': [
    [_p('r1', 10.0), _p('r2', 20.0)],
    [],
    [_p('v', 6.0)],
    [],
  ],
  'phy-meter': [
    [_p('power', 1000.0), _p('hours', 2.0)],
    [],
    [_p('hours', 5.0)],
    [],
  ],
  'phy-force-element': [
    [_p('magnitude', 10.0)],
    [_p('direction', 45.0)],
    [_p('point', 80.0)],
    [_p('magnitude', 20.0)],
  ],
  'phy-gravity': [
    [_p('mass', 2.0), _p('g', 9.8)],
    [],
    [_p('g', 1.6)],
    [],
  ],
  'phy-spring-scale': [
    [_p('force', 5.0)],
    [],
    [_p('force', 10.0)],
    [],
  ],
  'phy-average-speed': [
    [_p('s1', 30.0), _p('t1', 10.0)],
    [],
    [_p('s2', 30.0)],
    [],
  ],
  'phy-heat-transfer': [
    [_p('method', 0.0)],
    [],
    [_p('method', 1.0)],
    [_p('method', 2.0)],
  ],
  'phy-heat-balance': [
    [_p('m1', 100.0), _p('t1', 80.0)],
    [],
    [_p('m2', 400.0)],
    [],
  ],
  'phy-beam': [
    [_p('length', 2.0), _p('load', 20.0)],
    [],
    [_p('material', 1.0)],
    [],
  ],
  'phy-center-mass': [
    [_p('base', 40.0), _p('height', 30.0)],
    [],
    [_p('tilt', 40.0)],
    [],
  ],
  'phy-senior-source': [
    [_p('emf', 12.0), _p('r', 1.0)],
    [],
    [_p('load', 5.0)],
    [],
  ],
  'phy-senior-equivalent': [
    [_p('r1', 10.0), _p('r2', 20.0)],
    [_p('mode', 0.0)],
    [],
    [_p('mode', 1.0)],
  ],
  'phy-senior-charge': [
    [_p('u', 12.0), _p('d', 0.2)],
    [],
    [],
    [_p('q', 4.0)],
  ],
  'phy-senior-collision': [
    [_p('m1', 1.0), _p('v1', 4.0)],
    [],
    [],
    [_p('v2', 0.0)],
  ],
  'phy-senior-gravity': [
    [_p('r', 6.4e6)],
    [],
    [_p('m2', 2.0)],
    [],
  ],
  'phy-senior-total-reflection': [
    [_p('angle', 30.0)],
    [],
    [_p('angle', 60.0)],
    [],
  ],
  'phy-senior-wave': [
    [_p('f', 2.0), _p('wavelength', 1.5)],
    [],
    [_p('f', 4.0)],
    [],
  ],
  'chem-mole-particles': [
    [_p('m', 16.0)],
    [],
    [_p('v', 11.2)],
    [],
  ],
  'chem-dilution': [
    [_p('c1', 1.0), _p('v1', 100.0)],
    [],
    [_p('v2', 200.0)],
    [],
  ],
  'chem-periodic': [
    [_p('group', 0.0)],
    [],
    [_p('group', 2.0)],
    [],
  ],
  'chem-enthalpy': [
    [_p('reaction', 0.0)],
    [],
    [_p('reaction', 1.0)],
    [],
  ],
  'chem-electrolytic': [
    [_p('electrode', 0.0)],
    [],
    [_p('electrode', 1.0)],
    [],
  ],
  'chem-electrolyte': [
    [_p('solute', 0.0)],
    [],
    [_p('solute', 1.0)],
    [],
  ],
  'chem-metal-activity': [
    [_p('metal', 2.0)],
    [],
    [_p('metal', 0.0)],
    [],
  ],
  'chem-acid': [
    [_p('acid', 0.0)],
    [],
    [_p('acid', 2.0)],
    [],
  ],
  'chem-neutralization': [
    [_p('acid', 50.0), _p('base', 50.0)],
    [],
    [_p('base', 100.0)],
    [],
  ],
  'chem-carbon': [
    [_p('type', 0.0)],
    [],
    [_p('type', 2.0)],
    [],
  ],
  'bio-mutation': [
    [_p('population', 1000.0), _p('rate', 0.01)],
    [],
    [_p('selection', 0.5)],
    [],
  ],
  'bio-protein': [
    [_p('base', 0.0)],
    [],
    [_p('base', 1.0)],
    [],
  ],
  'bio-succession': [
    [_p('year', 0.0)],
    [],
    [_p('year', 3.0)],
    [],
  ],
  'bio-energy-flow': [
    [_p('producer', 10000.0), _p('efficiency', 0.2)],
    [],
    [],
    [_p('efficiency', 0.1)],
  ],
  'bio-transpiration': [
    [_p('light', 0.8), _p('humidity', 0.5)],
    [],
    [_p('humidity', 0.9)],
    [],
  ],
  'bio-digestion': [
    [_p('food', 0.0)],
    [],
    [_p('food', 1.0)],
    [_p('food', 2.0)],
  ],
  'bio-virus': [
    [_p('type', 0.0)],
    [],
    [_p('type', 1.0)],
    [],
  ],
  'bio-cell-division': [
    [_p('stage', 0.0)],
    [],
    [_p('stage', 3.0)],
    [],
  ],
  'tech-sound-sensor': [
    [_p('level', 30.0), _p('kind', 0.0)],
    [],
    [_p('level', 100.0)],
    [],
  ],
  'tech-accel-sensor': [
    [_p('a', 0.0)],
    [],
    [_p('a', 5.0)],
    [],
  ],
  // ── 第四批扩充 ──
  'phy-polarization': [
    [_p('angle', 0.0)],
    [_p('angle', 60.0)],
    [_p('angle', 90.0)],
  ],
  'phy-induction-coil': [
    [_p('turns', 20.0), _p('speed', 2.0)],
    [_p('speed', 8.0)],
    [_p('turns', 40.0)],
  ],
  'phy-heat-way': [
    [_p('way', 0.0), _p('deltaT', 40.0)],
    [_p('way', 1.0)],
    [_p('way', 2.0)],
  ],
  'phy-boiling': [
    [_p('pressure', 101.0)],
    [_p('pressure', 60.0)],
    [_p('pressure', 120.0)],
  ],
  'phy-fuel-heat': [
    [_p('fuel', 0.0), _p('mass', 10.0)],
    [_p('fuel', 1.0)],
    [_p('fuel', 1.0), _p('mass', 40.0)],
  ],
  'phy-wheel-axle': [
    [_p('radius', 10.0), _p('loadRadius', 4.0), _p('force', 50.0)],
    [_p('loadRadius', 2.0)],
    [],
  ],
  'phy-sound-property': [
    [_p('property', 0.0), _p('value', 80.0)],
    [_p('property', 1.0), _p('value', 90.0)],
    [_p('property', 2.0)],
  ],
  'phy-friction-factor': [
    [_p('pressure', 100.0), _p('roughness', 0.4)],
    [_p('pressure', 300.0)],
    [_p('factor', 2.0)],
  ],
  'phy-ke-pe': [
    [_p('mass', 2.0), _p('speed', 0.0), _p('height', 3.0)],
    [_p('speed', 4.0)],
    [_p('mass', 4.0)],
  ],
  'phy-float-sink': [
    [
      _p('volume', 100.0),
      _p('density', 800.0),
      _p('liquidDensity', 1000.0),
    ],
    [_p('density', 7800.0)],
    [_p('liquidDensity', 1200.0)],
  ],
  'chem-equation-balance': [
    [_p('reaction', 0.0)],
    [_p('reaction', 2.0)],
    [_p('reaction', 4.0)],
  ],
  'chem-solution-prep': [
    [_p('mode', 0.0), _p('volume', 100.0), _p('concentration', 1.0)],
    [_p('mode', 1.0)],
    [_p('volume', 500.0)],
  ],
  'chem-air-component': [
    [_p('focus', 0.0)],
    [_p('focus', 1.0)],
    [_p('focus', 2.0)],
  ],
  'chem-metal-acid': [
    [_p('metal', 0.0), _p('acid', 2.0), _p('temp', 20.0)],
    [_p('metal', 2.0)],
    [_p('metal', 0.0), _p('temp', 50.0)],
  ],
  'chem-solubility': [
    [_p('substance', 0.0), _p('temp', 40.0)],
    [_p('temp', 80.0)],
    [_p('substance', 2.0)],
  ],
  'chem-mass-conservation-detail': [
    [_p('view', 0.0)],
    [_p('view', 1.0)],
    [],
  ],
  'bio-respiration-detail': [
    [_p('stage', 0.0), _p('oxygen', 100.0)],
    [_p('stage', 2.0)],
    [_p('oxygen', 10.0)],
  ],
  'bio-inheritance-probability': [
    [_p('mode', 0.0), _p('p', 0.10)],
    [_p('mode', 1.0)],
    [_p('mode', 3.0)],
  ],
  'bio-energy-flow-detail': [
    [_p('level', 0.0)],
    [_p('level', 1.0)],
    [_p('level', 2.0)],
  ],
  'bio-carbon-cycle-detail': [
    [_p('focus', 0.0)],
    [_p('focus', 1.0)],
    [_p('focus', 2.0)],
  ],
  'bio-blood-gas': [
    [_p('site', 0.0)],
    [_p('site', 1.0)],
    [],
  ],
  'bio-nerve-impulse': [
    [_p('direction', 0.0), _p('time', 50.0)],
    [_p('direction', 1.0)],
    [],
  ],
  'tech-bridge-structure': [
    [_p('type', 0.0), _p('span', 20.0), _p('load', 10.0)],
    [_p('type', 1.0)],
    [_p('span', 50.0)],
  ],
  'tech-stability': [
    [_p('width', 20.0), _p('lean', 0.0)],
    [_p('lean', 15.0)],
    [_p('width', 50.0)],
  ],
  'tech-solar-cell': [
    [_p('light', 800.0), _p('angle', 90.0)],
    [_p('angle', 30.0)],
    [_p('light', 1000.0)],
  ],
  // ── 数学：第二批 ──
  'math-quadratic-function': [
    [_p('a', 1.0)],
    [_p('a', 1.0), _p('b', -2.0), _p('c', -3.0)],
    [_p('a', 1.0), _p('b', -2.0), _p('c', -3.0)],
  ],
  'math-quadratic-equation': [
    [_p('a', 1.0), _p('b', 0.0), _p('c', -1.0)],
    [_p('a', 1.0), _p('b', 0.0), _p('c', -1.0)],
    [_p('a', 1.0), _p('b', 0.0), _p('c', 1.0)],
  ],
  'math-inverse-proportion': [
    [_p('func', 1.0)],
    [_p('func', 1.0), _p('c', 2.0)],
    [_p('func', 1.0), _p('c', 4.0)],
  ],
  'math-trig-ratio': [
    [_p('angle', 30.0), _p('adjacent', 4.0)],
    [_p('angle', 30.0)],
    [_p('angle', 60.0)],
  ],
  'math-similar-triangle': [
    [_p('k', 2.0)],
    [_p('k', 2.0)],
    [_p('k', 3.0)],
  ],
  'math-probability': [
    [_p('red', 3.0), _p('white', 2.0)],
    [_p('red', 3.0), _p('white', 2.0)],
    [_p('red', 3.0), _p('white', 7.0)],
  ],
  'math-data-analysis': [
    [_p('x1', 3.0), _p('x2', 5.0), _p('x3', 7.0)],
    [_p('x1', 3.0), _p('x2', 5.0), _p('x3', 7.0)],
    [_p('x1', 3.0), _p('x2', 5.0), _p('x3', 7.0)],
  ],
  'math-solid-volume': [
    [_p('a', 3.0), _p('b', 4.0), _p('c', 5.0)],
    [_p('a', 3.0), _p('b', 4.0), _p('c', 5.0)],
    [_p('a', 3.0), _p('b', 4.0), _p('c', 5.0)],
  ],
  'math-exponential': [
    [_p('a', 2.0)],
    [_p('a', 2.0), _p('c', 1.0)],
    [_p('a', 2.0), _p('c', 1.0)],
  ],
  'math-logarithm': [
    [_p('a', 2.0), _p('c', 1.0)],
    [_p('a', 2.0), _p('c', 1.0), _p('x0', 2.0)],
    [_p('a', 2.0), _p('c', 1.0), _p('x0', 4.0)],
  ],
  'math-trig-function': [
    [_p('a', 2.0)],
    [_p('a', 2.0), _p('b', 2.0)],
    [_p('a', 2.0), _p('c', 1.6)],
  ],
  'math-derivative': [
    [_p('a', 1.0), _p('b', 0.0), _p('c', 0.0), _p('x0', 1.0)],
    [_p('a', 1.0), _p('b', 0.0), _p('c', 0.0), _p('x0', 1.0)],
    [_p('a', 1.0), _p('b', 0.0), _p('c', 0.0), _p('x0', 2.0)],
  ],
  'math-sequence': [
    [_p('a', 1.0), _p('b', 2.0)],
    [_p('a', 1.0), _p('b', 2.0), _p('n', 5.0)],
    [_p('a', 1.0), _p('b', 2.0), _p('n', 10.0)],
  ],
  'math-conic': [
    [_p('a', 4.0), _p('b', 3.0)],
    [_p('a', 5.0), _p('b', 3.0)],
    [_p('a', 5.0), _p('b', 3.0)],
  ],
  'math-vector': [
    [_p('ax', 3.0), _p('ay', 4.0), _p('bx', 1.0), _p('by', 2.0)],
    [_p('ax', 3.0), _p('ay', 4.0), _p('bx', 1.0), _p('by', 2.0)],
    [_p('ax', 3.0), _p('ay', 4.0), _p('bx', 1.0), _p('by', 2.0)],
  ],
  'math-inequality': [
    [_p('a', 1.0)],
    [_p('a', 1.0), _p('b', -2.0), _p('c', -3.0)],
    [_p('a', 1.0), _p('b', -2.0), _p('c', -3.0)],
  ],
  // ── 化学：第二批（补课本） ──
  'chem-water': [
    [_p('v', 6.0)],
    [_a('接通电源'), _t(20)],
    [_t(60)],
  ],
  'chem-formula': [
    [_p('c', 1.0), _p('h', 4.0)],
    [_p('c', 1.0), _p('h', 4.0)],
    [_p('c', 1.0), _p('h', 4.0)],
  ],
  'chem-atom': [
    [_p('proton', 11.0), _p('neutron', 12.0)],
    [_p('proton', 11.0), _p('neutron', 12.0)],
    [_p('proton', 11.0), _p('neutron', 12.0)],
  ],
  'chem-salt': [
    [_p('n', 2.0), _p('mass', 60.0)],
    [_p('n', 2.0), _p('mass', 60.0)],
  ],
  'chem-life': [
    [_p('protein', 50.0), _p('carb', 300.0), _p('fat', 50.0)],
    [_p('protein', 50.0), _p('carb', 300.0), _p('fat', 50.0)],
  ],
  'chem-organic': [
    [_p('n', 1.0)],
    [_p('n', 1.0)],
    [_p('n', 1.0)],
  ],
  'chem-nonmetal': [
    [_p('o', 2.0)],
    [_p('o', 2.0)],
    [_p('o', 3.0)],
  ],
  // ── 生物：初中补充 ──
  'bio-jr-photosynthesis': [
    [_p('light', 0.8), _p('co2', 400.0), _p('temp', 25.0)],
    [_p('light', 0.8), _p('co2', 400.0), _p('temp', 25.0)],
    [_p('light', 0.2)],
  ],
  'bio-jr-respiration': [
    [_p('glucose', 2.0), _p('oxygen', 12.0)],
    [_p('glucose', 2.0), _p('oxygen', 12.0)],
    [_p('glucose', 2.0), _p('oxygen', 3.0)],
  ],
  'bio-jr-transpiration': [
    [_p('light', 0.8), _p('humidity', 0.5)],
    [_p('light', 0.8), _p('humidity', 0.5)],
    [_p('light', 0.8), _p('humidity', 0.9)],
  ],
  'bio-jr-digestion': [
    [_p('food', 0.0)],
    [_p('food', 1.0)],
    [_p('food', 2.0)],
  ],
  'bio-jr-reflex': [
    [_p('stimulus', 0.0)],
    [_p('stimulus', 0.0)],
    [_p('stimulus', 2.0)],
  ],
  'bio-jr-genetics': [
    [_p('gen', 0.0)],
    [_p('gen', 0.0)],
    [_p('gen', 1.0)],
  ],
  'bio-jr-ecosystem': [
    [_p('sun', 100.0)],
    [_p('sun', 100.0)],
    [_p('sun', 200.0)],
  ],
  // ── 有机化学 / 近代科学史 / 综合科学 / 家庭科学 / 体育运动科学 ──
  'org-alkane-combustion': [
    [_p('c', 1.0), _p('h', 4.0)],
    [],
    [_p('c', 2.0), _p('h', 6.0)],
    [],
  ],
  'org-esterification': [
    [_p('acid', 1.0), _p('alcohol', 1.0)],
    [_a('加热并加浓硫酸'), _t(40)],
    [_t(40)],
    [_t(200)],
  ],
  'org-fuel-combustion': [
    [_p('mass', 10.0)],
    [_p('heat', 30.0)],
    [_p('rate', 80.0)],
  ],
  'pri-light-shadow': [
    [_p('lightHeight', 3.0)],
    [_p('lightHeight', 8.0)],
    [_p('distance', 20.0)],
  ],
  'pri-sound': [
    [_p('freq', 200.0)],
    [_p('freq', 1000.0)],
    [_p('distance', 30.0)],
  ],
  'pri-buoyancy': [
    [_p('v', 50.0), _p('m', 30.0)],
    [_a('放入水中')],
    [_p('m', 200.0)],
  ],
  'pri-simple-circuit': [
    [_p('v', 6.0)],
    [_p('r1', 5.0)],
    [_p('r2', 25.0)],
  ],
  'mod-periodic-table': [
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
  ],
  'mod-nobel-prize': [
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
  ],
  'mod-electromagnetic-induction': [
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
    [_a('推进到下一个节点')],
  ],
  'gen-energy-conversion': [
    [_p('input', 100.0), _p('eff', 60.0)],
    [_p('eff', 90.0)],
    [],
  ],
  'gen-simple-machines': [
    [_p('load', 120.0), _p('arm', 2.0), _p('loadArm', 1.0)],
    [_p('arm', 1.0)],
    [_p('arm', 4.0)],
  ],
  'gen-density-layers': [
    [_p('v', 50.0)],
    [_p('m', 45.0)],
    [_p('m', 80.0)],
  ],
  'life-fiber-identify': [
    [_p('material', 0.0)],
    [_p('material', 3.0)],
    [_p('material', 4.0)],
  ],
  'life-kitchen-chemistry': [
    [_p('baking', 5.0)],
    [_p('vinegar', 20.0)],
    [_p('vinegar', 60.0)],
  ],
  'life-heat-balance': [
    [_p('start', 90.0)],
    [_p('k', 0.2)],
    [_p('k', 2.0)],
  ],
  'sport-energy': [
    [_p('mass', 60.0)],
    [_p('speed', 8.0)],
    [_p('minutes', 60.0)],
  ],
  'sport-jump': [
    [_p('v', 5.0)],
    [_p('angle', 45.0)],
    [_p('v', 8.0)],
  ],
  'sport-friction': [
    [_p('mass', 600.0)],
    [_p('mu', 0.8)],
    [_p('mass', 1000.0)],
  ],
  // ── 初高中核心学科补充 ──
  'phy-sound-produce': [
    [_p('freq', 200.0)],
    [_p('freq', 1000.0)],
    [_p('medium', 2.0)],
    [_p('medium', 3.0)],
  ],
  'phy-sound-echo': [
    [_p('distance', 34.0)],
    [_p('temp', 30.0)],
    [_p('distance', 100.0)],
  ],
  'bio-jr-seed': [
    [_p('water', 60.0)],
    [_p('temp', 5.0)],
    [_p('temp', 25.0)],
    [_p('air', 0.0)],
  ],
  'bio-jr-blood': [
    [_p('heartRate', 72.0)],
    [_p('stroke', 70.0)],
    [_p('heartRate', 120.0)],
  ],
  'bio-jr-food-chain': [
    [_p('sun', 100.0)],
    [_p('length', 4.0)],
    [_p('disturb', 50.0)],
  ],
  'bio-jr-immunity': [
    [_p('pathogen', 40.0)],
    [_p('vaccine', 80.0)],
    [_p('pathogen', 100.0)],
  ],
  'chem-jr-reaction-type': [
    [_p('type', 0.0)],
    [_p('type', 1.0)],
    [_p('type', 2.0)],
    [_p('type', 3.0)],
  ],
  'chem-jr-solution-mass': [
    [_p('solute', 50.0)],
    [_p('water', 200.0)],
    [_p('solute', 10.0)],
  ],
  'phy-jr-mirror': [
    [_p('objectDist', 40.0)],
    [_p('objectHeight', 25.0)],
    [_p('objectDist', 80.0)],
  ],
  'phy-jr-lens': [
    [_p('focal', 10.0), _p('u', 30.0)],
    [_p('u', 40.0)],
    [_p('u', 8.0)],
  ],
  'bio-jr-cell': [
    [_p('index', 0.0)],
    [_p('index', 1.0)],
    [_p('index', 3.0)],
    [_p('index', 5.0)],
  ],
  'bio-jr-gas-exchange': [
    [_p('site', 0.0)],
    [_p('site', 1.0)],
  ],
  'bio-jr-variation': [
    [_p('offspring', 8.0), _p('total', 100.0)],
    [_p('offspring', 25.0)],
    [_p('heritable', 100.0)],
  ],
  'chem-jr-neutralization': [
    [_p('hcl', 2.0), _p('naoh', 2.0)],
    [_p('hcl', 4.0)],
    [_p('hcl', 2.0), _p('naoh', 5.0)],
  ],
  'chem-jr-gas-volume': [
    [_p('volume', 2.0), _p('temp', 27.0)],
    [_p('volume', 1.0)],
    [_p('temp', 100.0), _p('volume', 2.49)],
  ],
  'phy-sr-shm': [
    [_p('k', 20.0), _p('mass', 0.5)],
    [_p('k', 10.0)],
    [_p('amplitude', 15.0)],
  ],
  'phy-sr-induction-energy': [
    [_p('turns', 100.0), _p('dPhi', 2.0), _p('speed', 1.0)],
    [_p('turns', 300.0)],
    [_p('resistance', 30.0)],
  ],
  'chem-sr-periodic': [
    [_p('index', 0.0)],
    [_p('index', 9.0)],
    [_p('index', 15.0)],
  ],
  'chem-sr-equilibrium': [
    [_p('temp', 100.0), _p('a', 1.0), _p('b', 1.0), _p('c', 0.5), _p('d', 0.5)],
    [_p('c', 1.0)],
    [_p('temp', 200.0)],
  ],
  'bio-sr-homeostasis': [
    [_p('temp', 37.0), _p('glucose', 5.0), _p('insulin', 50.0)],
    [_p('temp', 39.0)],
    [_p('glucose', 8.0), _p('insulin', 80.0)],
    [_p('glucose', 3.0), _p('insulin', 50.0)],
  ],
  'bio-jr-hierarchy': [
    [_p('cortex', 1.0), _p('stimulus', 40.0)],
    [_p('stimulus', 80.0)],
    [_p('cortex', 0.0)],
  ],
};
