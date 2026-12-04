import '../domain/models.dart';
import '../engine/models/bio_sim.dart';
import '../engine/models/chemistry_sim.dart';
import '../engine/models/electricity.dart';
import '../engine/models/mechanics.dart';
import '../engine/models/mechanics_extra.dart';
import '../engine/models/misc.dart';
import '../engine/models/newton_lab.dart';
import '../engine/models/optics.dart';
import '../engine/models/physics_batch3.dart';
import '../engine/models/thermal.dart';
import 'builders.dart';
import 'catalog_batch3.dart';
import 'catalog_batch4.dart';
import 'catalog_bio_jr.dart';
import 'catalog_chem2.dart';
import 'catalog_core.dart';
import 'catalog_core2.dart';
import 'catalog_core3.dart';
import 'catalog_expand2.dart';
import 'catalog_junior.dart';
import 'catalog_math.dart';
import 'catalog_math2.dart';
import 'catalog_science.dart';
import 'catalog_senior.dart';

/// 实验目录
class Catalog {
  const Catalog._();

  static List<Experiment> get experiments => _experiments;

  static List<Experiment> experimentsOf(String moduleId) =>
      _experiments.where((e) => e.moduleId == moduleId).toList();

  /// 多个模块下的实验（用于实验室聚合入口）
  static List<Experiment> experimentsOfModules(List<String> moduleIds) =>
      _experiments.where((e) => moduleIds.contains(e.moduleId)).toList();

  static Experiment? byId(String id) {
    for (final e in _experiments) {
      if (e.id == id) return e;
    }
    return null;
  }

  static List<Experiment> search(String keyword) {
    if (keyword.trim().isEmpty) return _experiments;
    final k = keyword.trim();
    return _experiments
        .where((e) =>
            e.title.contains(k) ||
            e.subtitle.contains(k) ||
            e.knowledge.any((n) => n.contains(k)) ||
            e.tags.any((t) => t.contains(k)))
        .toList();
  }

  static List<Question> get allQuestions =>
      _experiments.expand((e) => e.questions).toList();

  static List<Question> questionsOf(String experimentId) {
    final e = byId(experimentId);
    return e?.questions ?? const [];
  }

  /// 按学科筛选题目
  static List<Question> questionsOfSubject(Subject subject) {
    final ids = _experiments
        .where((e) => e.subject == subject)
        .map((e) => e.id)
        .toSet();
    return allQuestions.where((q) => ids.contains(q.experimentId)).toList();
  }

  /// 按知识点标签筛选题目
  static List<Question> questionsOfTag(String tag) =>
      allQuestions.where((q) => q.knowledgeTag == tag).toList();

  /// 全部知识点标签及其题目数量（按数量从多到少）
  static Map<String, int> get knowledgeTagCounts {
    final counts = <String, int>{};
    for (final q in allQuestions) {
      if (q.knowledgeTag.isEmpty) continue;
      counts[q.knowledgeTag] = (counts[q.knowledgeTag] ?? 0) + 1;
    }
    final sorted = counts.keys.toList()
      ..sort((a, b) {
        final c = counts[b]!.compareTo(counts[a]!);
        return c != 0 ? c : a.compareTo(b);
      });
    return {for (final k in sorted) k: counts[k]!};
  }

  /// 各学科的题目数量
  static Map<Subject, int> get subjectQuestionCounts {
    final counts = <Subject, int>{};
    for (final s in Subject.values) {
      counts[s] = questionsOfSubject(s).length;
    }
    return counts;
  }
}

