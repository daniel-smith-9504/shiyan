import '../domain/models.dart';
import '../engine/models/misc.dart';
import 'builders.dart';

/// 化学实验室（第二批）：补足课本里尚未覆盖的章节
final List<Experiment> chemistryExperiments2 = [
  // ───────────── 水的组成 ─────────────
  ExperimentBuilder(
    id: 'chem-water',
    title: '水的组成与电解',
    subtitle: '通电分解水，验证水的元素组成',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(25)
      .goal('知道水是由氢、氧两种元素组成的')
      .goal('记住电解水时氢气与氧气的体积比约为 2 : 1')
      .goal('理解化学变化中原子的种类不变')
      .apparatus('电解水装置')
      .apparatus('直流电源')
      .apparatus('两支集气瓶')
      .model(ElectrolysisModel.new)
      .step(StepBuilder('设定电源电压', '把电压调到 6 V，保证电解能持续进行。')
          .when('v', 6.0))
      .step(StepBuilder('接通电源', '点击「接通电源」，观察两支集气瓶中气体的生成。')
          .atLeast('h2', 0.01))
      .step(StepBuilder('比较气体体积', '继续通电，氢气与氧气的体积比稳定在 2 : 1 左右。')
          .atLeast('ratio', 1.8))
      .question(QuestionBuilder('电解水时，正极产生的气体是', QuestionType.singleChoice)
          .choice(['氢气', '氧气', '二氧化碳', '氮气'], [1],
              why: '电解水时正极产生氧气，负极产生氢气。')
          .knowledge('水的组成'))
      .question(QuestionBuilder('电解水生成的氢气与氧气的体积比约为', QuestionType.singleChoice)
          .choice(['1 : 2', '2 : 1', '1 : 1', '1 : 8'], [1],
              why: '由 2H₂O →(通电) 2H₂↑ + O₂↑ 可知体积比约为 2 : 1。')
          .knowledge('水的组成'))
      .question(QuestionBuilder('电解水的实验说明水由什么组成', QuestionType.singleChoice)
          .choice(['氢气和氧气', '氢元素和氧元素', '氢原子和氧原子', '水分子'], [1],
              why: '化学变化中元素种类不变，水由氢、氧两种元素组成，而不是由氢气和氧气组成。')
          .knowledge('水的组成'))
      .build(),

  // ───────────── 化学式与化合价 ─────────────
  ExperimentBuilder(
    id: 'chem-formula',
    title: '化学式与相对分子质量',
    subtitle: '改变原子个数，计算相对分子质量与元素质量分数',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解化学式表示物质的组成')
      .goal('会计算相对分子质量和元素的质量分数')
      .apparatus('元素相对原子质量表')
      .model(() => ParamCalcModel(
            params: [
              (key: 'c', label: '碳原子个数', value: 1, min: 1, max: 6, unit: ''),
              (key: 'h', label: '氢原子个数', value: 4, min: 1, max: 12, unit: ''),
            ],
            template: (p) {
              final c = p['c']!;
              final h = p['h']!;
              // 相对原子质量：C 12，H 1
              final mass = c * 12 + h * 1;
              return {
                '碳原子数': c,
                '氢原子数': h,
                '相对分子质量': mass,
                '碳元素质量分数': mass == 0 ? 0 : (c * 12) / mass,
                '氢元素质量分数': mass == 0 ? 0 : h / mass,
              };
            },
            formula: '相对分子质量 = 各原子相对原子质量之和',
            conclusion: '该物质的相对分子质量为 {相对分子质量}。',
          ))
      .step(StepBuilder('写出甲烷的化学式', '把碳、氢原子个数调成 1 和 4，对应 CH₄。')
          .when('氢原子数', 4.0))
      .step(StepBuilder('计算相对分子质量', '12 × 1 + 1 × 4 = 16。')
          .whenNear('相对分子质量', 16.0, 0.1))
      .step(StepBuilder('计算氢元素质量分数', '4 ÷ 16 = 25%。')
          .atLeast('氢元素质量分数', 0.24))
      .question(QuestionBuilder('CH₄ 的相对分子质量是', QuestionType.numeric)
          .numeric('16', tol: 0.01, why: '12 + 1 × 4 = 16。')
          .knowledge('化学式'))
      .question(QuestionBuilder('H₂O 的相对分子质量是', QuestionType.numeric)
          .numeric('18', tol: 0.01, why: '1 × 2 + 16 = 18。')
          .knowledge('化学式'))
      .question(QuestionBuilder('在化合物中，氧元素通常显的化合价是', QuestionType.singleChoice)
          .choice(['+2', '+1', '−2', '−1'], [2],
              why: '氧元素在化合物中通常显 −2 价。')
          .knowledge('化合价'))
      .question(QuestionBuilder('CO₂ 中碳元素与氧元素的质量比是', QuestionType.singleChoice)
          .choice(['1 : 2', '3 : 8', '3 : 4', '12 : 16'], [1],
              why: '碳与氧的质量比 = 12 : (16 × 2) = 12 : 32 = 3 : 8。')
          .knowledge('化学式'))
      .build(),

  // ───────────── 物质构成的奥秘 ─────────────
  ExperimentBuilder(
    id: 'chem-atom',
    title: '原子的构成',
    subtitle: '改变质子数与中子数，观察质量数与电子数',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(20)
      .goal('知道原子由质子、中子、电子构成')
      .goal('理解质量数 = 质子数 + 中子数')
      .apparatus('原子结构模型')
      .model(() => ParamCalcModel(
            params: [
              (key: 'proton', label: '质子数', value: 11, min: 1, max: 20, unit: '个'),
              (key: 'neutron', label: '中子数', value: 12, min: 0, max: 25, unit: '个'),
            ],
            template: (p) {
              final proton = p['proton']!;
              final neutron = p['neutron']!;
              return {
                '质子数': proton,
                '中子数': neutron,
                '核外电子数': proton,
                '质量数': proton + neutron,
                '相对原子质量': proton + neutron,
              };
            },
            formula: '质量数 A = 质子数 Z + 中子数 N',
            conclusion: '该原子核内有 {质子数} 个质子、{中子数} 个中子，质量数为 {质量数}。',
          ))
      .step(StepBuilder('设定钠原子', '把质子数调到 11、中子数调到 12。')
          .when('质子数', 11.0))
      .step(StepBuilder('读出质量数', '11 + 12 = 23，这就是钠的相对原子质量。')
          .whenNear('质量数', 23.0, 0.1))
      .step(StepBuilder('核对电子数', '原子不显电性，核外电子数等于质子数 11。')
          .whenNear('核外电子数', 11.0, 0.1))
      .question(QuestionBuilder('原子核内质子数决定', QuestionType.singleChoice)
          .choice(['原子的质量', '元素的种类', '中子数', '相对原子质量'], [1],
              why: '质子数（核电荷数）决定元素的种类。')
          .knowledge('原子的构成'))
      .question(QuestionBuilder('质子数为 6、中子数为 6 的原子的质量数是', QuestionType.numeric)
          .numeric('12', tol: 0.01, why: '质量数 = 6 + 6 = 12。')
          .knowledge('原子的构成'))
      .question(QuestionBuilder('原子中一定等于质子数的粒子数是', QuestionType.singleChoice)
          .choice(['中子数', '核外电子数', '质量数', '最外层电子数'], [1],
              why: '原子呈电中性，核外电子数等于质子数。')
          .knowledge('原子的构成'))
      .build(),

  // ───────────── 盐 化肥 ─────────────
  ExperimentBuilder(
    id: 'chem-salt',
    title: '化肥的含氮量计算',
    subtitle: '比较不同氮肥的含氮量，理解化学式的定量意义',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(20)
      .goal('知道常见化肥的种类与作用')
      .goal('会由化学式计算氮元素的质量分数')
      .apparatus('化肥样品')
      .apparatus('计算器')
      .model(() => ParamCalcModel(
            params: [
              (key: 'n', label: '分子中氮原子个数', value: 2, min: 1, max: 2, unit: '个'),
              (key: 'mass', label: '相对分子质量', value: 60, min: 30, max: 200, unit: ''),
            ],
            template: (p) {
              final n = p['n']!;
              final mass = p['mass']!;
              final nMass = n * 14;
              return {
                '氮原子个数': n,
                '相对分子质量': mass,
                '氮元素总质量': nMass,
                '含氮量': mass == 0 ? 0 : nMass / mass,
              };
            },
            formula: '含氮量 = 氮原子总质量 / 相对分子质量 × 100%',
            conclusion: '该氮肥的含氮量约为 {含氮量}。',
          ))
      .step(StepBuilder('设定尿素 CO(NH₂)₂', '尿素含 2 个氮原子，相对分子质量为 60。')
          .when('相对分子质量', 60.0))
      .step(StepBuilder('读出含氮量', '28 ÷ 60 ≈ 46.7%，是常见氮肥中较高的。')
          .atLeast('含氮量', 0.45))
      .question(QuestionBuilder('尿素 CO(NH₂)₂ 的相对分子质量是', QuestionType.numeric)
          .numeric('60', tol: 0.01, why: '12 + 16 + (14 + 1 × 2) × 2 = 60。')
          .knowledge('化肥'))
      .question(QuestionBuilder('下列化肥中属于氮肥的是', QuestionType.singleChoice)
          .choice(['KCl', 'NH₄NO₃', 'Ca₃(PO₄)₂', 'K₂SO₄'], [1],
              why: 'NH₄NO₃ 含氮元素，属于氮肥；KCl、K₂SO₄ 是钾肥，Ca₃(PO₄)₂ 是磷肥。')
          .knowledge('化肥'))
      .question(QuestionBuilder('氮肥的主要作用是', QuestionType.singleChoice)
          .choice(['促进茎叶生长', '促进根系发达', '增强抗倒伏能力', '促进果实成熟'], [0],
              why: '氮肥主要促进作物茎叶生长茂盛、叶色浓绿。')
          .knowledge('化肥'))
      .build(),

  // ───────────── 化学与生活 ─────────────
  ExperimentBuilder(
    id: 'chem-life',
    title: '食物中的能量',
    subtitle: '计算一日三餐提供的能量，理解营养均衡',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9])
      .duration(20)
      .goal('知道糖类、蛋白质、油脂是人体供能物质')
      .goal('会由质量估算食物提供的能量')
      .apparatus('食物营养标签')
      .model(() => ParamCalcModel(
            params: [
              (key: 'protein', label: '蛋白质', value: 50, min: 0, max: 150, unit: 'g'),
              (key: 'carb', label: '糖类', value: 300, min: 0, max: 500, unit: 'g'),
              (key: 'fat', label: '油脂', value: 50, min: 0, max: 150, unit: 'g'),
            ],
            template: (p) {
              final protein = p['protein']!;
              final carb = p['carb']!;
              final fat = p['fat']!;
              // 约合：蛋白质、糖类 4 kcal/g，油脂 9 kcal/g
              final energy = protein * 4 + carb * 4 + fat * 9;
              return {
                '蛋白质': protein,
                '糖类': carb,
                '油脂': fat,
                '总能量': energy,
                '脂肪供能占比': energy == 0 ? 0 : fat * 9 / energy,
              };
            },
            formula: '总能量 ≈ 4 × 蛋白质 + 4 × 糖类 + 9 × 油脂（kcal）',
            conclusion: '这份食谱约提供 {总能量} 千卡能量。',
          ))
      .step(StepBuilder('设定一日营养摄入', '蛋白质 50 g、糖类 300 g、油脂 50 g。')
          .when('糖类', 300.0))
      .step(StepBuilder('计算总能量', '200 + 1200 + 450 = 1850 千卡。')
          .atLeast('总能量', 1800))
      .question(QuestionBuilder('下列不属于人体供能物质的是', QuestionType.singleChoice)
          .choice(['糖类', '油脂', '蛋白质', '维生素'], [3],
              why: '维生素不提供能量，但参与调节人体新陈代谢。')
          .knowledge('化学与生活'))
      .question(QuestionBuilder('相同质量下，完全氧化释放能量最多的是', QuestionType.singleChoice)
          .choice(['糖类', '蛋白质', '油脂', '维生素'], [2],
              why: '油脂的热值最高，约 9 kcal/g。')
          .knowledge('化学与生活'))
      .question(QuestionBuilder('人体缺少维生素 C 容易引起', QuestionType.singleChoice)
          .choice(['夜盲症', '坏血病', '佝偻病', '贫血'], [1],
              why: '缺乏维生素 C 会引起坏血病。')
          .knowledge('化学与生活'))
      .build(),

  // ───────────── 有机化合物 ─────────────
  ExperimentBuilder(
    id: 'chem-organic',
    title: '甲烷的燃烧',
    subtitle: '改变甲烷的量，计算消耗的氧气与生成的产物',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10])
      .duration(20)
      .goal('认识甲烷是最简单的有机化合物')
      .goal('会依据化学方程式计算反应物与生成物')
      .apparatus('甲烷燃烧装置')
      .model(() => ParamCalcModel(
            params: [
              (key: 'n', label: '甲烷物质的量', value: 1, min: 0.5, max: 5, unit: 'mol'),
            ],
            template: (p) {
              final n = p['n']!;
              return {
                '甲烷': n,
                '消耗氧气': n * 2,
                '生成二氧化碳': n,
                '生成水': n * 2,
              };
            },
            formula: 'CH₄ + 2O₂ →(点燃) CO₂ + 2H₂O',
            conclusion: '{甲烷} mol 甲烷完全燃烧，需要 {消耗氧气} mol 氧气。',
          ))
      .step(StepBuilder('设定 1 mol 甲烷', '由方程式可知需要 2 mol 氧气。')
          .when('甲烷', 1.0))
      .step(StepBuilder('计算耗氧量', '1 × 2 = 2 mol。')
          .whenNear('消耗氧气', 2.0, 0.1))
      .step(StepBuilder('计算生成的水', '1 mol 甲烷生成 2 mol 水。')
          .whenNear('生成水', 2.0, 0.1))
      .question(QuestionBuilder('甲烷燃烧的化学方程式中，氧气前的化学计量数是', QuestionType.numeric)
          .numeric('2', tol: 0.01, why: 'CH₄ + 2O₂ → CO₂ + 2H₂O，氧气前系数为 2。')
          .knowledge('有机化合物'))
      .question(QuestionBuilder('下列物质属于有机化合物的是', QuestionType.singleChoice)
          .choice(['CO₂', 'CH₄', 'NaCl', 'H₂O'], [1],
              why: 'CH₄ 含碳且结构类似有机物，是最简单的有机化合物；CO₂ 虽含碳但性质与无机物相似。')
          .knowledge('有机化合物'))
      .question(QuestionBuilder('甲烷完全燃烧的产物是', QuestionType.multipleChoice)
          .multi(['二氧化碳', '水', '一氧化碳', '炭黑'], [0, 1],
              why: '氧气充足时甲烷完全燃烧只生成二氧化碳和水。')
          .knowledge('有机化合物'))
      .build(),

  // ───────────── 非金属元素 ─────────────
  ExperimentBuilder(
    id: 'chem-nonmetal',
    title: '硫的氧化物与含硫量',
    subtitle: '比较 SO₂ 与 SO₃ 的组成与含硫量',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.measure,
  )
      .forGrades([10])
      .duration(20)
      .goal('认识硫的常见氧化物')
      .goal('会计算氧化物中元素的质量分数')
      .apparatus('元素相对原子质量表')
      .model(() => ParamCalcModel(
            params: [
              (key: 'o', label: '氧原子个数', value: 2, min: 2, max: 3, unit: '个'),
            ],
            template: (p) {
              final o = p['o']!;
              // 相对原子质量：S 32，O 16
              final mass = 32 + 16 * o;
              return {
                '氧原子个数': o,
                '相对分子质量': mass,
                '含硫量': mass == 0 ? 0 : 32 / mass,
                '含氧量': mass == 0 ? 0 : 16 * o / mass,
              };
            },
            formula: '含硫量 = 32 / 相对分子质量 × 100%',
            conclusion: '该硫的氧化物相对分子质量为 {相对分子质量}，含硫量约 {含硫量}。',
          ))
      .step(StepBuilder('设定 SO₂', '把氧原子个数调到 2。')
          .when('氧原子个数', 2.0))
      .step(StepBuilder('读出 SO₂ 含硫量', '32 ÷ 64 = 50%。')
          .whenNear('含硫量', 0.5, 0.02))
      .step(StepBuilder('切换为 SO₃', '氧原子个数改为 3，含硫量降为 40%。')
          .whenNear('含硫量', 0.4, 0.02))
      .question(QuestionBuilder('SO₂ 的相对分子质量是', QuestionType.numeric)
          .numeric('64', tol: 0.01, why: '32 + 16 × 2 = 64。')
          .knowledge('硫及其化合物'))
      .question(QuestionBuilder('SO₂ 中硫元素的质量分数约为', QuestionType.numeric)
          .numeric('0.5', tol: 0.02, why: '32 ÷ 64 = 50%。')
          .knowledge('硫及其化合物'))
      .question(QuestionBuilder('SO₂ 大量排放会造成', QuestionType.singleChoice)
          .choice(['温室效应', '酸雨', '臭氧层空洞', '白色污染'], [1],
              why: 'SO₂ 是形成酸雨的主要污染物之一。')
          .knowledge('硫及其化合物'))
      .build(),
];
