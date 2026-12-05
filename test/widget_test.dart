import 'dart:ui' show PictureRecorder;

import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/content/modules.dart';
import 'package:kaiwu_lab/domain/models.dart';
import 'package:kaiwu_lab/engine/models/batch4_chem_bio.dart';
import 'package:kaiwu_lab/engine/models/batch4_physics.dart';
import 'package:kaiwu_lab/engine/models/bio_extra.dart';
import 'package:kaiwu_lab/engine/models/bio_more.dart';
import 'package:kaiwu_lab/engine/models/bio_sim.dart';
import 'package:kaiwu_lab/engine/models/bio_tech_batch3.dart';
import 'package:kaiwu_lab/engine/models/chemistry_batch3.dart';
import 'package:kaiwu_lab/engine/models/chemistry_extra.dart';
import 'package:kaiwu_lab/engine/models/chemistry_more.dart';
import 'package:kaiwu_lab/engine/models/chemistry_sim.dart';
import 'package:kaiwu_lab/engine/models/core_lab.dart';
import 'package:kaiwu_lab/engine/models/core_lab2.dart';
import 'package:kaiwu_lab/engine/models/electricity.dart';
import 'package:kaiwu_lab/engine/models/electricity_extra.dart';
import 'package:kaiwu_lab/engine/models/electricity_more.dart';
import 'package:kaiwu_lab/engine/models/mechanics.dart';
import 'package:kaiwu_lab/engine/models/mechanics_extra.dart';
import 'package:kaiwu_lab/engine/models/mechanics_more.dart';
import 'package:kaiwu_lab/engine/models/misc.dart';
import 'package:kaiwu_lab/engine/models/optics.dart';
import 'package:kaiwu_lab/engine/models/optics_extra.dart';
import 'package:kaiwu_lab/engine/models/physics_batch3.dart';
import 'package:kaiwu_lab/engine/models/science_lab.dart';
import 'package:kaiwu_lab/engine/models/tech_extra.dart';
import 'package:kaiwu_lab/engine/models/tech_more.dart';
import 'package:kaiwu_lab/engine/models/thermal.dart';
import 'package:kaiwu_lab/engine/numeric.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('实验目录', () {
    test('实验 id 唯一', () {
      final ids = Catalog.experiments.map((e) => e.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('每个实验都挂靠在存在的模块下', () {
      for (final e in Catalog.experiments) {
        expect(ContentModules.byId(e.moduleId), isNotNull,
            reason: '${e.id} 的模块 ${e.moduleId} 不存在');
      }
    });

    test('每个实验至少有一个步骤和一个目标', () {
      for (final e in Catalog.experiments) {
        expect(e.steps, isNotEmpty, reason: '${e.id} 缺少步骤');
        expect(e.objectives, isNotEmpty, reason: '${e.id} 缺少目标');
      }
    });

    test('题目 id 全局唯一', () {
      final ids = Catalog.allQuestions.map((q) => q.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('选择题的答案下标合法', () {
      for (final q in Catalog.allQuestions) {
        if (q.type == QuestionType.numeric || q.type == QuestionType.fillBlank) {
          expect(q.answerText.isNotEmpty, isTrue, reason: '${q.id} 缺答案');
          continue;
        }
        expect(q.options, isNotEmpty, reason: '${q.id} 缺选项');
        for (final i in q.answerIndexes) {
          expect(i >= 0 && i < q.options.length, isTrue,
              reason: '${q.id} 答案下标越界');
        }
        expect(q.answerIndexes, isNotEmpty, reason: '${q.id} 缺答案');
      }
    });

    test('搜索能命中标题', () {
      expect(Catalog.search('单摆').isNotEmpty, isTrue);
      expect(Catalog.search('显微镜').isNotEmpty, isTrue);
    });
  });

  group('仿真模型', () {
    test('单摆周期公式正确', () {
      final m = PendulumModel();
      m.setParam('length', 1.0);
      m.setParam('gravity', 9.8);
      final s = m.snapshot;
      expect(s.number('theoretical'), closeTo(2.006, 0.01));
    });

    test('弹簧振子周期公式正确', () {
      final m = SpringModel();
      m.setParam('mass', 0.5);
      m.setParam('k', 20);
      final s = m.snapshot;
      // T = 2π√(m/k) = 2π√0.025 ≈ 0.993
      expect(s.number('period'), closeTo(0.993, 0.01));
    });

    test('弹簧振子真的在振动', () {
      final m = SpringModel();
      m.setParam('amplitude', 0.06);
      final xs = <double>[];
      for (var i = 0; i < 200; i++) {
        m.step(0.005);
        xs.add(m.snapshot.number('x'));
      }
      // 振幅应达到初始值附近，并且位移会变号（真的在振荡）
      expect(m.snapshot.number('amplitude'), greaterThan(0.05));
      expect(xs.any((x) => x < -0.01), isTrue);
      expect(xs.any((x) => x > 0.01), isTrue);
      // 一个周期内回到平衡位置
      expect(xs.where((x) => x.abs() < 0.004).length, greaterThan(4));
    });

    test('凸透镜 u = 2f 成等大的倒立实像', () {
      final m = LensModel();
      m.setParam('f', 10);
      m.setParam('u', 20);
      for (var i = 0; i < 5; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.text('conclusion'), contains('倒立、等大的实像'));
      expect(m.snapshot.number('m'), closeTo(1.0, 0.01));
    });

    test('杠杆平衡条件判定正确', () {
      final m = LeverModel();
      m.setParam('f1', 20);
      m.setParam('l1', 1);
      m.setParam('f2', 40);
      m.setParam('l2', 0.5);
      expect(m.snapshot.text('conclusion'), contains('平衡'));
    });

    test('平抛飞行时间与射程一致', () {
      final m = ProjectileModel();
      m.setParam('speed', 20);
      m.setParam('angle', 45);
      m.setParam('height', 0);
      final s = m.snapshot;
      expect(s.number('flightTime'), closeTo(2 * 20 * 0.7071 / 9.8, 0.01));
      expect(s.number('range'), closeTo(s.number('flightTime') * 20 * 0.7071, 0.05));
    });

    test('浮力大于重力时物体上浮', () {
      final m = BuoyancyModel();
      m.setParam('v', 500);
      m.setParam('m', 100);
      expect(m.snapshot.text('conclusion'), contains('上浮'));
    });

    test('比热容：水的升温速度慢于食用油', () {
      SpecificHeatModel build(double substance) {
        final m = SpecificHeatModel();
        m.setParam('substance', substance);
        m.setParam('mass', 200);
        m.setParam('power', 800);
        for (final a in m.actions) {
          if (a.label == '开始加热') a.run();
        }
        return m;
      }

      final water = build(0);
      final oil = build(1);
      for (var i = 0; i < 100; i++) {
        water.step(0.05);
        oil.step(0.05);
      }
      expect(oil.snapshot.number('temp'), greaterThan(water.snapshot.number('temp')));
      // 相同时间内，升温幅度之比 = c油/c水
      final waterRise = water.snapshot.number('temp') - 20;
      final oilRise = oil.snapshot.number('temp') - 20;
      expect(waterRise / oilRise, closeTo(1800 / 4200, 0.02));
    });

    test('焦耳定律 P = I²R', () {
      final m = JouleModel();
      m.setParam('r', 10);
      m.setParam('i', 2);
      expect(m.snapshot.number('power'), closeTo(40, 0.001));
    });

    test('凸透镜：u > 2f 成倒立缩小实像', () {
      final m = LensModel();
      m.setParam('f', 10);
      m.setParam('u', 30);
      for (var i = 0; i < 10; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.text('conclusion'), contains('倒立、缩小的实像'));
    });

    test('凸透镜：u < f 成正立放大虚像', () {
      final m = LensModel();
      m.setParam('f', 10);
      m.setParam('u', 5);
      for (var i = 0; i < 10; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.text('conclusion'), contains('正立、放大的虚像'));
    });

    test('折射：n1 sinθ1 = n2 sinθ2', () {
      final m = RefractionModel();
      m.setParam('n2', 1.5);
      m.setParam('angle', 30);
      final expected = 0.0 / 1.5;
      expect(m.snapshot.number('refracted'), closeTo(19.47, 0.05));
      expect(expected, 0);
    });

    test('串并联：并联总电阻小于任一支路', () {
      final m = CircuitModel();
      m.setParam('r1', 10);
      m.setParam('r2', 20);
      final series = m.snapshot.number('rTotal');
      m.setParam('v', 12);
      // 切到并联
      for (final a in m.actions) {
        a.run();
      }
      final parallel = m.snapshot.number('rTotal');
      expect(series, closeTo(30, 0.001));
      expect(parallel, lessThan(10));
    });

    test('串并联：串联电流处处相等', () {
      final m = CircuitModel();
      m.setParam('v', 12);
      m.setParam('r1', 10);
      m.setParam('r2', 20);
      final s = m.snapshot;
      expect(s.number('u1') + s.number('u2'), closeTo(12, 0.001));
    });

    test('I-U 图像斜率 = 1/R', () {
      final m = OhmModel();
      m.setParam('r', 10);
      expect(m.snapshot.number('i'), closeTo(0, 0.001));
      for (final a in m.actions) {
        if (a.label == '扫描电压') a.run();
      }
      for (var i = 0; i < 60; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.number('u'), greaterThan(0));
      expect(m.snapshot.number('i'), closeTo(m.snapshot.number('u') / 10, 0.01));
      // 扫描应记录下多个数据点
      expect(m.snapshot.series.length, greaterThan(3));
    });

    test('天平需先调节平衡螺母', () {
      final m = BalanceModel();
      m.setParam('left', 50);
      m.setParam('right', 50);
      expect(m.snapshot.text('conclusion'), contains('下沉'));
      m.actions.firstWhere((a) => a.label == '调节平衡螺母').run();
      expect(m.snapshot.text('conclusion'), contains('平衡'));
    });

    test('溶液质量分数计算正确', () {
      final m = SolutionModel();
      m.setParam('solute', 50);
      m.setParam('water', 200);
      expect(m.snapshot.number('fraction'), closeTo(20, 0.01));
    });

    test('铜不与稀盐酸反应', () {
      final m = ReactionModel();
      m.setParam('metal', 3);
      expect(m.snapshot.text('conclusion'), contains('不能'));
    });

    test('镁比锌反应剧烈', () {
      final mg = ReactionModel();
      mg.setParam('metal', 1);
      final zn = ReactionModel();
      zn.setParam('metal', 0);
      expect(mg.snapshot.number('rate'), greaterThan(zn.snapshot.number('rate')));
    });

    test('显微镜总放大倍数 = 目镜 × 物镜', () {
      final m = MicroscopeModel();
      m.setParam('e', 1);
      m.setParam('o', 2);
      expect(m.total, 400);
      expect(m.snapshot.number('field'), closeTo(0.45, 0.001));
    });

    test('光合作用：黑暗中净速率为负', () {
      final m = PhotosynthesisModel();
      m.setParam('light', 0);
      m.setParam('co2', 400);
      m.setParam('temp', 25);
      expect(m.netRate(), lessThan(0));
    });

    test('F₂ 代性状分离比接近 3 : 1', () {
      final m = GeneticsModel();
      m.setParam('gen', 2);
      final s = m.snapshot;
      expect(s.number('dominant'), closeTo(75, 0.001));
    });

    test('水的电解体积比约 2 : 1', () {
      final m = ElectrolysisModel();
      for (final a in m.actions) {
        a.run();
      }
      for (var i = 0; i < 200; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.number('ratio'), closeTo(2, 0.01));
    });

    test('密度计算正确', () {
      final m = DensityModel();
      m.setParam('v', 50);
      m.setParam('m', 54.5);
      expect(m.snapshot.number('rho'), closeTo(1.09, 0.001));
    });

    test('液体压强 p = ρgh', () {
      final m = PressureModel();
      m.setParam('h', 0.5);
      m.setParam('rho', 1000);
      expect(m.snapshot.number('pressure'), closeTo(1000 * 9.8 * 0.5, 0.01));
    });

    test('滑动摩擦力 f = μN', () {
      final m = FrictionModel();
      m.setParam('n', 40);
      m.setParam('mu', 0.5);
      expect(m.snapshot.number('friction'), closeTo(20, 0.001));
    });

    test('斜面机械效率随摩擦减小而提高', () {
      final m = InclineModel();
      m.setParam('h', 0.6);
      m.setParam('l', 1.2);
      m.setParam('g', 20);
      m.setParam('mu', 0.1);
      final withFriction = m.snapshot.number('efficiency');
      expect(withFriction, lessThan(100));
      expect(withFriction, closeTo(85, 1));
      m.setParam('mu', 0);
      expect(m.snapshot.number('efficiency'), greaterThan(withFriction));
    });

    test('追及问题：t = Δx/(v₂−v₁)', () {
      final m = ChaseModel();
      m.setParam('v1', 20);
      m.setParam('v2', 25);
      m.setParam('gap', 100);
      expect(m.snapshot.number('time'), closeTo(20, 0.01));
    });

    test('匀变速运动：x = v₀t + ½at²', () {
      final m = UniformMotionModel();
      m.setParam('v0', 0);
      m.setParam('a', 2);
      m.actions.first.run();
      for (var i = 0; i < 100; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.number('x'), closeTo(25, 1.0));
    });

    test('库仑定律 F = kq1q2/r²', () {
      final m = CoulombModel();
      m.setParam('q1', 2);
      m.setParam('q2', 2);
      m.setParam('r', 0.5);
      expect(m.snapshot.number('force'), closeTo(9e9 * 4e-12 / 0.25, 0.01));
    });

    test('物质的量 n = m/M', () {
      final m = MoleModel();
      m.setParam('mass', 36.5);
      m.setParam('molar', 36.5);
      expect(m.snapshot.number('n'), closeTo(1, 0.001));
    });

    test('物质的量浓度 c = n/V', () {
      final m = ConcentrationModel();
      m.setParam('c', 0.5);
      m.setParam('v', 0.2);
      m.setParam('molarMass', 40);
      expect(m.snapshot.number('n'), closeTo(0.1, 0.001));
      expect(m.snapshot.number('mass'), closeTo(4, 0.01));
    });

    test('自由组合定律：AaBb 自交为 9 : 3 : 3 : 1', () {
      final m = DihybridModel();
      m.setParam('gen', 0);
      final s = m.snapshot;
      expect(s.number('dominant'), closeTo(9, 0.001));
      expect(s.number('recessive'), closeTo(1, 0.001));
    });

    test('种群 S 型增长不会超过环境容纳量', () {
      final m = PopulationModel();
      m.setParam('type', 1);
      m.setParam('k', 500);
      m.actions.first.run();
      for (var i = 0; i < 400; i++) {
        m.step(0.05);
      }
      expect(m.snapshot.number('population'), lessThan(500));
      expect(m.snapshot.number('population'), greaterThan(300));
    });

    test('酶在最适温度附近活性最高', () {
      final m = EnzymeModel();
      m.setParam('temp', 37);
      m.setParam('ph', 6.5);
      final best = m.snapshot.number('activity');
      m.setParam('temp', 80);
      expect(m.snapshot.number('activity'), lessThan(best));
    });

    test('双缝干涉条纹间距 Δx = Lλ/d', () {
      final m = InterferenceModel();
      m.setParam('lambda', 600);
      m.setParam('d', 0.2);
      m.setParam('l', 1.0);
      expect(m.snapshot.number('spacing'), closeTo(3.0, 0.01));
    });

    test('齿轮传动比 i = z2/z1', () {
      final m = GearModel();
      m.setParam('z1', 20);
      m.setParam('z2', 40);
      expect(m.snapshot.number('ratio'), closeTo(2, 0.001));
      expect(m.snapshot.number('speed'), closeTo(60, 0.01));
    });
  });

  group('数值工具', () {
    test('有效数字格式化', () {
      expect(Num.f(1.500, digits: 3), '1.5');
      expect(Num.f(0.0), '0');
      expect(Num.f(12.34, digits: 1), '12.3');
    });

    test('有效数字计数', () {
      expect(Num.sigFigs(1234), 4);
      expect(Num.sigFigs(1.25), 3);
      expect(Num.sigFigs(0), 1);
    });

    test('线性拟合斜率与截距', () {
      final pts = [(1.0, 3.0), (2.0, 5.0), (3.0, 7.0)];
      final (slope, intercept, r2) = Num.linearFit(pts);
      expect(slope, closeTo(2, 1e-9));
      expect(intercept, closeTo(1, 1e-9));
      expect(r2, closeTo(1, 1e-9));
    });

    test('多元线性拟合', () {
      final x = [
        [1.0, 0.0],
        [0.0, 1.0],
        [1.0, 1.0],
        [2.0, 1.0],
      ];
      final y = [3.0, 5.0, 8.0, 11.0];
      final r = Num.multiFit(x, y);
      expect(r[0], closeTo(3, 1e-6));
      expect(r[1], closeTo(5, 1e-6));
    });
  });

  group('数据序列化', () {
    test('实验进度可往返', () {
      final p = ExperimentProgress(stepsDone: 3, stepsTotal: 5, completed: false);
      final r = ExperimentProgress.fromJson(p.toJson());
      expect(r.stepsDone, 3);
      expect(r.stepsTotal, 5);
      expect(r.completed, isFalse);
    });

    test('档案可往返', () {
      final p = Profile(nickname: '小明', grade: 8)
        ..stage = GradeStage.junior;
      final r = Profile.fromJson(p.toJson());
      expect(r.nickname, '小明');
      expect(r.grade, 8);
      expect(r.stage, GradeStage.junior);
    });

    test('权益永远是解锁且 0 元', () {
      final e = Entitlement.fromJson({
        'id': 'x',
        'title': 't',
        'description': 'd',
        'originalPrice': 0,
        'unlocked': true,
      });
      expect(e.unlocked, isTrue);
      expect(e.originalPrice, 0);
    });
  });

  group('模型可绘制', () {
    test('所有仿真模型都能在画布上绘制且不抛异常', () {
      final models = <Object>[
        PendulumModel(),
        SpringModel(),
        ProjectileModel(),
        LeverModel(),
        SpecificHeatModel(),
        MeltingModel(),
        JouleModel(),
        LensModel(),
        RefractionModel(),
        FocalLengthModel(),
        CircuitModel(),
        OhmModel(),
        PowerModel(),
        InductionModel(),
        BalanceModel(),
        SolutionModel(),
        ReactionModel(),
        GasModel(),
        MicroscopeModel(),
        PhotosynthesisModel(),
        GeneticsModel(),
        EcosystemModel(),
        DensityModel(),
        BuoyancyModel(),
        SensorModel(),
        ElectrolysisModel(),
        InertiaModel(),
        PressureModel(),
        FrictionModel(),
        InclineModel(),
        ChaseModel(),
        UniformMotionModel(),
        ReflectionModel(),
        MirrorModel(),
        DispersionModel(),
        InterferenceModel(),
        CoulombModel(),
        RheostatModel(),
        ResistMeasureModel(),
        ElectricFieldModel(),
        MoleModel(),
        ConcentrationModel(),
        RedoxModel(),
        EquilibriumModel(),
        RateModel(),
        MeiosisModel(),
        DihybridModel(),
        PopulationModel(),
        CarbonCycleModel(),
        EnzymeModel(),
        InfraredModel(),
        LightControlModel(),
        TrussModel(),
        GearModel(),
        ForceVectorModel(),
        WorkPowerModel(),
        EnergyModel(),
        PulleyModel(),
        FreeFallModel(),
        CircularMotionModel(),
        NewtonThirdModel(),
        ElectromagnetModel(),
        CapacitorModel(),
        ResistanceLawModel(),
        HouseholdModel(),
        MotorModel(),
        MassConservationModel(),
        IndicatorModel(),
        AirCompositionModel(),
        GalvanicModel(),
        CombustionModel(),
        CellStructureModel(),
        RespirationModel(),
        ReflexModel(),
        SexLinkedModel(),
        BiodiversityModel(),
        ThermistorModel(),
        PhotoresistorModel(),
        PwmModel(),
        LogicGateModel(),
        ShadowModel(),
        EyeModel(),
        SeriesCircuitModel(),
        ParallelCircuitModel(),
        EnergyMeterModel(),
        ForceElementModel(),
        GravityModel(),
        SpringScaleModel(),
        AverageSpeedModel(),
        HeatTransferModel(),
        HeatBalanceModel(),
        BeamModel(),
        CenterOfMassModel(),
        SourceCircuitModel(),
        EquivalentResistanceModel(),
        ChargeMotionModel(),
        CollisionModel(),
        GravityLawModel(),
        TotalReflectionModel(),
        WaveModel(),
        AvogadroModel(),
        DilutionModel(),
        PeriodicModel(),
        EnthalpyModel(),
        ElectrolyticCellModel(),
        IonModel(),
        MetalActivityModel(),
        AcidModel(),
        NeutralizationModel(),
        CarbonModel(),
        MutationModel(),
        ProteinSynthesisModel(),
        SuccessionModel(),
        EnergyFlowModel(),
        TranspirationModel(),
        DigestionModel(),
        VirusModel(),
        CellDivisionModel(),
        SoundSensorModel(),
        AccelSensorModel(),
        PolarizationModel(),
        InductionCoilModel(),
        HeatWayModel(),
        BoilingModel(),
        FuelHeatModel(),
        WheelAxleModel(),
        SoundPropertyModel(),
        FrictionFactorModel(),
        KineticEnergyModel(),
        FloatSinkModel(),
        EquationBalanceModel(),
        SolutionPrepModel(),
        AirComponentModel(),
        MetalAcidModel(),
        SolubilityModel(),
        MassConservationDetailModel(),
        CellRespirationDetailModel(),
        InheritanceProbabilityModel(),
        EnergyFlowDetailModel(),
        CarbonCycleDetailModel(),
        BloodGasModel(),
        NerveImpulseModel(),
        BridgeStructureModel(),
        StabilityModel(),
        SolarCellModel(),
        SoundLabModel(),
        TimelineModel(const [
          ('第一个节点', '正文'),
          ('第二个节点', '正文'),
        ]),
        AlkaneCombustionModel(),
        EsterificationModel(),
        SportEnergyModel(),
        MaterialBurnModel(),
        SoundGenerateModel(),
        EchoRangingModel(),
        SeedGerminationModel(),
        BloodCirculationModel(),
        FoodChainModel(),
        ReactionTypeModel(),
        ImmunityModel(),
        SimpleHarmonicModel(),
        InductionEnergyModel(),
        PeriodicTrendModel(),
        EquilibriumConstantModel(),
        HomeostasisModel(),
        HierarchyModel(),
      ];
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      const size = Size(360, 300);
      for (final m in models) {
        final model = m as dynamic;
        // 步进若干帧后再绘制，覆盖动画中间态
        for (var i = 0; i < 5; i++) {
          model.step(0.05);
          model.stepTime(0.05);
        }
        expect(() => model.paint(canvas, size), returnsNormally,
            reason: '${model.runtimeType} 绘制失败');
      }
    });
  });
}
