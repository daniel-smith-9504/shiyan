import 'dart:math' as math;

import '../domain/models.dart';
import '../engine/models/batch4_chem_bio.dart';
import '../engine/models/bio_more.dart';
import '../engine/models/misc.dart';
import 'builders.dart';

/// 初高中核心学科第二批补充：物理（光）、生物（细胞与遗传）、化学（反应与气体）

/// 以 10 为底的对数
double _log10(double x) => x <= 0 ? 0 : math.log(x) / math.ln10;

final List<Experiment> coreSubjectExperiments2 = [
  // ───────────────────── 初中物理：光 ─────────────────────
  ExperimentBuilder(
    id: 'phy-jr-mirror',
    title: '平面镜成像',
    subtitle: '像与物大小相等、左右相反',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8])
      .duration(30)
      .goal('知道平面镜所成像是虚像')
      .goal('知道像与物大小相等、到镜面距离相等')
      .goal('理解平面镜成像的左右相反')
      .apparatus('平面镜')
      .apparatus('光具座')
      .apparatus('蜡烛')
      .apparatus('玻璃板')
      .model(() => ParamCalcModel(
            params: [
              (key: 'objectDist', label: '物到镜面距离', value: 40, min: 10, max: 120, unit: 'cm'),
              (key: 'objectHeight', label: '物体高度', value: 15, min: 5, max: 40, unit: 'cm'),
            ],
            template: (p) {
              final d = p['objectDist']!;
              final h = p['objectHeight']!;
              // 平面镜：像距 = 物距，像高 = 物高
              return {
                '物距': d,
                '像距': d,
                '物高': h,
                '像高': h,
                '放大倍数': 1.0,
              };
            },
            formula: '平面镜成像：像距 = 物距，像高 = 物高',
            conclusion: '像距 {像距} cm，像高 {像高} cm，'
                '放大倍数 {放大倍数} 倍（虚像）',
          ))
      .step(StepBuilder('摆放蜡烛', '把物到镜面距离调到 40 cm，观察像与物的位置。')
          .when('物距', 40.0))
      .step(StepBuilder('换一支蜡烛', '把物体高度调到 25 cm，观察像高是否改变。')
          .when('像高', 25.0))
      .step(StepBuilder('拉远蜡烛', '把物到镜面距离调到 80 cm，观察像是否随物移动。')
          .when('物距', 80.0))
      .question(QuestionBuilder('平面镜所成的像是', QuestionType.singleChoice)
          .choice(['实像', '虚像', '放大的实像', '缩小的实像'], [1],
              why: '平面镜成的是虚像，像在镜后，无法在屏上承接。')
          .knowledge('平面镜成像'))
      .question(QuestionBuilder('人向平面镜走近时，他的像会', QuestionType.singleChoice)
          .choice(['变小', '变大', '不变', '先变大后变小'], [2],
              why: '平面镜成像像与物大小始终相等，只是不像物体本身那样随距离变化。')
          .knowledge('平面镜成像'))
      .question(QuestionBuilder('人站在平面镜前 2 m 处，他的像离他本人', QuestionType.numeric)
          .numeric('4', tol: 0.05, why: '像到镜面 2 m，人到像的距离为 2 + 2 = 4 m。')
          .knowledge('平面镜成像'))
      .question(QuestionBuilder('人向平面镜走近时，像与人的距离会变小。', QuestionType.trueFalse)
          .judge(true, why: '人到镜面的距离变小，像到镜面的距离同样变小，所以像与人更近了。')
          .knowledge('平面镜成像'))
      .build(),

  ExperimentBuilder(
    id: 'phy-jr-lens',
    title: '凸透镜成像规律',
    subtitle: '一倍焦距分虚实，二倍焦距分大小',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('知道凸透镜对光线有会聚作用')
      .goal('掌握一倍焦距分虚实、二倍焦距分大小的规律')
      .goal('会区分实像与虚像')
      .apparatus('光具座')
      .apparatus('凸透镜')
      .apparatus('蜡烛')
      .apparatus('光屏')
      .model(() => ParamCalcModel(
            params: [
              (key: 'focal', label: '焦距', value: 10, min: 5, max: 30, unit: 'cm'),
              (key: 'u', label: '物距', value: 30, min: 5, max: 120, unit: 'cm'),
              (key: 'height', label: '物高', value: 10, min: 2, max: 30, unit: 'cm'),
            ],
            template: (p) {
              final f = p['focal']!;
              final u = p['u']!;
              final h = p['height']!;
              // 1/f = 1/u + 1/v，u 为正；u < f 时 v 为负，表示虚像
              final v = (f * u) / (u - f);
              final m = (v / u).abs();
              return {
                '焦距': f,
                '物距': u,
                '像距': v,
                '物高': h,
                '像高': h * m,
                '放大倍数': m,
              };
            },
            formula: '1/f = 1/u + 1/v',
            conclusion: '像距 {像距} cm，放大倍数 {放大倍数} 倍'
                '（像距为负表示成的是虚像）',
          ))
      .step(StepBuilder('确定焦距', '把焦距设为 10 cm，物距设为 30 cm，观察像距。')
          .when('像距', 15.0))
      .step(StepBuilder('移到二倍焦距外', '把物距调到 40 cm，观察像变小、仍是实像。')
          .when('像距', 13.33))
      .step(StepBuilder('移到一倍焦距内', '把物距调到 8 cm，像距变成负值，说明成的是虚像。')
          .when('像距', -40.0))
      .question(QuestionBuilder('凸透镜焦距 10 cm，物距 25 cm 时成', QuestionType.singleChoice)
          .choice(['倒立缩小的实像', '倒立放大的实像', '正立放大的虚像', '不成像'], [0],
              why: '二倍焦距是 20 cm，物距 25 cm 大于 2f，成倒立、缩小的实像。')
          .knowledge('凸透镜成像'))
      .question(QuestionBuilder('凸透镜焦距 10 cm，物距 8 cm 时，成的像是', QuestionType.singleChoice)
          .choice(['倒立缩小的实像', '倒立放大的实像', '正立放大的虚像', '不成像'], [2],
              why: '物距小于焦距，成正立、放大的虚像，投影时能放大但不能用光屏承接。')
          .knowledge('凸透镜成像'))
      .question(QuestionBuilder('凸透镜成实像时像是倒立的，成虚像时像是正立的。', QuestionType.trueFalse)
          .judge(true, why: '这是凸透镜成像的重要规律，可以用来判断像的正倒。')
          .knowledge('凸透镜成像'))
      .question(QuestionBuilder('凸透镜焦距 10 cm，物距 15 cm 时，像距是', QuestionType.numeric)
          .numeric('30', tol: 0.05,
              why: '由 1/f = 1/u + 1/v 得 v = fu ÷ (u − f) = 10 × 15 ÷ 5 = 30 cm。')
          .knowledge('凸透镜成像'))
      .build(),

  // ───────────────────── 初中生物：细胞与遗传 ─────────────────────
  ExperimentBuilder(
    id: 'bio-jr-cell',
    title: '观察植物细胞',
    subtitle: '认识细胞壁、细胞膜与细胞核',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(30)
      .goal('知道动植物细胞的结构差异')
      .goal('知道细胞壁保护并支持细胞，细胞膜控制物质进出')
      .goal('知道细胞核内含遗传物质')
      .apparatus('显微镜')
      .apparatus('洋葱鳞片叶内表皮')
      .apparatus('载玻片')
      .apparatus('滴管')
      .model(CellStructureModel.new)
      .step(StepBuilder('观察细胞壁', '把结构切到细胞壁，读出它的功能。')
          .when('index', 0.0))
      .step(StepBuilder('观察细胞膜', '把结构切到细胞膜。')
          .when('index', 1.0))
      .step(StepBuilder('观察细胞核', '把结构切到细胞核。')
          .when('index', 3.0))
      .step(StepBuilder('观察叶绿体', '把结构切到叶绿体，对比动物细胞。')
          .when('index', 5.0))
      .question(QuestionBuilder('动物细胞和植物细胞都具有的结构是', QuestionType.multipleChoice)
          .multi(['细胞壁', '细胞膜', '细胞质', '细胞核'], [1, 2, 3],
              why: '细胞壁和叶绿体是植物细胞特有的，动物细胞没有。')
          .knowledge('细胞结构'))
      .question(QuestionBuilder('控制物质进出细胞的结构是', QuestionType.singleChoice)
          .choice(['细胞壁', '细胞膜', '细胞质', '细胞核'], [1],
              why: '细胞膜具有选择透过性，控制物质进出细胞。')
          .knowledge('细胞结构'))
      .question(QuestionBuilder('细胞核内含有的主要成分是', QuestionType.singleChoice)
          .choice(['叶绿素', '遗传物质', '淀粉', '脂肪'], [1],
              why: '细胞核内含遗传物质，是细胞的控制中心。')
          .knowledge('细胞结构'))
      .build(),

  ExperimentBuilder(
    id: 'bio-jr-gas-exchange',
    title: '肺泡与组织的气体交换',
    subtitle: '氧气和二氧化碳怎么搬家',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道肺泡是气体交换的主要场所')
      .goal('知道氧气进入血液、二氧化碳进入组织细胞')
      .goal('理解气体总是从浓度高处向浓度低处扩散')
      .apparatus('模拟肺泡装置')
      .apparatus('红色墨水')
      .apparatus('玻璃管')
      .model(BloodGasModel.new)
      .step(StepBuilder('肺泡处气体交换', '把气体交换部位切到肺泡处，读出血液成分。')
          .when('site', 0.0))
      .step(StepBuilder('组织处气体交换', '把气体交换部位切到组织处。')
          .when('site', 1.0))
      .question(QuestionBuilder('人体内进行气体交换的主要场所是', QuestionType.singleChoice)
          .choice(['鼻腔', '气管', '肺泡', '咽'], [2],
              why: '肺泡外缠绕着丰富的毛细血管，是气体交换的主要场所。')
          .knowledge('气体交换'))
      .question(QuestionBuilder('在组织处，血液中的氧气和二氧化碳的变化是', QuestionType.singleChoice)
          .choice(['氧气增多，二氧化碳减少', '氧气减少，二氧化碳增多',
            '两者都增多', '两者都减少'], [1],
              why: '组织细胞不断消耗氧气并产生二氧化碳，所以氧气进入组织、二氧化碳进入血液。')
          .knowledge('气体交换'))
      .question(QuestionBuilder('气体在肺泡与血液之间扩散的方向是由浓度高处到浓度低处。', QuestionType.trueFalse)
          .judge(true, why: '气体扩散总是从浓度高处向浓度低处，这是气体交换的基本规律。')
          .knowledge('气体交换'))
      .build(),

  ExperimentBuilder(
    id: 'bio-jr-variation',
    title: '生物的变异',
    subtitle: '子代和亲代长得不一样',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道生物的变异是普遍存在的')
      .goal('区分可遗传的变异与不可遗传的变异')
      .goal('知道变异为生物进化提供了原始材料')
      .apparatus('豌豆植株')
      .apparatus('玉米粒')
      .apparatus('对照组设置表')
      .model(() => ParamCalcModel(
            params: [
              (key: 'offspring', label: '变异个体数', value: 8, min: 0, max: 100, unit: '个'),
              (key: 'total', label: '后代总数', value: 100, min: 10, max: 200, unit: '个'),
              (key: 'heritable', label: '可遗传变异占比', value: 50, min: 0, max: 100, unit: '%'),
            ],
            template: (p) {
              final off = p['offspring']!;
              final total = p['total']!;
              final rate = total == 0 ? 0.0 : off / total * 100;
              final heritable = off * p['heritable']! / 100;
              return {
                '变异个体数': off,
                '后代总数': total,
                '变异频率': rate,
                '可遗传变异数': heritable,
                '不可遗传变异数': off - heritable,
              };
            },
            formula: '变异频率 = 变异个体数 ÷ 后代总数 × 100%',
            conclusion: '变异频率 {变异频率}%，其中可遗传变异 {可遗传变异数} 个，'
                '不可遗传变异 {不可遗传变异数} 个',
          ))
      .step(StepBuilder('统计变异个体', '把变异个体数设为 8，后代总数 100。')
          .when('变异频率', 8.0))
      .step(StepBuilder('放大样本', '把变异个体数调到 25，观察变异频率。')
          .when('变异频率', 25.0))
      .step(StepBuilder('区分两类变异', '把可遗传变异占比调到 100%，观察两类变异的分配。')
          .when('可遗传变异数', 25.0))
      .question(QuestionBuilder('晒黑皮肤、因锻炼而肌肉发达属于', QuestionType.singleChoice)
          .choice(['可遗传的变异', '不可遗传的变异', '有利变异', '不利变异'], [1],
              why: '由环境条件引起的性状改变只是表现型改变，遗传物质没变，不可遗传。')
          .knowledge('生物的变异'))
      .question(QuestionBuilder('生物的变异为生物的进化提供了原始材料。', QuestionType.trueFalse)
          .judge(true, why: '可遗传的变异为自然选择提供原材料，是生物进化的基础。')
          .knowledge('生物的变异'))
      .question(QuestionBuilder('下列属于可遗传变异的是', QuestionType.singleChoice)
          .choice(['晒黑的皮肤', '因锻炼肌肉发达', '果实中的种子', '割去麦穗的麦秆'], [2],
              why: '果实中的种子能长出新的植株，性状可传给后代，是可遗传的变异。')
          .knowledge('生物的变异'))
      .build(),

  // ───────────────────── 初中化学 ─────────────────────
  ExperimentBuilder(
    id: 'chem-jr-neutralization',
    title: '中和反应',
    subtitle: '酸和碱恰好完全反应',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('知道酸与碱作用生成盐和水的反应叫中和反应')
      .goal('知道中和反应的实质是氢离子和氢氧根离子结合成水')
      .goal('会用指示剂判断无明显现象的中和反应是否发生')
      .apparatus('烧杯')
      .apparatus('玻璃棒')
      .apparatus('酚酞试液')
      .apparatus('稀盐酸')
      .apparatus('氢氧化钠溶液')
      .model(() => ParamCalcModel(
            params: [
              (key: 'hcl', label: '盐酸的物质的量', value: 2, min: 0, max: 20, unit: 'mmol'),
              (key: 'naoh', label: '氢氧化钠的物质的量', value: 2, min: 0, max: 20, unit: 'mmol'),
              (key: 'volume', label: '混合后总体积', value: 100, min: 50, max: 300, unit: 'mL'),
            ],
            template: (p) {
              final hcl = p['hcl']!;
              final naoh = p['naoh']!;
              final v = p['volume']!;
              final reacted = hcl < naoh ? hcl : naoh;
              final excessAcid = hcl - reacted;
              final excessBase = naoh - reacted;
              // 剩余量换算成 mol/L 后求 pH
              final acidConc = excessAcid / v; // mmol/mL = mol/L
              final baseConc = excessBase / v;
              double ph;
              if (excessAcid > 0.0001) {
                ph = -_log10(acidConc);
              } else if (excessBase > 0.0001) {
                ph = 14 + _log10(baseConc);
              } else {
                ph = 7.0;
              }
              return {
                '盐酸的物质的量': hcl,
                '氢氧化钠的物质的量': naoh,
                '反应掉的部分': reacted,
                '剩余氢离子': excessAcid,
                '剩余氢氧根': excessBase,
                'pH': ph,
              };
            },
            formula: 'H+ + OH- → H2O',
            conclusion: '反应后溶液 pH 约 {pH}，'
                '剩余氢离子 {剩余氢离子} mmol，剩余氢氧根 {剩余氢氧根} mmol',
          ))
      .step(StepBuilder('恰好完全反应', '把盐酸和氢氧化钠都设为 2 mmol，观察酚酞刚好褪色。')
          .when('pH', 7.0))
      .step(StepBuilder('酸过量', '把盐酸加到 4 mmol，溶液变酸性。')
          .when('pH', 1.70))
      .step(StepBuilder('改为碱过量', '把盐酸调回 2 mmol、氢氧化钠加到 5 mmol，溶液变碱性。')
          .when('pH', 12.48))
      .question(QuestionBuilder('中和反应的实质是', QuestionType.singleChoice)
          .choice(['H+ 和 OH- 结合成水分子', '酸和碱直接反应',
            '生成盐和水', '生成氢气'], [0],
              why: '酸和碱反应的实质是 H+ 与 OH- 结合生成水分子。')
          .knowledge('中和反应'))
      .question(QuestionBuilder('下列物质与盐酸发生中和反应的是', QuestionType.singleChoice)
          .choice(['铁', '氧化铜', '氢氧化钠', '碳酸钠'], [2],
              why: '氢氧化钠是碱，与盐酸反应生成氯化钠和水，属于中和反应。')
          .knowledge('中和反应'))
      .question(QuestionBuilder('向氢氧化钠溶液中滴加稀盐酸，溶液 pH 会逐渐减小。', QuestionType.trueFalse)
          .judge(true, why: '加入的酸不断消耗氢氧根离子，溶液碱性减弱，pH 逐渐减小到 7 再变小。')
          .knowledge('中和反应'))
      .build(),

  ExperimentBuilder(
    id: 'chem-jr-gas-volume',
    title: '气体体积与压强的关系',
    subtitle: '一定质量的气体，压强越大体积越小',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(30)
      .goal('知道在温度一定时，压强与体积成反比')
      .goal('知道压强一定时，一定质量的气体体积越大温度越高')
      .goal('会用 pV = nRT 做简单估算')
      .apparatus('注射器')
      .apparatus('压强传感器')
      .apparatus('温度计')
      .apparatus('密封容器')
      .model(() => ParamCalcModel(
            params: [
              (key: 'volume', label: '气体体积', value: 2, min: 0.5, max: 10, unit: 'L'),
              (key: 'temp', label: '温度', value: 27, min: 0, max: 200, unit: '℃'),
            ],
            template: (p) {
              final v = p['volume']!;
              final t = p['temp']!;
              const r = 8.31;
              const n = 0.08; // 固定物质的量
              final tK = t + 273.15;
              final pk = n * r * tK / v;
              return {
                '体积': v,
                '温度': t,
                '物质的量': n,
                '压强': pk,
                '体积温度积': v * tK,
              };
            },
            formula: 'pV = nRT',
            conclusion: '物质的量固定为 {物质的量} mol，'
                '体积 {体积} L、温度 {温度} ℃ 时压强为 {压强} kPa',
          ))
      .step(StepBuilder('记录初始状态', '把体积设为 2 L、温度 27 ℃，读出压强。')
          .when('压强', 99.77))
      .step(StepBuilder('等温压缩', '把体积调到 1 L，压强应该变成约两倍。')
          .when('压强', 199.54))
      .step(StepBuilder('等压升温', '把温度调到 100 ℃、体积扩到 2.49 L，压强又回到约 100 kPa。')
          .when('压强', 99.63))
      .question(QuestionBuilder('温度和体积一定时，气体的压强与', QuestionType.singleChoice)
          .choice(['质量成正比', '物质的量成正比', '密度成反比', '摩尔质量成正比'], [1],
              why: '由 pV = nRT 可知，当 V、T 一定时 p 与 n 成正比。')
          .knowledge('气体压强'))
      .question(QuestionBuilder('把 2 L、100 kPa 的气体等温压缩到 1 L，压强变为', QuestionType.numeric)
          .numeric('200', tol: 0.05,
              why: '等温条件下 p₁V₁ = p₂V₂，所以 p₂ = 100 × 2 ÷ 1 = 200 kPa。')
          .knowledge('气体压强'))
      .question(QuestionBuilder('一定质量的气体，压强一定时温度升高，体积会变大。', QuestionType.trueFalse)
          .judge(true, why: '由 pV = nRT 可知，p、n 一定时 V 与热力学温度 T 成正比。')
          .knowledge('气体压强'))
      .build(),
];