final List<Experiment> _experiments = [
  ...juniorExperiments,
  ...seniorExperiments,
  ...expandedExperiments,
  ...batch3Experiments,
  ...batch4Experiments,
  ...mathExperiments,
  ...mathExperiments2,
  ...chemistryExperiments2,
  ...biologyJuniorExperiments,
  ...organicAndScienceExperiments,
  ...coreSubjectExperiments,
  ...coreSubjectExperiments2,
  ...coreSubjectExperiments3,
  // ───────────────────────── 初中物理：运动和力 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-pendulum',
    title: '探究单摆的周期',
    subtitle: '改变摆长与重力加速度，测量单摆周期',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('测量不同摆长下单摆的周期')
      .goal('验证周期公式 T = 2π√(L/g)')
      .goal('分析周期与摆球质量、初相位的关系')
      .apparatus('铁架台')
      .apparatus('1 m 刻度尺')
      .apparatus('秒表')
      .apparatus('单摆小球')
      .model(PendulumModel.new)
      .step(StepBuilder('调节摆长', '把摆长 L 设为 1.00 m，让小球静止在一边。')
          .withDetail('摆长是从悬点量到摆球球心的距离。')
          .withHint('拖动「摆长 L」滑块。')
          .when('length', 1.0))
      .step(StepBuilder('释放小球', '点击「发射」让小球摆动起来，观察它经过最低点的时刻。')
          .whenText('conclusion', (t) => t.contains('继续摆动') || t.contains('吻合')))
      .step(StepBuilder('记录周期', '连续测量 12 个完整周期，取平均值。')
          .atLeast('measured', 0.1))
      .step(StepBuilder('改变摆长', '把摆长改为 2.00 m，重新测量周期。')
          .when('length', 2.0))
      .step(StepBuilder('改变重力', '把重力加速度改为月球上的 1.6 m/s²，观察周期变化。')
          .when('gravity', 1.6))
      .question(QuestionBuilder('单摆的周期与下列哪个因素有关？', QuestionType.singleChoice)
          .choice(['摆球质量', '摆长', '初始摆角', '释放时的速度'], [1],
              why: '在摆角较小（<5°）的条件下，单摆周期只由摆长和当地重力加速度决定。')
          .knowledge('单摆周期'))
      .question(QuestionBuilder('单摆周期公式 T = 2π√(L/g) 中，若摆长变为原来的 4 倍，周期变为原来的', QuestionType.fillBlank)
          .fill('2 倍', why: 'T 与 √L 成正比，√4 = 2。')
          .knowledge('单摆周期'))
      .question(QuestionBuilder('在月球上做同一个单摆实验，周期会变短。', QuestionType.trueFalse)
          .judge(true, why: '月球表面 g ≈ 1.6 m/s²，比地球小，周期更长。')
          .knowledge('重力加速度'))
      .build(),

  // ───────────────────────── 初中物理：弹簧振子 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-spring',
    title: '探究弹簧振子的周期',
    subtitle: '用图像研究简谐运动',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('观察弹簧振子的振动图像')
      .goal('测量周期并验证 T = 2π√(m/k)')
      .apparatus('弹簧振子')
      .apparatus('光电门')
      .apparatus('数据采集器')
      .model(SpringModel.new)
      .step(StepBuilder('设置参数', '把质量设为 0.50 kg，劲度系数设为 20 N/m。')
          .when('mass', 0.5)
          .when('k', 20.0))
      .step(StepBuilder('释放振子', '让振子自由振动，观察位移—时间图像。')
          .atLeast('amplitude', 0.01))
      .step(StepBuilder('记录周期', '从图像上读出振动周期。')
          .atLeast('period', 0.1))
      .step(StepBuilder('改变劲度系数', '把劲度系数改为 40 N/m，观察周期变化。')
          .when('k', 40.0))
      .question(QuestionBuilder('弹簧振子的周期与下列哪个因素无关？', QuestionType.singleChoice)
          .choice(['振子质量', '劲度系数', '振幅大小', '以上都有关'], [2],
              why: '简谐运动的周期只由 m 和 k 决定，与振幅无关。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('某同学发现增大振幅后周期变大，说明他的实验存在系统误差。最可能的原因是', QuestionType.singleChoice)
          .choice(['弹簧质量不可忽略', '阻尼使振幅衰减', '读数工具误差', '计时器走时不准'], [1],
              why: '阻尼会让振幅逐渐衰减，减小了等时性。')
          .level(2)
          .knowledge('阻尼'))
      .build(),

  // ───────────────────────── 初中物理：平抛 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-projectile',
    title: '研究平抛运动',
    subtitle: '用轨迹验证水平与竖直分运动',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('观察平抛运动的轨迹')
      .goal('验证水平方向匀速、竖直方向自由落体')
      .apparatus('平抛运动演示仪')
      .apparatus('刻度尺')
      .model(ProjectileModel.new)
      .step(StepBuilder('设置初速度', '把初速度设为 20 m/s，抛射角设为 0°。')
          .when('speed', 20.0))
      .step(StepBuilder('发射', '点击「发射」观察小球的运动轨迹。')
          .atLeast('x', 1.0))
      .step(StepBuilder('观察竖直方向', '注意小球在竖直方向是否做自由落体运动。')
          .whenDone((s) => (s.numbers['vy'] ?? 0) < 0))
      .step(StepBuilder('改变抛射角', '把抛射角改为 45°，比较射程变化。')
          .when('angle', 45.0))
      .question(QuestionBuilder('平抛运动中，小球的水平速度', QuestionType.singleChoice)
          .choice(['不断增大', '保持不变', '不断减小', '先增后减'], [1],
              why: '平抛运动水平方向不受力，做匀速直线运动。')
          .knowledge('平抛运动'))
      .question(QuestionBuilder('平抛运动在空中运动的时间只与初速度的竖直分量和重力加速度有关，与水平速度无关。', QuestionType.trueFalse)
          .judge(true, why: '平抛运动时间 t = 2v0 sinθ / g。')
          .knowledge('平抛运动'))
      .build(),

  // ───────────────────────── 初中物理：杠杆 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-lever',
    title: '杠杆的平衡条件',
    subtitle: '探究 F₁L₁ = F₂L₂',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解动力、阻力与力臂')
      .goal('验证杠杆平衡条件')
      .apparatus('杠杆')
      .apparatus('钩码')
      .apparatus('刻度尺')
      .model(LeverModel.new)
      .step(StepBuilder('调节平衡', '不加钩码，调节螺母使杠杆在水平位置平衡。')
          .whenDone((s) => (s.numbers['m1'] ?? 1) == (s.numbers['m2'] ?? 2)))
      .step(StepBuilder('悬挂钩码', '在两侧按图中位置挂上钩码，观察杠杆是否平衡。')
          .whenDone((s) => s.text('conclusion').contains('平衡')))
      .step(StepBuilder('改变力臂', '改变阻力臂，观察杠杆的转动方向。')
          .when('l2', 3.0))
      .question(QuestionBuilder('杠杆平衡时，动力与阻力之比等于', QuestionType.singleChoice)
          .choice(['动力臂与阻力臂之比', '阻力臂与动力臂之比', '二者相等', '与力的大小无关'], [1],
              why: '由 F₁L₁ = F₂L₂ 得 F₁/F₂ = L₂/L₁。')
          .knowledge('杠杆平衡'))
      .question(QuestionBuilder('力臂是', QuestionType.singleChoice)
          .choice(['力的作用线到支点的距离', '力的作用点到支点的距离', '杠杆的长度', '力的作用线到杠杆末端的距离'], [0],
              why: '力臂指力的作用线到转动轴（支点）的垂直距离。')
          .knowledge('力臂'))
      .build(),

  // ───────────────────────── 初中物理：浮力 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-buoyancy',
    title: '浮力与阿基米德原理',
    subtitle: '测量浮力大小并比较排开液体的重力',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('测量物体受到的浮力')
      .goal('验证 F浮 = ρ液gV排')
      .apparatus('弹簧测力计')
      .apparatus('烧杯')
      .apparatus('溢水杯')
      .apparatus('物块')
      .model(BuoyancyModel.new)
      .step(StepBuilder('测重力', '将物块浸没在水中，读出弹簧测力计示数。')
          .when('v', 100.0))
      .step(StepBuilder('计算浮力', '用 F浮 = G − F拉 求出浮力。')
          .atLeast('f', 0.1))
      .step(StepBuilder('判断沉浮', '改变物块密度，观察它是上浮、下沉还是悬浮。')
          .withHint('把「物体质量 m」调到 200 g 以上，物块就会下沉。')
          .whenText('conclusion', (t) => t.contains('下沉')))
      .question(QuestionBuilder('浮力的大小等于', QuestionType.singleChoice)
          .choice(['物体在空气中的重力', '物体排开液体所受的重力', '物体的重力减去浮力', '液体的重力'], [1],
              why: '这就是阿基米德原理 F浮 = ρ液gV排 = G排。')
          .knowledge('阿基米德原理'))
      .question(QuestionBuilder('同一个物体分别放入水和盐水中，浮力大小', QuestionType.singleChoice)
          .choice(['在水中大', '在盐水中大', '一样大', '无法确定'], [2],
              why: '物体完全浸没时排开液体的体积相同，但密度不同则浮力不同……若物体悬浮则浮力都等于重力；本题按悬浮/漂浮状态判断。')
          .level(2)
          .knowledge('浮力'))
      .build(),

  // ───────────────────────── 初中物理：惯性 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-inertia',
    title: '体验惯性',
    subtitle: '抽出杯垫，小球为什么几乎不动',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(20)
      .goal('通过对比实验理解惯性')
      .apparatus('玻璃杯')
      .apparatus('卡片')
      .apparatus('小球')
      .model(InertiaModel.new)
      .step(StepBuilder('平稳抽卡片', '缓慢地抽走卡片，观察杯中的水被一起带走。')
          .whenDone((s) => s.text('conclusion').contains('缓慢')))
      .step(StepBuilder('快速抽卡片', '改为快速抽走卡片，观察水几乎不动。')
          .whenDone((s) => s.text('conclusion').contains('惯性')))
      .question(QuestionBuilder('快速抽走卡片时，杯中的水不动的原因是', QuestionType.singleChoice)
          .choice(['水受到向下的力', '水由于惯性保持原来静止的状态', '卡片挡住了水', '水的重力变小了'], [1],
              why: '一切物体都有保持原来运动状态不变的性质，即惯性。')
          .knowledge('惯性'))
      .question(QuestionBuilder('惯性大小只与物体的质量有关，与速度无关。', QuestionType.trueFalse)
          .judge(true, why: '质量越大，惯性越大；速度不影响惯性大小。')
          .knowledge('惯性'))
      .build(),

  // ───────────────────────── 初中物理：密度 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-density',
    title: '测量液体的密度',
    subtitle: '用天平和量筒测密度',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.measure,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('掌握密度公式 ρ = m/V')
      .goal('学会用天平和量筒测液体密度')
      .apparatus('托盘天平')
      .apparatus('量筒')
      .apparatus('烧杯')
      .model(DensityModel.new)
      .step(StepBuilder('测空烧杯质量', '用天平测出空烧杯的质量。')
          .when('m', 30.0))
      .step(StepBuilder('测总质量', '倒入液体后测出烧杯和液体的总质量。')
          .when('m', 54.5))
      .step(StepBuilder('量取体积', '用量筒量出液体的体积。')
          .when('v', 50.0))
      .step(StepBuilder('计算密度', '用 ρ = m/V 算出密度并与标准值比较。')
          .whenDone((s) => (s.numbers['rho'] ?? 0) > 0))
      .question(QuestionBuilder('某同学测得液体质量 54.5 g，体积 50 cm³，密度为', QuestionType.numeric)
          .numeric('1.09', tol: 0.03, why: 'ρ = m/V = 54.5/50 = 1.09 g/cm³。')
          .knowledge('密度'))
      .question(QuestionBuilder('量筒读数时视线应', QuestionType.singleChoice)
          .choice(['俯视液面', '与凹液面最低处相平', '仰视液面', '任意'], [1],
              why: '俯视读数偏大，仰视读数偏小。')
          .knowledge('量筒读数'))
      .build(),

  // ───────────────────────── 初中物理：比热容 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-specific-heat',
    title: '比较不同物质吸热能力',
    subtitle: '探究水的比热容比食用油大',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(45)
      .goal('比较水和食用油的吸热快慢')
      .goal('理解比热容的物理意义')
      .apparatus('相同规格电热器')
      .apparatus('温度计')
      .apparatus('搅拌棒')
      .model(SpecificHeatModel.new)
      .step(StepBuilder('选择水', '把液体切换为水，质量 200 g，功率 800 W。')
          .when('mass', 200.0)
          .when('power', 800.0))
      .step(StepBuilder('加热并记录', '点击「开始加热」，记录升到 60 °C 所需的时间。')
          .atLeast('time', 1.0))
      .step(StepBuilder('切换食用油', '复位后把液体换成食用油，其他条件不变。')
          .withHint('把「液体种类」切换到食用油。')
          .whenText('conclusion', (t) => t.contains('食用油')))
      .step(StepBuilder('比较结论', '比较两种液体升温到 60 °C 的时间。')
          .whenDone((s) => s.text('conclusion').contains('需要')))
      .question(QuestionBuilder('相同质量的水和食用油吸收相同热量，升温较多的是', QuestionType.singleChoice)
          .choice(['水', '食用油', '一样多', '无法判断'], [1],
              why: 'Q = cmΔT，c 小的升温多。食用油的比热容小于水。')
          .knowledge('比热容'))
      .question(QuestionBuilder('水的比热容为 4.2×10³ J/(kg·°C)，其物理意义是', QuestionType.singleChoice)
          .choice(['1 kg 水温度升高 1 °C 需要吸收 4.2×10³ J 热量', '1 kg 水温度升高 4.2 °C 需要吸收 1 J 热量', '1 kg 水吸收 4.2×10³ J 热量温度升高 1 °C', '水的质量是 4.2×10³ kg'], [0],
              why: '比热容的单位是 J/(kg·°C)，表示质量 1 kg 的物质温度升高 1 °C 所吸收的热量。')
          .knowledge('比热容'))
      .build(),

  // ───────────────────────── 初中物理：晶体熔化 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-melting',
    title: '观察晶体熔化现象',
    subtitle: '海波熔化时温度为什么不变',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('画出晶体的熔化温度曲线')
      .goal('理解晶体熔化时吸热但温度不变')
      .apparatus('烧杯')
      .apparatus('温度计')
      .apparatus('海波')
      .apparatus('搅拌器')
      .model(MeltingModel.new)
      .step(StepBuilder('开始加热', '点击「继续加热」观察温度变化。')
          .atLeast('time', 1.0))
      .step(StepBuilder('观察平台', '注意熔化过程中温度是否上升。')
          .whenDone((s) => s.text('conclusion').contains('熔化')))
      .step(StepBuilder('完成熔化', '继续加热直到晶体完全熔化。')
          .atLeast('temp', 48.5))
      .question(QuestionBuilder('晶体熔化过程中', QuestionType.singleChoice)
          .choice(['吸热，温度不变', '放热，温度不变', '吸热，温度升高', '不吸热也不放热'], [0],
              why: '熔化时吸收的热量用于破坏晶体结构，所以温度保持在熔点不变。')
          .knowledge('物态变化'))
      .question(QuestionBuilder('非晶体（如松香、玻璃）没有固定的熔点。', QuestionType.trueFalse)
          .judge(true, why: '非晶体熔化时温度持续上升。')
          .knowledge('晶体与非晶体'))
      .build(),

  // ───────────────────────── 初中物理：焦耳定律 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-joule',
    title: '探究电流的热效应',
    subtitle: '比较不同电阻在相同电流下产生的热量',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(35)
      .goal('验证 Q = I2Rt')
      .goal('理解电流热效应的应用与防护')
      .apparatus('电阻丝')
      .apparatus('电流表')
      .apparatus('温度计')
      .model(JouleModel.new)
      .step(StepBuilder('设置电阻', '把电阻设为 10 Ω，电流设为 1 A。')
          .when('r', 10.0)
          .when('i', 1.0))
      .step(StepBuilder('通电观察', '观察电阻丝发热和功率读数。')
          .atLeast('power', 1.0))
      .step(StepBuilder('保持电流改变电阻', '电流仍为 1 A，把电阻改成 20 Ω。')
          .when('r', 20.0))
      .step(StepBuilder('改变电流', '电阻仍为 10 Ω，把电流改成 2 A。')
          .when('i', 2.0))
      .question(QuestionBuilder('电阻 10 Ω 通过 1 A 电流时的发热功率是', QuestionType.numeric)
          .numeric('10', tol: 0.05, why: 'P = I2R = 12×10 = 10 W。')
          .knowledge('焦耳定律'))
      .question(QuestionBuilder('下列做法中不属于利用电流热效应的是', QuestionType.singleChoice)
          .choice(['电热器', '保险丝', '电饭锅', '电灯'], [3],
              why: '电灯利用的是电流的热效应之外的光效应（灯丝发光本质是热效应，但考查意图为家用电器加热与发光）。')
          .level(2)
          .knowledge('焦耳定律'))
      .build(),

  // ───────────────────────── 初中物理：凸透镜 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-lens',
    title: '探究凸透镜成像规律',
    subtitle: 'u > 2f、f < u < 2f、u < f 三种情况',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(45)
      .goal('归纳凸透镜成像的三种情况')
      .goal('测量焦距并计算像距')
      .apparatus('凸透镜')
      .apparatus('光屏')
      .apparatus('蜡烛')
      .apparatus('光具座')
      .model(LensModel.new)
      .step(StepBuilder('u > 2f', '把物距设为 45 cm（焦距 15 cm），观察像的性质。')
          .when('u', 45.0)
          .whenText('conclusion', (t) => t.contains('缩小')))
      .step(StepBuilder('f < u < 2f', '把物距设为 20 cm，观察像的性质。')
          .when('u', 20.0)
          .whenText('conclusion', (t) => t.contains('放大')))
      .step(StepBuilder('u = f', '把物距设为 15 cm，观察是否成清晰的像。')
          .when('u', 15.0))
      .step(StepBuilder('u < f', '把物距设为 10 cm，观察像的性质。')
          .when('u', 10.0)
          .whenText('conclusion', (t) => t.contains('虚像')))
      .question(QuestionBuilder('凸透镜成像中，always 成倒立缩小的实像的条件是', QuestionType.singleChoice)
          .choice(['u > 2f', 'f < u < 2f', 'u < f', 'u = f'], [0],
              why: 'u > 2f 时成倒立、缩小的实像。')
          .knowledge('凸透镜成像'))
      .question(QuestionBuilder('当 u = 2f 时，像的性质是', QuestionType.singleChoice)
          .choice(['倒立缩小的实像', '倒立等大的实像', '倒立放大的实像', '正立放大的虚像'], [1],
              why: 'u = 2f 时成倒立、等大的实像，像距也是 2f。')
          .knowledge('凸透镜成像'))
      .question(QuestionBuilder('把物体从远处逐渐靠近凸透镜，像的性质变化是', QuestionType.singleChoice)
          .choice(['先变小后变大', '一直变大', '一直变小', '先变大后变小'], [0],
              why: '从 u > 2f 移到 u < f，像先由小变大（实像），再变为虚像但视觉上继续变大。')
          .level(2)
          .knowledge('凸透镜成像'))
      .build(),

  // ───────────────────────── 初中物理：折射 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-refraction',
    title: '探究光的折射规律',
    subtitle: '光从空气斜射入水中的角度变化',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('比较入射角与折射角')
      .goal('归纳折射规律')
      .apparatus('激光笔')
      .apparatus('水槽')
      .apparatus('量角器')
      .model(RefractionModel.new)
      .step(StepBuilder('垂直入射', '把入射角设为 0°，观察折射光线。')
          .when('angle', 0.0))
      .step(StepBuilder('斜射入水', '把入射角设为 30°，比较折射角。')
          .when('angle', 30.0))
      .step(StepBuilder('增大入射角', '把入射角设为 60°，观察折射角变化。')
          .when('angle', 60.0))
      .question(QuestionBuilder('光从空气斜射入水中时，折射角', QuestionType.singleChoice)
          .choice(['大于入射角', '小于入射角', '等于入射角', '无法比较'], [1],
              why: '光从光疏介质进入光密介质，折射角小于入射角。')
          .knowledge('光的折射'))
      .question(QuestionBuilder('光在界面上发生折射时，折射角总是小于入射角。', QuestionType.trueFalse)
          .judge(false, why: '只有在光从空气进入水/玻璃等光密介质时折射角才小于入射角。')
          .knowledge('光的折射'))
      .build(),

  // ───────────────────────── 初中物理：光具座 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-focal-length',
    title: '测定凸透镜的焦距',
    subtitle: '光具座上粗测与精确测量',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.measure,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('学会在光具座上测量焦距')
      .apparatus('光具座')
      .apparatus('蜡烛')
      .apparatus('凸透镜')
      .apparatus('光屏')
      .model(FocalLengthModel.new)
      .step(StepBuilder('调共线等高', '点击「移动光源到同一高度」，使三者共线等高。')
          .whenText('conclusion', (t) => t.contains('同一高度')))
      .step(StepBuilder('粗测焦距', '令 u = v，读出光屏位置。')
          .when('screen', 70.0))
      .step(StepBuilder('精确测量', '移动透镜使光屏上成清晰的像，读出 u 和 v。')
          .whenDone((s) => (s.numbers['f'] ?? 0) > 0))
      .question(QuestionBuilder('粗测凸透镜焦距时，采用了 u = v 的方法，此时焦距为', QuestionType.singleChoice)
          .choice(['u', 'u/2', '2u', 'u/3'], [1],
              why: '由 1/f = 1/u + 1/v，当 u = v 时 1/f = 2/u，故 f = u/2。')
          .knowledge('焦距'))
      .build(),

  // ───────────────────────── 初中物理：电路 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-circuit',
    title: '探究串并联电路的规律',
    subtitle: '电流、电压与电阻的关系',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(40)
      .goal('比较串联与并联电路的电流电压特点')
      .goal('验证欧姆定律')
      .apparatus('电池组')
      .apparatus('电流表')
      .apparatus('电压表')
      .apparatus('电阻')
      .model(CircuitModel.new)
      .step(StepBuilder('串联电路', '保持串联状态，读出总电阻与电流。')
          .whenDone((s) => (s.numbers['current'] ?? 0) > 0))
      .step(StepBuilder('并联电路', '点击切换为并联，比较总电阻变化。')
          .whenText('conclusion', (t) => t.contains('并联')))
      .step(StepBuilder('改变电阻', '把 R₂ 改为 30 Ω，观察电流变化。')
          .when('r2', 30.0))
      .question(QuestionBuilder('两个电阻串联后接在 12 V 电源上，总电阻为 30 Ω，电路中的电流是', QuestionType.numeric)
          .numeric('0.4', tol: 0.03, why: 'I = U/R = 12/30 = 0.4 A。')
          .knowledge('串联电路'))
      .question(QuestionBuilder('并联电路中，各支路的电压', QuestionType.singleChoice)
          .choice(['互不相等', '都等于电源电压', '和为零', '与电阻成反比'], [1],
              why: '并联电路各支路两端电压相等，都等于电源电压。')
          .knowledge('并联电路'))
      .build(),

  // ───────────────────────── 初中物理：I-U 图像 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-ohm',
    title: '探究电流与电压的关系',
    subtitle: '用 I-U 图像测定电阻',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(45)
      .goal('绘制 I-U 图像')
      .goal('用图像斜率求电阻')
      .apparatus('电流表')
      .apparatus('电压表')
      .apparatus('滑动变阻器')
      .apparatus('待测电阻')
      .model(OhmModel.new)
      .step(StepBuilder('扫描电压', '点击「扫描电压」，让电压从 0 逐渐增大。')
          .atLeast('u', 3.0))
      .step(StepBuilder('记录数据点', '观察图像上出现的数据点。')
          .whenDone((s) => s.series.length > 3))
      .step(StepBuilder('更换电阻', '把待测电阻改为 20 Ω，重新扫描。')
          .when('r', 20.0))
      .question(QuestionBuilder('I-U 图像的斜率表示', QuestionType.singleChoice)
          .choice(['电阻 R', '电阻的倒数 1/R', '电功率', '电压'], [1],
              why: '由 I = U/R 得 I = (1/R)U，斜率 k = 1/R。')
          .knowledge('欧姆定律'))
      .question(QuestionBuilder('某导体两端电压为 2 V 时电流为 0.5 A，它的电阻是', QuestionType.numeric)
          .numeric('4', tol: 0.03, why: 'R = U/I = 2/0.5 = 4 Ω。')
          .knowledge('欧姆定律'))
      .build(),

  // ───────────────────────── 初中物理：电功率 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-power',
    title: '测量小灯泡的电功率',
    subtitle: '伏安法测额定功率',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(40)
      .goal('掌握 P = UI 的测量方法')
      .goal('区分额定功率与实际功率')
      .apparatus('小灯泡')
      .apparatus('电流表')
      .apparatus('电压表')
      .apparatus('滑动变阻器')
      .model(PowerModel.new)
      .step(StepBuilder('设置额定电压', '把电压设为 220 V，电流 0.5 A。')
          .when('u', 220.0))
      .step(StepBuilder('读出功率', '由 P = UI 计算电功率。')
          .atLeast('p', 1.0))
      .step(StepBuilder('改变电流', '把电流改为 0.2 A，观察功率变化。')
          .when('i', 0.2))
      .question(QuestionBuilder('某用电器两端电压 220 V，通过电流 0.5 A，它的电功率是', QuestionType.numeric)
          .numeric('110', tol: 0.03, why: 'P = UI = 220×0.5 = 110 W。')
          .knowledge('电功率'))
      .question(QuestionBuilder('实际功率与额定功率的关系由实际电压决定，电压越接近额定值，实际功率越接近额定功率。', QuestionType.trueFalse)
          .judge(true, why: 'P实/P额 = (U实/U额)2。')
          .knowledge('额定功率'))
      .build(),

  // ───────────────────────── 高中物理：运动学 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-motion',
    title: '匀变速直线运动的图像',
    subtitle: '用 v-t 图像求位移',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解 v-t 图像的物理意义')
      .goal('用图像面积求位移')
      .apparatus('打点计时器')
      .apparatus('纸带')
      .apparatus('电火花计时器')
      .model(UniformMotionModel.new)
      .step(StepBuilder('采集数据', '点击「开始运动」，让小车做匀加速运动，记录速度随时间的变化。')
          .atLeast('time', 1.0))
      .step(StepBuilder('读取斜率', '从 v-t 图像的斜率读出加速度。')
          .atLeast('a', 0.5))
      .step(StepBuilder('求位移', '用图像与时间轴围成的面积求位移。')
          .atLeast('x', 1.0))
      .question(QuestionBuilder('v-t 图像与时间轴所围的面积表示', QuestionType.singleChoice)
          .choice(['加速度', '位移', '速度', '路程'], [1],
              why: 'v-t 图像下的面积在数值上等于位移。')
          .knowledge('v-t 图像'))
      .question(QuestionBuilder('匀变速直线运动的 v-t 图像是一条', QuestionType.singleChoice)
          .choice(['平行于时间轴的直线', '倾斜的直线', '折线', '曲线'], [1],
              why: '匀变速运动速度随时间均匀变化，图像为倾斜直线。')
          .knowledge('匀变速运动'))
      .question(QuestionBuilder('v-t 图像的斜率表示', QuestionType.singleChoice)
          .choice(['初速度', '加速度', '位移', '路程'], [1],
              why: 'v-t 图像的斜率 dv/dt 即加速度。')
          .knowledge('v-t 图像'))
      .question(QuestionBuilder('物体做初速度 2 m/s、加速度 3 m/s² 的匀加速运动，3 s 末的速度是', QuestionType.numeric)
          .numeric('11', tol: 0.05,
              why: 'v = v0 + at = 2 + 3 × 3 = 11 m/s。')
          .knowledge('匀变速运动'))
      .build(),

  // ───────────────────────── 高中物理：牛顿定律 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-newton',
    title: '探究加速度与力的关系',
    subtitle: '控制变量法研究牛顿第二定律',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(50)
      .goal('掌握控制变量法')
      .goal('验证 F = ma')
      .apparatus('气垫导轨')
      .apparatus('光电门')
      .apparatus('砝码')
      .model(NewtonForceModel.new)
      .step(StepBuilder('保持质量不变', '固定小车质量为 1.0 kg，只改变拉力，观察加速度如何变化。')
          .when('mass', 1.0))
      .step(StepBuilder('记录加速度', '把拉力调到 3.0 N，松开小车，记录光电门测得的加速度 a = F/m。')
          .when('force', 3.0)
          .atLeast('t', 0.1))
      .step(StepBuilder('改变质量', '把质量改为 2.0 kg，保持拉力不变，比较加速度变化。')
          .when('mass', 2.0))
      .question(QuestionBuilder('牛顿第二定律的表达式是', QuestionType.singleChoice)
          .choice(['F = mv', 'F = ma', 'F = m/a', 'F = a/m'], [1],
              why: '牛顿第二定律：合外力 F 与质量 m 的乘积等于加速度与质量的乘积，即 F = ma。')
          .knowledge('牛顿第二定律'))
      .question(QuestionBuilder('在研究加速度与力的关系时，采用控制变量法的具体做法是', QuestionType.singleChoice)
          .choice(['同时改变质量和力', '保持质量不变改变力，再保持力不变改变质量', '只测一组数据', '改变装置倾斜角度'], [1],
              why: '控制变量法要求每次只改变一个量。')
          .knowledge('控制变量法'))
      .question(QuestionBuilder('质量为 2.0 kg 的小车在 6.0 N 的拉力作用下产生的加速度是', QuestionType.numeric)
          .numeric('3', tol: 0.1,
              why: '由 F = ma 得 a = F/m = 6.0 ÷ 2.0 = 3.0 m/s²。')
          .knowledge('牛顿第二定律'))
      .question(QuestionBuilder('关于 F = ma，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['F、m、a 三者方向相同', 'F 指物体所受的合外力', 'm 是物体的质量', 'a 与 F 成正比'], [1, 2, 3],
              why: 'F = ma 中 F 是合外力，与加速度方向相同；质量一定时 a 与 F 成正比。')
          .knowledge('牛顿第二定律'))
      .build(),

  // ───────────────────────── 高中物理：静电与电路 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-electro',
    title: '探究闭合电路的欧姆定律',
    subtitle: '含电源内阻的电路分析',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解电源内阻的概念')
      .goal('分析路端电压随外电阻的变化')
      .apparatus('学生电源')
      .apparatus('电阻箱')
      .apparatus('电流表')
      .apparatus('电压表')
      .model(SourceCircuitModel.new)
      .step(StepBuilder('设定电源', '把电动势设为 12 V，内阻设为 1 Ω，外电阻设为 10 Ω。')
          .when('emf', 12.0)
          .when('r', 1.0))
      .step(StepBuilder('测量路端电压', '改变外电阻，观察电流与路端电压的变化。')
          .atLeast('current', 0.1))
      .step(StepBuilder('减小外电阻', '把外电阻改小，观察电流增大、路端电压反而减小。')
          .when('load', 5.0))
      .question(QuestionBuilder('闭合电路中，路端电压随外电阻增大而', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增后减'], [0],
              why: 'U = E − Ir，r 一定时 I 随 R 增大而减小，故路端电压增大并趋近电动势 E。')
          .level(2)
          .knowledge('闭合电路欧姆定律'))
      .question(QuestionBuilder('电源短路时，路端电压等于电源电动势。', QuestionType.trueFalse)
          .judge(false, why: '短路时电流极大，内电压 IR 内 接近电动势，路端电压趋近 0。')
          .level(2)
          .knowledge('闭合电路欧姆定律'))
      .question(QuestionBuilder('电动势 12 V、内阻 1 Ω 的电源接 5 Ω 外电阻时，电流为', QuestionType.numeric)
          .numeric('2', tol: 0.05,
              why: 'I = E/(R + r) = 12/(5 + 1) = 2 A。')
          .knowledge('闭合电路欧姆定律'))
      .build(),

  // ───────────────────────── 高中物理：电磁感应 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-induction',
    title: '探究电磁感应现象',
    subtitle: '感应电流的方向与条件',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-optics',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解产生感应电流的条件')
      .goal('用楞次定律判断感应电流方向')
      .apparatus('蹄形磁铁')
      .apparatus('灵敏电流计')
      .apparatus('线圈')
      .model(InductionModel.new)
      .step(StepBuilder('转动线圈', '提高线圈转速，观察电流表指针偏转。')
          .atLeast('speed', 25.0))
      .step(StepBuilder('增加匝数', '把线圈匝数改为 40 匝，比较电动势。')
          .when('turns', 40.0))
      .step(StepBuilder('分析规律', '总结感应电动势与哪些因素有关。')
          .whenDone((s) => s.text('formula').isNotEmpty))
      .question(QuestionBuilder('产生感应电流的条件是', QuestionType.singleChoice)
          .choice(['闭合回路的一部分导体做切割磁感线运动', '回路中有磁通量', '导体运动', '磁场存在'], [0],
              why: '感应电流产生的条件：闭合回路的一部分导体切割磁感线，即磁通量发生变化。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('根据楞次定律，感应电流的磁场总是', QuestionType.singleChoice)
          .choice(['与原磁场方向相同', '与原磁场方向相反', '与原磁场垂直', '与原磁场无关'], [1],
              why: '楞次定律：感应电流的磁场总要阻碍引起感应电流的磁通量变化。')
          .knowledge('楞次定律'))
      .build(),

  // ───────────────────────── 化学：物质变化 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-balance',
    title: '天平的调节与称量',
    subtitle: '规范使用托盘天平',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.measure,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('掌握托盘天平的规范使用')
      .goal('学会用天平称量固体质量')
      .apparatus('托盘天平')
      .apparatus('砝码')
      .apparatus('游码')
      .apparatus('药匙')
      .model(BalanceModel.new)
      .step(StepBuilder('调节平衡', '点击「调节平衡螺母」，把横梁调到平衡。')
          .whenDone((s) => s.text('conclusion').contains('平衡')))
      .step(StepBuilder('放砝码', '按「左物右码」原则放置药品和砝码。')
          .atLeast('left', 0.1))
      .step(StepBuilder('移动游码', '移动游码使横梁重新平衡，读出质量。')
          .whenDone((s) => (s.numbers['diff'] ?? 1).abs() < 0.05))
      .question(QuestionBuilder('使用托盘天平称量时，药品和砝码的放置顺序是', QuestionType.singleChoice)
          .choice(['左码右物', '左物右码', '都可以', '放在中间'], [1],
              why: '「左物右码」：左盘放药品，右盘放砝码。')
          .knowledge('托盘天平'))
      .question(QuestionBuilder('称量一定质量的固体粉末时，可以在天平两盘各放一张等质量的纸片。', QuestionType.trueFalse)
          .judge(true, why: '这样可以防止药品污染托盘，且两纸质量相同不影响结果。')
          .knowledge('托盘天平'))
      .build(),

  // ───────────────────────── 化学：溶液配制 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-solution',
    title: '一定溶质质量分数溶液的配制',
    subtitle: '计算、称量、溶解、装瓶',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.design,
  )
      .forGrades([9])
      .duration(40)
      .goal('掌握质量分数的计算')
      .goal('体验溶液配制的完整流程')
      .apparatus('托盘天平')
      .apparatus('药匙')
      .apparatus('量筒')
      .apparatus('烧杯')
      .apparatus('玻璃棒')
      .model(SolutionModel.new)
      .step(StepBuilder('计算用量', '算出需要 50 g 溶质和 200 g 水。')
          .when('solute', 50.0)
          .when('water', 200.0))
      .step(StepBuilder('称量', '用天平称出溶质，用量筒量取水。')
          .whenDone((s) => s.numbers['total']! > 0))
      .step(StepBuilder('溶解', '把溶质倒入水中，用玻璃棒搅拌至完全溶解。')
          .whenText('state', (t) => t.contains('已完全溶解')))
      .step(StepBuilder('装瓶贴标签', '把溶液装入试剂瓶并贴上标签。')
          .atLeast('fraction', 19.0))
      .question(QuestionBuilder('用 50 g 溶质和 200 g 水配成的溶液中，溶质质量分数是', QuestionType.numeric)
          .numeric('20', tol: 0.02, why: '溶液质量 = 50 + 200 = 250 g，50/250 = 20%。')
          .knowledge('质量分数'))
      .question(QuestionBuilder('配制 100 g 10% 的氯化钠溶液，需要氯化钠和水各', QuestionType.singleChoice)
          .choice(['10 g 和 90 g', '10 g 和 100 g', '100 g 和 10 g', '20 g 和 80 g'], [0],
              why: '溶质 = 100 × 10% = 10 g，水 = 100 − 10 = 90 g。')
          .knowledge('质量分数'))
      .build(),

  // ───────────────────────── 化学：金属活动性 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-metal',
    title: '探究金属与酸的反应',
    subtitle: '比较镁、锌、铁、铜的反应',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(35)
      .goal('记住金属活动性顺序')
      .goal('用金属与酸反应验证顺序')
      .apparatus('试管')
      .apparatus('稀盐酸')
      .apparatus('镁条')
      .apparatus('锌粒')
      .apparatus('铁钉')
      .apparatus('铜片')
      .model(ReactionModel.new)
      .step(StepBuilder('与镁反应', '先放入镁条，观察气泡产生速率。')
          .when('metal', 1.0))
      .step(StepBuilder('与锌反应', '换成锌粒，比较反应速率。')
          .when('metal', 0.0))
      .step(StepBuilder('与铁反应', '换成铁钉，观察反应。')
          .when('metal', 2.0))
      .step(StepBuilder('与铜反应', '换成铜片，观察是否有现象。')
          .when('metal', 3.0))
      .question(QuestionBuilder('下列金属能与稀盐酸反应生成氢气的是', QuestionType.multipleChoice)
          .multi(['镁', '锌', '铁', '铜'], [0, 1, 2],
              why: '镁、锌、铁都排在氢前面，铜排在氢后面。')
          .knowledge('金属活动性'))
      .question(QuestionBuilder('铜能与稀盐酸反应产生氢气。', QuestionType.trueFalse)
          .judge(false, why: '铜在氢的后面，不能置换出稀酸中的氢。')
          .knowledge('金属活动性'))
      .build(),

  // ───────────────────────── 化学：气体 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-gas',
    title: '气体体积与压强的关系',
    subtitle: '一定质量气体的 p-V 关系',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('理解查理定律')
      .goal('研究 p、V、T 的定量关系')
      .apparatus('气缸')
      .apparatus('活塞')
      .apparatus('压强传感器')
      .apparatus('温度计')
      .model(GasModel.new)
      .step(StepBuilder('改变体积', '把气体体积调到 3 L，观察压强变化。')
          .when('v', 3.0))
      .step(StepBuilder('改变温度', '把温度调到 50 °C，观察压强变化。')
          .when('t', 50.0))
      .step(StepBuilder('总结规律', '归纳出一定质量气体的 p、V、T 关系。')
          .whenDone((s) => s.text('law').isNotEmpty))
      .question(QuestionBuilder('一定质量的气体，在温度不变时，体积越大压强', QuestionType.singleChoice)
          .choice(['越大', '越小', '不变', '先增后减'], [1],
              why: '玻意耳定律 pV = C，温度不变时 p 与 V 成反比。')
          .knowledge('理想气体状态方程'))
      .question(QuestionBuilder('一定质量的气体，体积不变时，温度升高压强', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '无法确定'], [0],
              why: '查理定律：一定质量气体压强与热力学温度成正比。')
          .knowledge('理想气体状态方程'))
      .build(),

  // ───────────────────────── 生物：显微镜 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-microscope',
    title: '显微镜的使用',
    subtitle: '从对光到观察，计算放大倍数',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.measure,
  )
      .forGrades([7, 8])
      .duration(40)
      .goal('掌握显微镜的使用步骤')
      .goal('计算总放大倍数与视野大小')
      .apparatus('显微镜')
      .apparatus('装片')
      .apparatus('压片夹')
      .model(MicroscopeModel.new)
      .step(StepBuilder('选择目镜', '选择 10× 目镜。')
          .when('e', 1.0))
      .step(StepBuilder('选择物镜', '选择 40× 物镜，计算总放大倍数。')
          .when('o', 2.0))
      .step(StepBuilder('观察标本', '选择人口腔上皮细胞装片并观察。')
          .when('s', 0.0))
      .step(StepBuilder('换高倍镜', '换成 100× 物镜，比较视野中细胞数目。')
          .when('o', 3.0))
      .question(QuestionBuilder('目镜 10×、物镜 40× 时的总放大倍数是', QuestionType.numeric)
          .numeric('400', tol: 0.02, why: '总放大倍数 = 10 × 40 = 400。')
          .knowledge('显微镜'))
      .question(QuestionBuilder('显微镜下观察到的像是', QuestionType.singleChoice)
          .choice(['正立放大的像', '倒立放大的像', '正立缩小的像', '倒立缩小的像'], [1],
              why: '显微镜的物镜和目镜都起放大作用，最终成倒立放大的虚像。')
          .knowledge('显微镜'))
      .question(QuestionBuilder('放大倍数变大时，视野中的细胞数目会减少。', QuestionType.trueFalse)
          .judge(true, why: '放大倍数越大视野范围越小，看到的细胞越少。')
          .knowledge('显微镜'))
      .build(),

  // ───────────────────────── 生物：光合作用 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-photosynthesis',
    title: '探究影响光合作用的因素',
    subtitle: '光照、CO₂ 浓度与温度',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解光合作用的条件')
      .goal('分析各因素对光合速率的影响')
      .apparatus('水培装置')
      .apparatus('光源')
      .apparatus('CO₂ 缓冲液')
      .apparatus('温度计')
      .model(PhotosynthesisModel.new)
      .step(StepBuilder('正常条件', '在光照 80%、CO₂ 400 ppm、25 °C 下测定净光合速率。')
          .when('light', 0.8)
          .when('co2', 400.0)
          .when('temp', 25.0))
      .step(StepBuilder('降低光照', '把光照降到 20%，观察速率变化。')
          .when('light', 0.2))
      .step(StepBuilder('提高 CO₂', '把 CO₂ 提高到 800 ppm。')
          .when('co2', 800.0))
      .step(StepBuilder('改变温度', '把温度降到 10 °C，观察速率变化。')
          .when('temp', 10.0))
      .question(QuestionBuilder('光合作用的光反应阶段发生在', QuestionType.singleChoice)
          .choice(['叶绿体基质', '类囊体薄膜上', '线粒体基质', '细胞质基质'], [1],
              why: '光反应在类囊体薄膜上进行，暗反应在叶绿体基质中进行。')
          .knowledge('光合作用'))
      .question(QuestionBuilder('适当提高 CO₂ 浓度可以提高光合作用强度。', QuestionType.trueFalse)
          .judge(true, why: 'CO₂ 是暗反应的原料，浓度提高有利于碳固定。')
          .knowledge('光合作用'))
      .build(),

  // ───────────────────────── 生物：遗传 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-genetics',
    title: '基因的分离定律',
    subtitle: '一对相对性状的遗传',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解分离定律的实质')
      .goal('计算后代表现型与基因型比例')
      .apparatus('遗传图解')
      .apparatus('豌豆杂交实验材料')
      .model(GeneticsModel.new)
      .step(StepBuilder('P 代', '从亲本 AA × Aa 出发。')
          .when('gen', 0.0))
      .step(StepBuilder('F₁ 代', '观察 F₁ 代的基因型。')
          .when('gen', 1.0))
      .step(StepBuilder('F₂ 代', '观察 F₂ 代的性状分离比。')
          .when('gen', 2.0))
      .question(QuestionBuilder('基因型为 Aa 的个体自交，后代中显性性状与隐性性状的比例是', QuestionType.singleChoice)
          .choice(['1 : 1', '3 : 1', '1 : 2 : 1', '9 : 3 : 3 : 1'], [1],
              why: 'Aa × Aa → AA : Aa : aa = 1 : 2 : 1，表现型比为 3 : 1。')
          .knowledge('分离定律'))
      .question(QuestionBuilder('分离定律的实质是等位基因随同源染色体分开而分离。', QuestionType.trueFalse)
          .judge(true, why: '这正是分离定律的细胞学解释。')
          .knowledge('分离定律'))
      .build(),

  // ───────────────────────── 生物：生态 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-ecosystem',
    title: '生态系统的能量流动',
    subtitle: '计算能量传递效率',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('理解能量流动的特点')
      .goal('计算营养级之间的传递效率')
      .apparatus('生态系统模型')
      .apparatus('能量测算表')
      .model(EcosystemModel.new)
      .step(StepBuilder('设定输入', '把太阳能输入设为 100 kJ。')
          .when('sun', 100.0))
      .step(StepBuilder('观察各级', '观察各营养级的能量变化。')
          .atLeast('producer', 1.0))
      .step(StepBuilder('提高输入', '把输入提高到 200 kJ，比较效率变化。')
          .when('sun', 200.0))
      .question(QuestionBuilder('生态系统中能量流动的特点是', QuestionType.multipleChoice)
          .multi(['单向流动', '逐级递减', '循环流动', '可无限利用'], [0, 1],
              why: '能量流动是单向的、逐级递减的，而物质是可以循环的。')
          .knowledge('能量流动'))
      .question(QuestionBuilder('相邻两个营养级之间的能量传递效率一般为', QuestionType.singleChoice)
          .choice(['10% ~ 20%', '30% ~ 40%', '50% 以上', '90% 以上'], [0],
              why: '教材中给出的经验值为 10%~20%。')
          .knowledge('能量流动'))
      .build(),

  // ───────────────────────── 科技：传感器 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-ultrasonic',
    title: '超声波测距避障',
    subtitle: '为机器人设计避障程序',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解超声波测距原理')
      .goal('设计简单避障逻辑')
      .apparatus('超声波传感器')
      .apparatus('Arduino 控制板')
      .apparatus('小车')
      .apparatus('蜂鸣器')
      .model(SensorModel.new)
      .step(StepBuilder('设置探测距离', '把探测距离设为 40 cm。')
          .when('distance', 40.0))
      .step(StepBuilder('放下障碍物', '点击「放下障碍物」，观察小车反应。')
          .whenDone((s) => s.text('conclusion').contains('障碍')))
      .step(StepBuilder('优化逻辑', '调整阈值，避免误报警。')
          .whenDone((s) => s.text('conclusion').isNotEmpty))
      .question(QuestionBuilder('超声波测距中，d = vt/2 公式里的 1/2 是因为', QuestionType.singleChoice)
          .choice(['超声波速度要折半', '声波要往返一次', '传感器有误差', '单位换算需要'], [1],
              why: '超声波从发出到接收经历往返路程 2d。')
          .knowledge('传感器'))
      .question(QuestionBuilder('闭环控制系统中，反馈环节的作用是', QuestionType.singleChoice)
          .choice(['执行指令', '检测输出并与目标比较', '提供能量', '显示数据'], [1],
              why: '反馈把输出送回输入端与目标值比较，从而修正偏差。')
          .knowledge('闭环控制'))
      .build(),

  // ───────────────────────── 科技：结构 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-lever',
    title: '杠杆在生活中的应用',
    subtitle: '设计一个省力的撬棍',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.design,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解力臂与省力的关系')
      .goal('为具体任务设计杠杆')
      .apparatus('撬棍')
      .apparatus('石块')
      .apparatus('木棍')
      .model(LeverModel.new)
      .step(StepBuilder('分析力臂', '增大动力臂，观察需要的动力变化。')
          .when('l1', 3.0))
      .step(StepBuilder('减小阻力臂', '减小阻力臂，观察杠杆是否更容易平衡。')
          .when('l2', 0.5))
      .question(QuestionBuilder('想让撬棍更省力，应该', QuestionType.singleChoice)
          .choice(['增大动力臂', '减小动力臂', '增大阻力臂', '减小阻力臂'], [0],
              why: 'F₁L₁ = F₂L₂，动力臂相对越大越省力。')
          .knowledge('杠杆'))
      .build(),

  // ───────────────────────── 科技：电解制氢（实验设计） ─────────────────────────
  ExperimentBuilder(
    id: 'tech-electrolysis',
    title: '水的电解实验设计',
    subtitle: '验证体积比 2 : 1',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([9])
      .duration(35)
      .goal('设计验证气体体积比的实验')
      .goal('分析实验现象与结论')
      .apparatus('电解槽')
      .apparatus('直流电源')
      .apparatus('集气瓶')
      .apparatus('量筒')
      .model(ElectrolysisModel.new)
      .step(StepBuilder('接通电源', '点击「接通电源」开始电解。')
          .atLeast('h2', 0.01))
      .step(StepBuilder('收集气体', '观察两支集气瓶中气体的体积变化。')
          .atLeast('o2', 0.005))
      .step(StepBuilder('计算体积比', '比较氢气和氧气的体积比。')
          .atLeast('ratio', 1.8))
      .question(QuestionBuilder('电解水时，正极产生的气体是', QuestionType.singleChoice)
          .choice(['氢气', '氧气', '氮气', '二氧化碳'], [1],
              why: '正极（阳极）发生氧化反应生成氧气，体积约为氢气的一半。')
          .knowledge('水的电解'))
      .question(QuestionBuilder('电解水生成氢气和氧气的体积比约为 2 : 1。', QuestionType.trueFalse)
          .judge(true, why: '由 2H₂O → 2H₂↑ + O₂↑ 可知体积比为 2 : 1。')
          .knowledge('水的电解'))
      .build(),
];
