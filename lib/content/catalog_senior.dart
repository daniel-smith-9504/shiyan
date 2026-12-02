import '../domain/models.dart';
import '../engine/models/bio_extra.dart';
import '../engine/models/chemistry_extra.dart';
import '../engine/models/electricity_extra.dart';
import '../engine/models/mechanics_extra.dart';
import '../engine/models/optics_extra.dart';
import 'builders.dart';

/// 高中模块的实验目录（第一批扩充）
final List<Experiment> seniorExperiments = [
  // ───────────────────────── 高中物理：追及相遇 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-chase',
    title: '追及相遇问题',
    subtitle: '相对速度与相对位移',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会用相对运动观点分析追及问题')
      .goal('判断能否追上并求出追上所需时间')
      .apparatus('纸带')
      .apparatus('小车')
      .apparatus('打点计时器')
      .apparatus('秒表')
      .model(ChaseModel.new)
      .step(StepBuilder('设置初速度', '前车 20 m/s，后车 15 m/s，间距 100 m。')
          .when('v1', 20.0)
          .when('v2', 15.0)
          .when('gap', 100.0))
      .step(StepBuilder('判断能否追上', '观察结论中后车是否追得上。')
          .whenText('conclusion', (t) => t.contains('永远追不上')))
      .step(StepBuilder('提高后车速度', '把后车速度改为 25 m/s，计算追上时间。')
          .when('v2', 25.0)
          .atLeast('time', 1.0))
      .question(QuestionBuilder('追及问题中，追上所需时间由哪个量决定', QuestionType.singleChoice)
          .choice(['两车速度之和', '两车速度之差', '初始距离的平方', '加速度之和'], [1],
              why: '由 Δx = (v₂ − v₁)t 可知，追及时间由相对速度（速度之差）决定。')
          .knowledge('追及相遇'))
      .question(QuestionBuilder('前车 20 m/s、后车 25 m/s、间距 100 m，追上所需时间为', QuestionType.numeric)
          .numeric('20', tol: 0.05, why: 't = Δx/(v₂−v₁) = 100/5 = 20 s。')
          .knowledge('追及相遇'))
      .question(QuestionBuilder('若后车速度等于前车速度，则两车距离保持不变。', QuestionType.trueFalse)
          .judge(true, why: '相对速度为零，相对距离不变，后车永远追不上。')
          .knowledge('追及相遇'))
      .build(),

  // ───────────────────────── 高中物理：匀变速运动 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-uniform',
    title: '匀变速直线运动的位移',
    subtitle: '用 v-t 图像的面积求位移',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('掌握匀变速直线运动的位移公式')
      .goal('会用 v-t 图像求位移')
      .apparatus('打点计时器')
      .apparatus('纸带')
      .apparatus('学生电源')
      .model(UniformMotionModel.new)
      .step(StepBuilder('设置运动参数', '把初速度设为 0 m/s，加速度设为 2 m/s²。')
          .when('v0', 0.0)
          .when('a', 2.0))
      .step(StepBuilder('开始运动', '点击「开始运动」，记录速度随时间的变化。')
          .atLeast('time', 1.0))
      .step(StepBuilder('读取位移', '继续运动，用图像与时间轴围成的面积求位移。')
          .atLeast('x', 5.0))
      .step(StepBuilder('改变加速度', '把加速度改为 5 m/s²，比较图像斜率。')
          .when('a', 5.0))
      .question(QuestionBuilder('匀变速直线运动的 v-t 图像与时间轴围成的面积表示', QuestionType.singleChoice)
          .choice(['加速度', '位移', '平均速度', '动能'], [1],
              why: 'v-t 图像下的面积在数值上等于位移。')
          .knowledge('v-t 图像'))
      .question(QuestionBuilder('初速度为 0、加速度 2 m/s²，运动 5 s 时的位移是', QuestionType.numeric)
          .numeric('25', tol: 0.05, why: 'x = ½at² = ½ × 2 × 25 = 25 m。')
          .knowledge('匀变速运动'))
      .question(QuestionBuilder('v-t 图像的斜率表示物体的加速度。', QuestionType.trueFalse)
          .judge(true, why: '斜率等于 Δv/Δt，正是加速度的定义。')
          .knowledge('v-t 图像'))
      .build(),

  // ───────────────────────── 高中物理：库仑定律 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-coulomb',
    title: '探究库仑定律',
    subtitle: 'F = kq1q2/r²',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解点电荷的库仑定律')
      .goal('探究作用力与距离、电荷量的关系')
      .apparatus('电荷计')
      .apparatus('绝缘支架')
      .apparatus('带电小球')
      .apparatus('光杠杆')
      .model(CoulombModel.new)
      .step(StepBuilder('设置电荷', '两个电荷都设为 2 μC，距离 0.50 m。')
          .when('q1', 2.0)
          .when('q2', 2.0)
          .when('r', 0.5))
      .step(StepBuilder('读取作用力', '观察两电荷间静电力的大小。')
          .atLeast('force', 0.1))
      .step(StepBuilder('拉大距离', '把距离改为 1.00 m，观察力的变化。')
          .when('r', 1.0))
      .step(StepBuilder('增加电荷量', '把两个电荷都改为 4 μC，观察力的变化。')
          .when('q1', 4.0)
          .when('q2', 4.0))
      .question(QuestionBuilder('库仑定律的表达式是', QuestionType.singleChoice)
          .choice(['F = kq/r', 'F = kq1q2/r²', 'F = kq1q2/r', 'F = kq²/r²'], [1],
              why: 'F = kq1q2/r²，k = 9×10^9 N·m²/C²。')
          .knowledge('库仑定律'))
      .question(QuestionBuilder('当距离变为原来的 2 倍时，静电力变为原来的', QuestionType.singleChoice)
          .choice(['2 倍', '1/2', '1/4', '4 倍'], [2],
              why: '静电力与距离的平方成反比，距离变 2 倍则力变为 1/4。')
          .knowledge('库仑定律'))
      .question(QuestionBuilder('两个同种电荷相互吸引。', QuestionType.trueFalse)
          .judge(false, why: '同种电荷相互排斥，异种电荷相互吸引。')
          .knowledge('电荷间的相互作用'))
      .build(),

  // ───────────────────────── 高中物理：电场与电势 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-field',
    title: '电场强度与电势',
    subtitle: 'E = kQ/x² 与 φ = kQ/x',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('理解电场强度的定义与意义')
      .goal('区分电场强度与电势')
      .apparatus('带正电的点电荷')
      .apparatus('试探电荷')
      .apparatus('电场线演示仪')
      .model(ElectricFieldModel.new)
      .step(StepBuilder('设置场源电荷', '把场源电荷设为 4 μC，试探电荷在 0.40 m 处。')
          .when('q', 4.0)
          .when('x', 0.4))
      .step(StepBuilder('读取场强', '观察该点的场强与电势。')
          .atLeast('field', 1000.0))
      .step(StepBuilder('靠近场源', '把试探电荷移到 0.20 m，比较场强变化。')
          .when('x', 0.2))
      .step(StepBuilder('改变场源电荷', '把场源电荷改为 8 μC，观察变化。')
          .when('q', 8.0))
      .question(QuestionBuilder('电场强度是描述什么的物理量', QuestionType.singleChoice)
          .choice(['电荷的多少', '电场本身的强弱', '导体的导电能力', '电荷运动的快慢'], [1],
              why: '电场强度 E = F/q，反映电场本身的强弱，与试探电荷无关。')
          .knowledge('电场强度'))
      .question(QuestionBuilder('在点电荷形成的电场中，场强 E 与距离 r 的关系是', QuestionType.singleChoice)
          .choice(['成正比', '成反比', '与 r 成正平方反比', '与 r 无关'], [2],
              why: 'E = kQ/r²，场强与距离的平方成反比。')
          .knowledge('点电荷电场'))
      .question(QuestionBuilder('电场强度处处相等，电场就是匀强电场。', QuestionType.trueFalse)
          .judge(false, why: '点电荷电场中场强随位置变化，只有大小和方向都相同处才是匀强电场。')
          .level(2)
          .knowledge('电场强度'))
      .build(),

  // ───────────────────────── 高中物理：双缝干涉 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-interference',
    title: '双缝干涉条纹',
    subtitle: 'Δx = Lλ/d 与光的波动性',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-optics',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('知道光具有波动性')
      .goal('理解双缝干涉条纹间距公式')
      .apparatus('双缝干涉实验仪')
      .apparatus('滤光片')
      .apparatus('光屏')
      .apparatus('游标卡尺')
      .model(InterferenceModel.new)
      .step(StepBuilder('设置参数', '波长取 600 nm，双缝间距 0.20 mm，屏距 1.00 m。')
          .when('wavelength', 600.0)
          .when('d', 0.2)
          .when('l', 1.0))
      .step(StepBuilder('读取条纹间距', '观察亮条纹间距的读数。')
          .atLeast('spacing', 1.0))
      .step(StepBuilder('减小缝距', '把双缝间距改为 0.10 mm，比较条纹疏密。')
          .when('d', 0.1))
      .step(StepBuilder('换用红光', '把波长改为 700 nm，观察条纹变化。')
          .when('wavelength', 700.0))
      .question(QuestionBuilder('双缝干涉条纹的间距与下列哪个量成反比', QuestionType.singleChoice)
          .choice(['波长', '双缝间距 d', '屏到双缝的距离 L', '缝的宽度'], [1],
              why: 'Δx = Lλ/d，条纹间距与双缝间距 d 成反比。')
          .knowledge('双缝干涉'))
      .question(QuestionBuilder('当屏距 L = 1.00 m、波长 600 nm、缝距 0.20 mm 时，条纹间距约为', QuestionType.numeric)
          .numeric('3', tol: 0.08, why: 'Δx = Lλ/d = 1.0 × 600×10^-9 / (0.20×10^-3) = 3.0×10^-3 m = 3 mm。')
          .knowledge('双缝干涉'))
      .question(QuestionBuilder('双缝干涉现象说明光具有波动性。', QuestionType.trueFalse)
          .judge(true, why: '干涉是波动的典型特征，双缝干涉条纹是光具有波动性的直接证据。')
          .knowledge('光的波动性'))
      .build(),

  // ───────────────────────── 高中化学：物质的量 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-mole',
    title: '物质的量与阿伏加德罗常数',
    subtitle: 'n = m/M 与微观粒子数',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('理解物质的量的概念')
      .goal('掌握 n = m/M 与 N = n·NA')
      .apparatus('电子天平')
      .apparatus('烧杯')
      .apparatus('药匙')
      .apparatus('试剂瓶')
      .model(MoleModel.new)
      .step(StepBuilder('称取样品', '称取 36 g 氯化钠，摩尔质量设为 36.5 g/mol。')
          .when('mass', 36.0)
          .when('molar', 36.5))
      .step(StepBuilder('计算物质的量', '读出物质的量 n。')
          .atLeast('n', 0.9))
      .step(StepBuilder('换一种物质', '把摩尔质量改为 18.0 g/mol（相当于水），观察物质的量的变化。')
          .when('molar', 18.0)
          .atLeast('n', 1.9))
      .question(QuestionBuilder('物质的量的单位是', QuestionType.singleChoice)
          .choice(['个', 'g', 'mol', 'L'], [2],
              why: '物质的量 n 的单位是摩尔（mol）。')
          .knowledge('物质的量'))
      .question(QuestionBuilder('36.5 g 氯化钠的物质的量是', QuestionType.numeric)
          .numeric('1', tol: 0.05, why: 'n = m/M = 36.5/36.5 = 1 mol。')
          .knowledge('物质的量'))
      .question(QuestionBuilder('1 mol 任何物质所含的微粒数都是 6.02×10²³ 个。', QuestionType.trueFalse)
          .judge(true, why: '这正是阿伏加德罗常数的含义。')
          .knowledge('阿伏加德罗常数'))
      .build(),

  // ───────────────────────── 高中化学：溶液浓度 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-concentration',
    title: '溶液浓度的两种表示法',
    subtitle: '质量分数与物质的量浓度',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(35)
      .goal('掌握物质的量浓度 c = n/V')
      .goal('能在两种浓度表示法之间换算')
      .apparatus('容量瓶')
      .apparatus('量筒')
      .apparatus('电子天平')
      .apparatus('胶头滴管')
      .model(ConcentrationModel.new)
      .step(StepBuilder('设置浓度', '把物质的量浓度设为 1.0 mol/L，溶液体积 1.0 L。')
          .when('c', 1.0)
          .when('v', 1.0))
      .step(StepBuilder('求溶质质量', '由 c 与 V 求出溶质的质量。')
          .atLeast('mass', 50.0))
      .step(StepBuilder('稀释一倍', '把体积改为 2.0 L，观察溶质质量的变化。')
          .when('v', 2.0)
          .atLeast('mass', 100.0))
      .step(StepBuilder('求质量分数', '把溶质质量与溶液质量比较，求质量分数。')
          .atLeast('fraction', 0.05))
      .question(QuestionBuilder('物质的量浓度的单位是', QuestionType.singleChoice)
          .choice(['g/L', 'mol/L', '%', 'mol'], [1],
              why: 'c = n/V，单位为 mol/L。')
          .knowledge('物质的量浓度'))
      .question(QuestionBuilder('0.5 mol/L 的 NaOH 溶液 200 mL 中含 NaOH 的物质的量是', QuestionType.numeric)
          .numeric('0.1', tol: 0.05, why: 'n = cV = 0.5 × 0.2 = 0.1 mol。')
          .knowledge('物质的量浓度'))
      .question(QuestionBuilder('把溶液加水稀释，溶质的物质的量保持不变。', QuestionType.trueFalse)
          .judge(true, why: '稀释只改变溶剂的量和溶液体积，溶质的物质的量不变，浓度随之减小。')
          .knowledge('溶液稀释'))
      .build(),

  // ───────────────────────── 高中化学：氧化还原 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-redox',
    title: '氧化还原反应的分析',
    subtitle: '化合价升降与电子转移',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会用化合价升降判断氧化还原反应')
      .goal('区分氧化剂与还原剂')
      .apparatus('试管')
      .apparatus('铁钉')
      .apparatus('硫酸铜溶液')
      .apparatus('酒精灯')
      .model(RedoxModel.new)
      .step(StepBuilder('分析铁与硫酸铜', '选择 Fe + CuCl2，观察化合价变化。')
          .when('reaction', 0.0))
      .step(StepBuilder('分析钠与氯气', '切换到 Na + Cl2，观察电子转移。')
          .when('reaction', 1.0))
      .step(StepBuilder('分析电解水', '切换到 H2O 通电，判断氧化剂与还原剂。')
          .when('reaction', 2.0))
      .question(QuestionBuilder('氧化还原反应的本质特征是', QuestionType.singleChoice)
          .choice(['有气体生成', '元素化合价发生变化', '有沉淀生成', '反应放热'], [1],
              why: '化合价升降是判断氧化还原反应的本质依据，电子转移是根本原因。')
          .knowledge('氧化还原反应'))
      .question(QuestionBuilder('在 Fe + CuCl2 反应中，作还原剂的是', QuestionType.singleChoice)
          .choice(['Fe', 'CuCl2', 'FeCl2', 'Cu'], [0],
              why: 'Fe 由 0 价升到 +2 价，被氧化，作还原剂；Cu 由 +2 降到 0，被还原，作氧化剂。')
          .knowledge('氧化剂与还原剂'))
      .question(QuestionBuilder('有单质参加或生成的反应一定是氧化还原反应。', QuestionType.trueFalse)
          .judge(true, why: '单质中元素化合价为 0，与化合物之间的转化必然伴随化合价变化。')
          .knowledge('氧化还原反应'))
      .build(),

  // ───────────────────────── 高中化学：反应速率 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-rate',
    title: '影响化学反应速率的因素',
    subtitle: '浓度、温度与催化剂',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('知道影响反应速率的因素')
      .goal('会用控制变量法设计方案')
      .apparatus('试管')
      .apparatus('水浴烧杯')
      .apparatus('温度计')
      .apparatus('过氧化氢溶液')
      .apparatus('二氧化锰')
      .model(RateModel.new)
      .step(StepBuilder('常温实验', '把浓度设为 1.0 mol/L，温度设为 25 °C。')
          .when('concentration', 1.0)
          .when('temp', 25.0))
      .step(StepBuilder('加入催化剂', '点击「加入催化剂」，观察气泡明显增多。')
          .atLeast('rate', 4.0))
      .step(StepBuilder('提高浓度', '把浓度提高到 2.0 mol/L。')
          .when('concentration', 2.0))
      .step(StepBuilder('升高温度', '把温度提高到 55 °C，观察速率变化。')
          .when('temp', 55.0))
      .question(QuestionBuilder('升高温度会使化学反应速率', QuestionType.singleChoice)
          .choice(['变小', '变大', '不变', '先变大后变小'], [1],
              why: '升高温度使分子运动加快，有效碰撞增多，反应速率增大。')
          .knowledge('化学反应速率'))
      .question(QuestionBuilder('加入催化剂能加快反应速率的原因是', QuestionType.singleChoice)
          .choice(['增加了反应物浓度', '降低了反应所需的活化能', '提高了反应物温度', '增加了生成物浓度'], [1],
              why: '催化剂提供新的反应途径，降低活化能，从而加快反应。')
          .knowledge('催化剂'))
      .question(QuestionBuilder('研究浓度对速率的影响时，必须保持温度等其他条件相同。', QuestionType.trueFalse)
          .judge(true, why: '这正是控制变量法的要求。')
          .knowledge('控制变量法'))
      .build(),

  // ───────────────────────── 高中化学：化学平衡 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-equilibrium',
    title: '化学平衡的移动',
    subtitle: '浓度对平衡的影响',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解化学平衡是动态平衡')
      .goal('会用勒夏特列原理判断平衡移动方向')
      .apparatus('试管')
      .apparatus('铁粉')
      .apparatus('硫酸铜溶液')
      .apparatus('分液漏斗')
      .model(EquilibriumModel.new)
      .step(StepBuilder('建立平衡', '点击「加入催化剂」使体系达到平衡。')
          .whenText('conclusion', (t) => t.contains('占比')))
      .step(StepBuilder('增大反应物浓度', '把反应物浓度提高到 2.0 mol/L。')
          .when('concentration', 2.0))
      .step(StepBuilder('判断移动方向', '观察正反应方向产物占比是否明显增大。')
          .atLeast('forwardPct', 60.0))
      .question(QuestionBuilder('化学平衡的本质特征是', QuestionType.singleChoice)
          .choice(['反应停止', '正逆反应速率相等', '反应物浓度为零', '生成物浓度最大'], [1],
              why: '化学平衡是动态平衡，v正 = v逆 ≠ 0。')
          .knowledge('化学平衡'))
      .question(QuestionBuilder('增大反应物浓度时，平衡移动的方向是', QuestionType.singleChoice)
          .choice(['向正反应方向', '向逆反应方向', '不移动', '先正后逆'], [0],
              why: '根据勒夏特列原理，增大反应物浓度，平衡向正反应方向移动以削弱这种改变。')
          .knowledge('勒夏特列原理'))
      .question(QuestionBuilder('催化剂能改变化学平衡的移动方向。', QuestionType.trueFalse)
          .judge(false, why: '催化剂同等程度改变正逆反应速率，只缩短到达平衡的时间，不改变平衡状态。')
          .knowledge('催化剂'))
      .build(),

  // ───────────────────────── 高中生物：自由组合定律 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-dihybrid',
    title: '基因的自由组合定律',
    subtitle: '两对相对性状的 9 : 3 : 3 : 1',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解自由组合定律的适用条件')
      .goal('会计算两对基因的自交后代比例')
      .apparatus('遗传图解')
      .apparatus('豌豆杂交实验材料')
      .apparatus('棋盘格')
      .model(DihybridModel.new)
      .step(StepBuilder('AaBb 自交', '选择 AaBb 组合，观察后代分离比。')
          .when('gen', 0.0))
      .step(StepBuilder('统计双显性状', '数出同时表现两种显性性状的后代份数。')
          .atLeast('dominant', 9.0))
      .step(StepBuilder('AaBB 自交', '切换到 AaBB，比较分离比的变化。')
          .when('gen', 1.0))
      .question(QuestionBuilder('基因的自由组合定律发生在', QuestionType.singleChoice)
          .choice(['减数第一次分裂后期（非同源染色体自由组合）', '减数第二次分裂后期', '受精作用', '有丝分裂后期'], [0],
              why: '非同源染色体在减数第一次分裂后期的自由组合，是自由组合定律的细胞学基础。')
          .knowledge('自由组合定律'))
      .question(QuestionBuilder('AaBb 自交后代表现型比例为 9 : 3 : 3 : 1 的条件是', QuestionType.singleChoice)
          .choice(['完全显性且两对基因独立遗传', '只考虑一对基因', '两对基因位于同源染色体上', '存在致死基因'], [0],
              why: '在完全显性、两对基因位于非同源染色体上的条件下，后代表现型比例才是 9:3:3:1。')
          .level(2)
          .knowledge('自由组合定律'))
      .question(QuestionBuilder('基因的自由组合定律适用于所有生物的所有性状。', QuestionType.trueFalse)
          .judge(false, why: '它只适用于位于非同源染色体上的两对以上基因，遵循分离定律的基因不适用。')
          .level(2)
          .knowledge('自由组合定律'))
      .build(),

  // ───────────────────────── 高中生物：减数分裂 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-meiosis',
    title: '减数分裂与配子形成',
    subtitle: '分离定律的细胞学基础',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('掌握减数分裂各阶段的特点')
      .goal('理解等位基因分离的细胞学基础')
      .apparatus('蝗虫精巢装片')
      .apparatus('显微镜')
      .apparatus('模型')
      .model(MeiosisModel.new)
      .step(StepBuilder('观察间期', '把阶段切到间期，注意染色体复制。')
          .when('stage', 0.0))
      .step(StepBuilder('观察减数第一次分裂', '切到减数第一次分裂，观察同源染色体分离。')
          .when('stage', 1.0))
      .step(StepBuilder('观察减数第二次分裂', '切到减数第二次分裂，观察细胞数目加倍。')
          .when('stage', 2.0)
          .atLeast('cells', 4.0))
      .question(QuestionBuilder('减数分裂过程中染色体数目减半发生在', QuestionType.singleChoice)
          .choice(['减数第一次分裂', '减数第二次分裂', '受精作用', '有丝分裂'], [0],
              why: '减数第一次分裂后期同源染色体分离，染色体数目减半。')
          .knowledge('减数分裂'))
      .question(QuestionBuilder('减数第二次分裂后，细胞数目是原来的', QuestionType.singleChoice)
          .choice(['1/2', '1 倍', '2 倍', '4 倍'], [3],
              why: '一次减数分裂连续进行两次分裂，形成 4 个子细胞。')
          .knowledge('减数分裂'))
      .question(QuestionBuilder('减数分裂产生的配子中，等位基因彼此分离。', QuestionType.trueFalse)
          .judge(true, why: '等位基因随同源染色体在减数第一次分裂时分开而分离，分别进入不同配子。')
          .knowledge('分离定律'))
      .build(),

  // ───────────────────────── 高中生物：种群增长 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-population',
    title: '种群数量的变化',
    subtitle: 'J 型增长与 S 型增长',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('区分 J 型增长与 S 型增长')
      .goal('理解环境容纳量的含义')
      .apparatus('培养皿')
      .apparatus('酵母菌培养液')
      .apparatus('血细胞计数板')
      .apparatus('恒温培养箱')
      .model(PopulationModel.new)
      .step(StepBuilder('设定 S 型环境', '选择 S 型增长，环境容纳量设为 500 只。')
          .when('type', 1.0)
          .when('k', 500.0))
      .step(StepBuilder('开始培养', '点击「开始培养」，观察种群数量随时间的增长。')
          .atLeast('time', 1.0))
      .step(StepBuilder('提高环境容纳量', '把 K 改成 1000，观察曲线上限的变化。')
          .when('k', 1000.0))
      .step(StepBuilder('切换理想条件', '切换到 J 型增长，比较曲线差异。')
          .when('type', 0.0))
      .question(QuestionBuilder('自然条件下种群数量通常呈', QuestionType.singleChoice)
          .choice(['J 型增长', 'S 型增长', '直线增长', '随机波动'], [1],
              why: '自然条件存在环境阻力，种群数量呈 S 型增长。')
          .knowledge('种群增长'))
      .question(QuestionBuilder('环境容纳量 K 值指的是', QuestionType.singleChoice)
          .choice(['种群出生率', '一定环境条件下种群数量的最大稳定值', '种群的迁入率', '种群的年龄结构'], [1],
              why: 'K 值是环境条件所允许的种群数量最大值。')
          .knowledge('环境容纳量'))
      .question(QuestionBuilder('在理想条件下种群呈 J 型增长，数学模型是 N = N0λ^t。', QuestionType.trueFalse)
          .judge(true, why: '理想条件下无环境阻力，λ 大于 1 时呈指数式 J 型增长。')
          .knowledge('种群增长'))
      .build(),

  // ───────────────────────── 高中生物：酶 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-enzyme',
    title: '酶的催化特性',
    subtitle: '温度与 pH 对酶活性的影响',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解酶的高效性与专一性')
      .goal('掌握温度、pH 对酶活性的影响')
      .apparatus('试管')
      .apparatus('水浴锅')
      .apparatus('温度计')
      .apparatus('淀粉溶液')
      .apparatus('碘液')
      .model(EnzymeModel.new)
      .step(StepBuilder('最适条件', '把温度设为 37 °C，pH 设为 7.0。')
          .when('temp', 37.0)
          .when('ph', 7.0))
      .step(StepBuilder('加入淀粉酶', '点击「加入淀粉酶」，观察淀粉粒逐渐消失。')
          .atLeast('activity', 0.5))
      .step(StepBuilder('升高温度', '把温度提高到 70 °C，观察酶活性下降。')
          .when('temp', 70.0))
      .step(StepBuilder('调节 pH', '把 pH 调到 2.0，观察酶活性变化。')
          .when('ph', 2.0))
      .question(QuestionBuilder('酶的最适温度是', QuestionType.singleChoice)
          .choice(['一定是 37 °C', '随酶的种类和反应环境而不同', '越高越好', '与温度无关'], [1],
              why: '不同酶的最适温度不同，如胃蛋白酶最适温度约 37 °C，淀粉酶约 60 °C。')
          .knowledge('酶的催化特性'))
      .question(QuestionBuilder('低温使酶失活。', QuestionType.trueFalse)
          .judge(false, why: '低温只是抑制酶活性，酶并未失活，温度回升后活性可以恢复。')
          .knowledge('酶的催化特性'))
      .question(QuestionBuilder('酶具有专一性，一种酶一般只催化一种或一类化学反应。', QuestionType.trueFalse)
          .judge(true, why: '酶的活性部位结构决定了它只能与特定底物结合。')
          .knowledge('酶的催化特性'))
      .build(),

  // ───────────────────────── 高中生物：碳循环 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-carbon-cycle',
    title: '生态系统的碳循环',
    subtitle: '物质循环与能量流动的区别',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('掌握碳循环的主要环节')
      .goal('区分物质循环与能量流动')
      .apparatus('生态系统模型')
      .apparatus('流程图')
      .apparatus('二氧化碳测定仪')
      .model(CarbonCycleModel.new)
      .step(StepBuilder('观察大气环节', '把观察环节切到大气 CO2。')
          .when('pool', 0.0))
      .step(StepBuilder('观察生产者', '切到生产者，想一想光合作用。')
          .when('pool', 1.0))
      .step(StepBuilder('观察消费者', '切到消费者，分析呼吸作用。')
          .when('pool', 2.0))
      .step(StepBuilder('观察分解者', '切到分解者，完成整个循环。')
          .when('pool', 3.0))
      .question(QuestionBuilder('生态系统中碳在生物群落和无机环境之间传递的过程是', QuestionType.singleChoice)
          .choice(['能量流动', '物质循环', '信息传递', '自然选择'], [1],
              why: '碳循环属于物质循环，在生物群落与无机环境之间往复循环。')
          .knowledge('碳循环'))
      .question(QuestionBuilder('物质循环和能量流动的主要区别是', QuestionType.singleChoice)
          .choice(['物质循环是单向的', '物质循环可循环利用，能量流动是单向递减的', '两者都是单向的', '两者都循环'], [1],
              why: '物质可在无机环境与生物群落间循环，而能量只能单向流动、逐级递减。')
          .knowledge('生态系统的功能'))
      .question(QuestionBuilder('大气中的 CO2 是碳循环的主要 reservoir 之一。', QuestionType.trueFalse)
          .judge(true, why: '大气圈和海洋是碳的主要储库，碳在两者与生物群落之间循环。')
          .level(2)
          .knowledge('碳循环'))
      .build(),
];
