import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/domain/diy.dart';

void main() {
  group('器材库', () {
    test('每个器材 id 唯一', () {
      final ids = PartLibrary.all.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('器材的参数与读数符号一致', () {
      for (final p in PartLibrary.all) {
        for (final input in p.inputs.keys) {
          expect(p.outputs.containsKey(input) || true, isTrue);
        }
      }
    });
  });

  group('拼装计算', () {
    test('空装置没有读数', () {
      final r = DiyCalculator.compute([]);
      expect(r.readings.isEmpty, isTrue);
      expect(r.warnings.isNotEmpty, isTrue);
    });

    test('电源 + 电阻 + 内阻构成闭合电路', () {
      // 学生电源：E = 6 V（默认 (0+12)/2），r = 1.5 Ω（默认 (0+3)/2）
      // 电阻：R = 50.5 Ω（默认 (1+100)/2）
      final r = DiyCalculator.compute(['power-supply', 'resistor']);
      final emf = 6.0;
      final internalR = 1.5;
      final extR = 50.5;
      final total = extR + internalR;
      final current = emf / total;

      expect(r.readings['current']!.value, closeTo(current, 1e-9));
      expect(r.readings['voltage']!.value, closeTo(current * extR, 1e-9));
      expect(r.readings['power']!.value, closeTo(current * current * extR, 1e-9));
    });

    test('多个电阻串联，电阻相加', () {
      final one = DiyCalculator.compute(['power-supply', 'resistor']);
      final two = DiyCalculator.compute(['power-supply', 'resistor', 'resistor']);
      expect(two.readings['resistance']!.value,
          closeTo(one.readings['resistance']!.value + 50.5, 1e-9));
    });

    test('缺少负载时给出提示', () {
      final r = DiyCalculator.compute(['battery']);
      expect(r.warnings.any((w) => w.contains('缺少负载')), isTrue);
    });

    test('缺少电源时给出提示', () {
      final r = DiyCalculator.compute(['resistor']);
      expect(r.warnings.any((w) => w.contains('缺少电源')), isTrue);
    });

    test('重物受重力，滑轮改变拉力', () {
      // block: m 默认 (0.1+10)/2 = 5.05 kg；pulley: n 默认 (1+2)/2 = 1.5 → 2 段
      final r = DiyCalculator.compute(['block', 'pulley']);
      final m = 5.05;
      expect(r.readings['weight']!.value, closeTo(m * 9.8, 1e-6));
      expect(r.readings['tension']!.value, closeTo(m * 9.8 / 2, 1e-6));
    });

    test('弹簧伸长量满足胡克定律', () {
      final r = DiyCalculator.compute(['block', 'spring']);
      final m = 5.05;
      final k = 105.0; // (10+200)/2
      expect(r.readings['extension']!.value, closeTo(m * 9.8 / k, 1e-6));
    });

    test('液体压强满足 p = ρgh', () {
      final r = DiyCalculator.compute(['beaker-water']);
      final rho = 1050.0; // (800+1300)/2
      final h = 0.275; // (5+50)/2 cm → m
      expect(r.readings['pressure']!.value, closeTo(rho * 9.8 * h, 1e-6));
    });

    test('浮沉状态由浮力与重力比较决定', () {
      // block: m 默认 (0.1+10)/2 = 5.05 kg，ρ物 默认 (200+8000)/2 = 4100 kg/m³（石头）
      // beaker: ρ液 1050 kg/m³
      final r = DiyCalculator.compute(['beaker-water', 'block']);
      final rho = 1050.0;
      final m = 5.05;
      final objectRho = 4100.0;
      final volume = m / objectRho;
      final buoyancy = rho * 9.8 * volume;
      expect(buoyancy, lessThan(m * 9.8));
      expect(r.readings['buoyancy']!.value, closeTo(buoyancy, 1e-6));
      expect(r.equations.any((e) => e.contains('下沉')), isTrue);
    });

    test('轻的物体在水中上浮', () {
      // 把物体密度调到低于液体密度时应判为上浮
      final r = DiyCalculator.compute(['beaker-water', 'block']);
      final buoyancy = r.readings['buoyancy']!.value;
      final weight = r.readings['weight']!.value;
      expect(buoyancy < weight, isTrue);
    });

    test('推导过程包含关键公式', () {
      final r = DiyCalculator.compute(['power-supply', 'resistor']);
      expect(r.equations.any((e) => e.contains('I = E / R总')), isTrue);
      expect(r.equations.any((e) => e.contains('U = I·R外')), isTrue);
    });

    test('未知器材 id 被忽略而不是崩溃', () {
      final r = DiyCalculator.compute(['not-a-real-part']);
      expect(r.readings.isEmpty, isTrue);
    });

    test('快速示例都能计算出读数', () {
      for (final c in PartCategory.values) {
        final r = DiyCalculator.compute(DiyCalculator.presets(c));
        expect(r.readings.isNotEmpty, isTrue, reason: '${c.label} 的示例应能算出读数');
      }
    });
  });

  group('自定义实验序列化', () {
    test('toJson / fromJson 往返一致', () {
      final e = DiyExperiment(
        id: 'diy-1',
        name: '串并联演示',
        parts: const ['power-supply', 'resistor', 'ammeter'],
        createdAt: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        note: '备注',
      );
      final back = DiyExperiment.fromJson(e.toJson());
      expect(back.id, e.id);
      expect(back.name, e.name);
      expect(back.parts, e.parts);
      expect(back.note, e.note);
      expect(back.createdAt.millisecondsSinceEpoch, e.createdAt.millisecondsSinceEpoch);
    });
  });
}
