import '../domain/models.dart';
import '../engine/models/core_lab2.dart';
import 'builders.dart';

/// 初高中核心学科第三批补充：高中物理（振动与电磁感应）、高中化学（结构与平衡）、
/// 高中生物（稳态）、初中生物（神经分级调节）
final List<Experiment> coreSubjectExperiments3 = [
  // ───────────────────── 高中物理：机械振动 ─────────────────────
  ExperimentBuilder(
    id: 'phy-sr-shm',
    title: '简谐运动',
    subtitle: '弹簧振子的周期与振幅无关',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道简谐运动的位移随时间按正弦或余弦规律变化')
      .goal('会用 T = 2π√(m/k) 计算固有周期')
      .goal('理解周期只由振子本身属性决定，与振幅无关')
      .apparatus('弹簧振子')
      .apparatus('刻度尺')
      .apparatus('秒表')
      .model(SimpleHarmonicModel.new)
      .step(StepBuilder('测定固有周期', '把劲度系数设为 20 N/m、质量 0.5 kg，读出周期。')
          .when('period', 0.99))
      .step(StepBuilder('减小劲度系数', '把劲度系数调到 10 N/m，观察周期变长。')
          .when('period', 1.41))
      .step(StepBuilder('增大振幅', '把振幅调到 15 cm，观察周期不变。')
          .when('amplitude', 15.0))
      .question(QuestionBuilder('简谐运动的周期只由下列哪两个量决定', QuestionType.multipleChoice)
          .multi(['振幅', '振子质量', '弹簧劲度系数', '初相位'], [1, 2],
              why: 'T = 2π√(m/k)，周期只与振子质量和弹簧劲度系数有关，与振幅、初相位无关。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('弹簧振子的振幅增大到原来的 2 倍，周期将', QuestionType.singleChoice)
          .choice(['变为原来的 2 倍', '变为原来的 4 倍', '保持不变', '变为原来的一半'], [2],
              why: '周期与振幅无关，振幅只影响能量和最大速度。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('某弹簧振子 k = 20 N/m、m = 0.5 kg，周期约为', QuestionType.numeric)
          .numeric('0.99', tol: 0.03,
              why: 'T = 2π√(0.5 ÷ 20) = 2π × 0.158 ≈ 0.99 s。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('回复力 F = -kx 中的负号表示回复力方向总与位移方向相反。', QuestionType.trueFalse)
          .judge(true, why: '负号体现回复力的「阻碍变化」特点，这是简谐运动回复力的定义。')
          .knowledge('简谐运动'))
      .build(),

  // ───────────────────── 高中物理：电磁感应 ─────────────────────
  ExperimentBuilder(
    id: 'phy-sr-induction-energy',
    title: '电磁感应与能量转化',
    subtitle: '机械能转化为电能再转化为内能',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.measure,
  )
      .forGrades([11, 12])
      .duration(35)
      .goal('会用 E = n ΔΦ/Δt 计算感应电动势')
      .goal('会由欧姆定律求感应电流')
      .goal('理解电磁感应中的能量转化与能量守恒')
      .apparatus('蹄形磁铁')
      .apparatus('多匝线圈')
      .apparatus('灵敏电流计')
      .apparatus('滑动变阻器')
      .model(InductionEnergyModel.new)
      .step(StepBuilder('测定感应电动势', '把线圈设为 100 匝、磁通量变化率 2 Wb/s，读出电动势。')
          .when('emf', 200.0))
      .step(StepBuilder('增加匝数', '把线圈加到 300 匝，观察电动势变成三倍。')
          .when('emf', 600.0))
      .step(StepBuilder('增大电阻', '把电阻调到 30 Ω，观察电流减小、功率变化。')
          .when('current', 20.0))
      .question(QuestionBuilder('根据法拉第电磁感应定律，感应电动势的大小与下列哪个量无关', QuestionType.singleChoice)
          .choice(['线圈匝数', '磁通量变化率', '导线电阻', '切割磁感线的速度'], [2],
              why: 'E = n ΔΦ/Δt，与匝数、磁通量变化率有关；电阻只影响电流和功率，不影响电动势。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('线圈 100 匝，磁通量变化率 2 Wb/s，感应电动势是', QuestionType.numeric)
          .numeric('200', tol: 0.05, why: 'E = n ΔΦ/Δt = 100 × 2 = 200 V。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('楞次定律指出，感应电流的磁场总是', QuestionType.singleChoice)
          .choice(['与原磁场方向相同', '阻碍引起感应电流的磁通量变化',
            '与导体运动方向相同', '永远沿逆时针方向'], [1],
              why: '楞次定律的「阻碍」是负反馈的体现，也是能量守恒的必然结果。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('磁铁匀速靠近线圈时，线圈中产生稳定的感应电流。', QuestionType.trueFalse)
          .judge(false,
              why: '感应电流取决于磁通量的变化率。匀速靠近时变化率恒定，但加速靠近时电流会变大。')
          .knowledge('电磁感应'))
      .build(),

  // ───────────────────── 高中化学：物质结构与性质 ─────────────────────
  ExperimentBuilder(
    id: 'chem-sr-periodic',
    title: '元素周期律',
    subtitle: '同周期同主族的性质递变',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道原子序数与元素在周期表中位置的关系')
      .goal('掌握同周期元素性质递变规律')
      .goal('掌握同主族元素性质递变规律')
      .apparatus('元素周期表挂图')
      .apparatus('元素卡片')
      .apparatus('原子半径模型')
      .model(PeriodicTrendModel.new)
      .step(StepBuilder('选中氢', '把元素切到氢，读出它的周期、族与原子半径。')
          .when('index', 0.0))
      .step(StepBuilder('切到钠', '把元素切到钠，观察同主族元素原子半径的变化。')
          .when('index', 9.0))
      .step(StepBuilder('切到氯', '把元素切到氯，观察同周期从左到右的递变。')
          .when('index', 15.0))
      .question(QuestionBuilder('同一周期从左到右，元素的原子半径', QuestionType.singleChoice)
          .choice(['逐渐增大', '逐渐减小', '先增大后减小', '保持不变'], [1],
              why: '同周期核电荷数依次增大，核对电子的吸引力增强，原子半径逐渐减小。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('同一主族从上到下，元素的第一电离能', QuestionType.singleChoice)
          .choice(['逐渐增大', '逐渐减小', '保持不变', '先减小后增大'], [1],
              why: '同主族从上到下电子层数增多，原子半径增大，最外层电子更容易失去，第一电离能减小。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('钠原子与氢原子同主族，钠的原子半径比氢', QuestionType.singleChoice)
          .choice(['大', '小', '相等', '无法判断'], [0],
              why: '同主族从上到下电子层数增加，原子半径增大，所以钠的原子半径比氢大得多。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('氮、氧、氟的第一电离能比同周期的相邻元素明显偏高。', QuestionType.trueFalse)
          .judge(true,
              why: '氮的 2p 轨道处于半充满稳定状态，氧与氟的 2p 轨道为全充满状态，'
                  '所以它们的第一电离能出现反常升高。')
          .knowledge('元素周期律'))
      .build(),

  // ───────────────────── 高中化学：化学反应原理 ─────────────────────
  ExperimentBuilder(
    id: 'chem-sr-equilibrium',
    title: '化学平衡常数',
    subtitle: '用浓度商判断反应方向',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(35)
      .goal('理解化学平衡常数只与温度有关')
      .goal('会用浓度商 Q 与 K 比较判断反应方向')
      .goal('知道改变浓度或压强不改变 K')
      .apparatus('反应器模型')
      .apparatus('浓度卡尺')
      .apparatus('恒温浴')
      .model(EquilibriumConstantModel.new)
      .step(StepBuilder('建立初始平衡', '把浓度设为 A=1、B=1、C=0.5、D=0.5，温度 100 ℃。')
          .when('q', 0.25))
      .step(StepBuilder('增大生成物浓度', '把 c(C) 调到 1.0，观察 Q 变大而 K 不变。')
          .when('q', 0.5))
      .step(StepBuilder('升高温度', '把温度调到 200 ℃，观察 K 随之改变。')
          .when('k', 0.25))
      .question(QuestionBuilder('化学平衡常数 K 的大小主要取决于', QuestionType.singleChoice)
          .choice(['反应物的浓度', '生成物的浓度', '温度', '压强'], [2],
              why: '平衡常数是温度的函数，与浓度、压强、催化剂均无关。')
          .knowledge('化学平衡'))
      .question(QuestionBuilder('当浓度商 Q 小于平衡常数 K 时，反应将', QuestionType.singleChoice)
          .choice(['正向进行', '逆向进行', '立即停止', '保持不变'], [0],
              why: 'Q < K 表示生成物相对不足，反应正向进行直至 Q = K。')
          .knowledge('化学平衡'))
      .question(QuestionBuilder('改变反应物的浓度会改变平衡常数 K。', QuestionType.trueFalse)
          .judge(false,
              why: '改变浓度只改变浓度商 Q，使平衡发生移动，但 K 只由温度决定，保持不变。')
          .knowledge('化学平衡'))
      .question(QuestionBuilder('对于吸热反应，升高温度时平衡常数 K 将', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增后减'], [0],
              why: '升高温度有利于吸热反应正向进行，平衡向右移动，K 增大。')
          .knowledge('化学平衡'))
      .build(),

  // ───────────────────── 高中生物：稳态与调节 ─────────────────────
  ExperimentBuilder(
    id: 'bio-sr-homeostasis',
    title: '内环境与稳态',
    subtitle: '体温与血糖的调节',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道内环境由血浆、组织液和淋巴液组成')
      .goal('理解稳态是相对稳定而非恒定不变')
      .goal('会用体温、血糖的正常范围判断稳态是否失调')
      .apparatus('体温计')
      .apparatus('血糖试纸')
      .apparatus('恒温水浴')
      .model(HomeostasisModel.new)
      .step(StepBuilder('测量基线', '把体温设为 37 ℃、血糖 5 mmol/L、胰岛素 50%。')
          .when('stableTemp', 37.0))
      .step(StepBuilder('体温升高', '把体温调到 39 ℃，观察调节后的回落。')
          .when('stableTemp', 36.0))
      .step(StepBuilder('血糖升高并加强分泌', '把血糖调到 8 mmol/L、胰岛素 80%，观察血糖回落。')
          .when('stableGlucose', 5.98))
      .step(StepBuilder('低血糖', '把血糖调到 3 mmol/L，观察肝糖原的补充作用。')
          .when('stableGlucose', 3.95))
      .question(QuestionBuilder('人体内环境由下列哪些液体构成', QuestionType.multipleChoice)
          .multi(['血浆', '组织液', '淋巴液', '细胞内液'], [0, 1, 2],
              why: '细胞内液属于细胞内环境，不属于内环境；内环境由血浆、组织液和淋巴液构成。')
          .knowledge('内环境'))
      .question(QuestionBuilder('正常人的血糖浓度范围是', QuestionType.singleChoice)
          .choice(['3.9 ~ 6.1 mmol/L', '1.0 ~ 3.0 mmol/L', '7.0 ~ 10.0 mmol/L',
            '10 ~ 15 mmol/L'], [0],
              why: '正常空腹血糖为 3.9 ~ 6.1 mmol/L，低于 3.9 为低血糖，高于 6.1 为高血糖。')
          .knowledge('血糖调节'))
      .question(QuestionBuilder('内环境的稳态是指内环境的成分和理化性质保持恒定不变。', QuestionType.trueFalse)
          .judge(false,
              why: '稳态是相对稳定，成分和理化性质会在一定范围内波动，而不是恒定不变。')
          .knowledge('内环境稳态'))
      .question(QuestionBuilder('调节血糖浓度最主要的激素是胰岛素和胰高血糖素。', QuestionType.singleChoice)
          .choice(['胰岛素和胰高血糖素', '甲状腺激素和生长激素', '肾上腺素和皮质醇',
            '促甲状腺激素和抗利尿激素'], [0],
              why: '胰岛素降低血糖，胰高血糖素升高血糖，二者共同维持血糖稳态。')
          .knowledge('血糖调节'))
      .build(),

  // ───────────────────── 初中生物：神经系统的分级调节 ─────────────────────
  ExperimentBuilder(
    id: 'bio-jr-hierarchy',
    title: '神经系统的分级调节',
    subtitle: '大脑皮层如何调控脊髓',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道脊髓、脑干和大脑皮层各是哪个级别的中枢')
      .goal('理解低级中枢受高级中枢的调控')
      .goal('知道条件反射需要大脑皮层参与')
      .apparatus('青蛙标本')
      .apparatus('脊髓损毁模型')
      .apparatus('反射弧示意装置')
      .model(HierarchyModel.new)
      .step(StepBuilder('完整中枢', '保持大脑皮层完整，刺激强度设为 40%。')
          .when('cortex', 1.0))
      .step(StepBuilder('增强刺激', '把刺激强度调到 80%，观察反射完成率不变。')
          .when('stimulus', 80.0))
      .step(StepBuilder('损毁大脑皮层', '把大脑皮层切到「已损毁」，观察自主运动消失。')
          .when('voluntary', 0.0))
      .question(QuestionBuilder('下列关于神经系统的说法正确的是', QuestionType.singleChoice)
          .choice(['脊髓是最高级中枢', '脑干调节呼吸心跳', '大脑皮层只管说话',
            '低级中枢不受高级中枢调控'], [1],
              why: '大脑皮层是最高级中枢，脑干调节呼吸心跳，脊髓是反射中枢，'
                  '且低级中枢受高级中枢调控。')
          .knowledge('神经系统的分级调节'))
      .question(QuestionBuilder('「谈虎色变」这一反射活动所涉及的神经中枢是', QuestionType.singleChoice)
          .choice(['大脑皮层', '脊髓', '脑干', '神经'],
              [0],
              why: '「谈虎色变」是后天形成的条件反射，必须有大脑皮层的语言中枢参与；'
                  '膝跳反射是非条件反射，反射中枢在脊髓。')
          .knowledge('条件反射与非条件反射'))
      .question(QuestionBuilder('完成膝跳反射的神经中枢位于', QuestionType.singleChoice)
          .choice(['大脑皮层', '脊髓', '脑干', '小脑'], [1],
              why: '膝跳反射的反射中枢在脊髓，不需要大脑皮层参与。')
          .knowledge('神经系统的分级调节'))
      .question(QuestionBuilder('「谈虎色变」属于条件反射，需要大脑皮层参与。', QuestionType.trueFalse)
          .judge(true,
              why: '条件反射是后天在生活过程中通过学习和经验积累形成的，'
                  '与大脑皮层的语言中枢有关。')
          .knowledge('条件反射与非条件反射'))
      .build(),
];
