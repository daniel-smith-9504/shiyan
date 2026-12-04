import '../domain/models.dart';
import '../engine/models/core_lab2.dart';
import '../engine/models/misc.dart';
import 'builders.dart';

/// 初高中核心学科第三批补充：
/// 高中物理（机械振动、电磁感应）、高中化学（元素周期律、化学平衡）、
/// 高中生物（内环境稳态）、初中生物（神经系统的分级调节）
final List<Experiment> coreSubjectExperiments3 = [
  // ───────────────────── 高中物理 ─────────────────────
  ExperimentBuilder(
    id: 'phy-sr-shm',
    title: '简谐运动',
    subtitle: '弹簧振子的位移、速度与能量',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11])
      .duration(35)
      .goal('知道简谐运动的位移随时间按正弦或余弦规律变化')
      .goal('会计算周期 T = 2π√(m/k)')
      .goal('理解简谐运动中动能与势能相互转化、机械能守恒')
      .apparatus('弹簧振子')
      .apparatus('刻度尺')
      .apparatus('秒表')
      .apparatus('光电门')
      .model(SimpleHarmonicModel.new)
      .step(StepBuilder('建立固有周期', '把劲度系数设为 20 N/m、质量 0.5 kg，观察周期读数。')
          .when('period', 0.99))
      .step(StepBuilder('减小劲度系数', '把劲度系数调到 10 N/m，周期应该变长。')
          .when('period', 1.40))
      .step(StepBuilder('增大振幅', '把振幅调到 15 cm，观察周期不变。')
          .when('amplitude', 15.0))
      .question(QuestionBuilder('弹簧振子的周期只与下列哪组量有关', QuestionType.singleChoice)
          .choice(['振幅和质量', '质量和劲度系数', '振幅和劲度系数', '位移和速度'], [1],
              why: '对理想弹簧振子，T = 2π√(m/k)，与振幅无关。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('简谐运动中回复力 F 与位移 x 的关系是', QuestionType.singleChoice)
          .choice(['F = kx', 'F = -kx', 'F = kx²', 'F = k/x'], [1],
              why: '回复力方向总与位移方向相反，F = -kx，这是简谐运动的核心特征。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('弹簧振子振幅增大为原来的两倍，最大速度也增大为原来的两倍。', QuestionType.trueFalse)
          .judge(true, why: '简谐运动最大速度 v = Aω，振幅与角频率的乘积，振幅加倍则最大速度加倍。')
          .knowledge('简谐运动'))
      .question(QuestionBuilder('劲度系数 k = 50 N/m、质量 m = 0.5 kg 的弹簧振子，其周期约为', QuestionType.numeric)
          .numeric('0.63', tol: 0.05,
              why: 'T = 2π√(m/k) = 2π√(0.5/50) = 2π × 0.1 ≈ 0.63 s。')
          .knowledge('简谐运动'))
      .build(),

  ExperimentBuilder(
    id: 'phy-sr-induction',
    title: '电磁感应中的能量转化',
    subtitle: '感应电动势、电流与发热功率',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(35)
      .goal('会用 E = n ΔΦ/Δt 计算感应电动势')
      .goal('理解感应电流的方向遵循楞次定律')
      .goal('理解能量转化：外力做功转化为电能再转化为内能')
      .apparatus('蹄形磁铁')
      .apparatus('灵敏电流计')
      .apparatus('线圈')
      .apparatus('滑动变阻器')
      .model(InductionEnergyModel.new)
      .step(StepBuilder('让磁铁穿过线圈', '把磁通量变化率设为 2 Wb/s、线圈 100 匝。')
          .when('emf', 200.0))
      .step(StepBuilder('增加匝数', '把线圈匝数调到 300 匝，观察电动势变为三倍。')
          .when('emf', 600.0))
      .step(StepBuilder('接入电阻', '把电阻调到 20 Ω，观察电流与功率的变化。')
          .when('current', 30.0))
      .question(QuestionBuilder('感应电动势的大小与下列哪个量无关', QuestionType.singleChoice)
          .choice(['线圈匝数', '磁通量变化率', '切割磁感线的速度', '电路中的电阻'], [3],
              why: 'E = n ΔΦ/Δt 只与匝数、磁通量变化率有关；电阻只影响电流大小。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('楞次定律的内容可以用下列哪句话概括', QuestionType.singleChoice)
          .choice(['感应电流的磁场总要阻碍引起感应电流的磁通量的变化',
            '感应电流的磁场总要阻碍磁通量的变化',
            '感应电流的磁场与原磁场方向相反',
            '感应电流总要反抗引起它的原因'], [3],
              why: '楞次定律：感应电流的磁场总要阻碍引起感应电流的磁通量的变化，'
                  '即「反抗变化」而不是「反抗原磁场」。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('把磁铁插入线圈时手会感到阻力，这说明能量转化是外力做功转化为电能再转化为内能。', QuestionType.trueFalse)
          .judge(true, why: '安培力阻碍磁铁运动，外力必须额外做功，这部分能量最终转化为线圈的焦耳热。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('线圈匝数 100 匝、磁通量变化率 2 Wb/s，感应电动势为', QuestionType.numeric)
          .numeric('200', tol: 0.05, why: 'E = n ΔΦ/Δt = 100 × 2 = 200 V。')
          .knowledge('电磁感应'))
      .build(),

  // ───────────────────── 高中化学 ─────────────────────
  ExperimentBuilder(
    id: 'chem-sr-periodic-trend',
    title: '元素周期律',
    subtitle: '同周期与同主族的性质递变',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11])
      .duration(30)
      .goal('知道原子序数与元素在周期表中位置的关系')
      .goal('掌握同周期、同主族元素性质的递变规律')
      .goal('理解原子半径与第一电离能的变化原因')
      .apparatus('元素周期表挂图')
      .apparatus('元素卡片')
      .apparatus('原子结构模型')
      .model(PeriodicTrendModel.new)
      .step(StepBuilder('选一个第二周期元素', '把元素切到氮（N），看它的周期与族。')
          .when('index', 5.0))
      .step(StepBuilder('横向比较', '把元素切到氟（F），观察第一电离能增大。')
          .when('index', 7.0))
      .step(StepBuilder('换到第三周期', '把元素切到氯（Cl），同主族从上到下比较。')
          .when('index', 15.0))
      .question(QuestionBuilder('同周期从左到右，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['原子半径逐渐增大', '原子半径逐渐减小', '第一电离能总体增大', '非金属性逐渐增强'],
              [1, 2, 3],
              why: '同周期从左到右核电荷数增大而电子层数不变，半径减小、核对电子吸引力增强，'
                  '第一电离能与非金属性总体增大。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('下列元素中第一电离能最大的是', QuestionType.singleChoice)
          .choice(['Li', 'C', 'N', 'O'], [2],
              why: '氮的 2p 轨道处于半充满稳定结构，第一电离能反常地高于氧。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('同主族从上到下，原子半径增大、第一电离能减小。', QuestionType.trueFalse)
          .judge(true, why: '同主族元素电子层数增多，半径增大，对最外层电子的束缚减弱，第一电离能减小。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('某元素的原子序数为 16，它位于第 3 周期第 VIA 族。', QuestionType.trueFalse)
          .judge(true, why: '16 号元素是硫，位于第三周期第 VIA 族（第 16 族）。')
          .knowledge('元素周期律'))
      .build(),

  ExperimentBuilder(
    id: 'chem-sr-equilibrium-k',
    title: '化学平衡常数',
    subtitle: '用浓度商判断反应方向',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(30)
      .goal('理解平衡常数的表达式与意义')
      .goal('会用浓度商 Q 与 K 比较判断反应方向')
      .goal('知道平衡常数只与温度有关')
      .apparatus('反应釜')
      .apparatus('浓度传感器')
      .apparatus('恒温槽')
      .model(EquilibriumConstantModel.new)
      .step(StepBuilder('建立初始平衡', '把各物质浓度设为 A=1、B=1、C=0.5、D=0.5，温度 100 ℃。')
          .when('q', 0.25))
      .step(StepBuilder('增大生成物浓度', '把 c(C) 调到 1.0，观察 Q 变大而 K 不变。')
          .when('q', 0.5))
      .step(StepBuilder('升高温度', '把温度调到 200 ℃，观察 K 随之改变。')
          .when('k', 0.25))
      .question(QuestionBuilder('对于反应 A + B ⇌ C + D，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['K 只与温度有关', 'K 只与浓度有关', '增大压强 K 不变', '催化剂能改变 K'],
              [0, 2],
              why: '平衡常数只与温度有关，浓度、压强、催化剂都不改变 K，只影响平衡移动方向与快慢。')
          .knowledge('化学平衡常数'))
      .question(QuestionBuilder('某温度下 K = 0.25，当 Q = 0.5 时反应将', QuestionType.singleChoice)
          .choice(['正向进行', '逆向进行', '处于平衡状态', '无法判断'], [1],
              why: 'Q > K 时生成物相对过多，反应向逆反应方向进行。')
          .knowledge('化学平衡常数'))
      .question(QuestionBuilder('升高温度一定会使放热反应的平衡常数增大。', QuestionType.trueFalse)
          .judge(false, why: '升高温度使放热反应平衡向吸热方向移动，K 减小；吸热反应的 K 才会增大。')
          .knowledge('化学平衡常数'))
      .build(),

  // ───────────────────── 高中生物 ─────────────────────
  ExperimentBuilder(
    id: 'bio-sr-homeostasis',
    title: '内环境与稳态调节',
    subtitle: '体温与血糖维持在什么范围',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11])
      .duration(35)
      .goal('知道内环境由血浆、组织液和细胞内液组成')
      .goal('理解稳态是相对稳定而不是恒定不变')
      .goal('知道体温与血糖的正常范围及其调节方式')
      .apparatus('恒温水浴锅')
      .apparatus('体温计')
      .apparatus('血糖试纸')
      .apparatus('注射器')
      .model(HomeostasisModel.new)
      .step(StepBuilder('测量基线', '把体温设为 37 ℃、血糖 5 mmol/L。')
          .when('stableTemp', 37.0))
      .step(StepBuilder('体温升高', '把体温调到 39 ℃，观察调节后的回落。')
          .when('stableTemp', 36.0))
      .step(StepBuilder('血糖升高并加强分泌', '把血糖调到 8 mmol/L、胰岛素 80%，观察血糖回落。')
          .when('stableGlucose', 5.98))
      .step(StepBuilder('低血糖', '把血糖调到 3 mmol/L，观察肝糖原的补充作用。')
          .when('stableGlucose', 3.95))
      .question(QuestionBuilder('人体内环境的组成是', QuestionType.multipleChoice)
          .multi(['血浆', '组织液', '细胞内液', '淋巴'], [0, 1, 2, 3],
              why: '内环境即细胞外液，包括血浆、组织液和淋巴；细胞内液属于细胞内环境，不算内环境。')
          .knowledge('内环境'))
      .question(QuestionBuilder('正常成人的血糖浓度范围是', QuestionType.singleChoice)
          .choice(['1.0 ~ 3.0 mmol/L', '3.9 ~ 6.1 mmol/L', '7.0 ~ 10.0 mmol/L', '10 ~ 15 mmol/L'], [1],
              why: '正常人空腹血糖为 3.9 ~ 6.1 mmol/L。')
          .knowledge('稳态调节'))
      .question(QuestionBuilder('稳态是指内环境的成分和理化性质保持恒定不变。', QuestionType.trueFalse)
          .judge(false, why: '稳态是相对稳定，在正常范围内小幅波动，不是恒定不变。')
          .knowledge('稳态调节'))
      .question(QuestionBuilder('胰岛素的主要作用是', QuestionType.singleChoice)
          .choice(['升高血糖', '降低血糖', '促进糖原分解', '抑制细胞呼吸'], [1],
              why: '胰岛素促进组织细胞摄取、利用和储存葡萄糖，使血糖降低；胰高血糖素作用相反。')
          .knowledge('稳态调节'))
      .build(),

  // ───────────────────── 初中生物 ─────────────────────
  ExperimentBuilder(
    id: 'bio-jr-hierarchy',
    title: '神经系统的分级调节',
    subtitle: '大脑皮层与脊髓各管什么',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道神经系统分中枢神经系统和周围神经系统')
      .goal('知道脊髓是反射中枢，脑干调节呼吸心跳，大脑皮层是最高级中枢')
      .goal('理解低级中枢受高级中枢调控')
      .apparatus('青蛙标本')
      .apparatus('脊髓损毁模型')
      .apparatus('反射弧示意图')
      .model(HierarchyModel.new)
      .step(StepBuilder('刺激脊髓', '把刺激强度设为 40%，观察反射完成情况。')
          .when('stimulus', 40.0))
      .step(StepBuilder('损毁大脑皮层', '把大脑皮层切到「已损毁」，观察高级中枢的反应消失。')
          .when('cortex', 0.0))
      .step(StepBuilder('恢复大脑皮层', '把大脑皮层切回「有」，自主运动恢复。')
          .when('cortex', 1.0))
      .question(QuestionBuilder('神经系统的最高级中枢是', QuestionType.singleChoice)
          .choice(['脑干', '脊髓', '大脑皮层', '小脑'], [2],
              why: '大脑皮层是调节人体生理活动的最高级中枢。')
          .knowledge('神经系统'))
      .question(QuestionBuilder('下列关于反射的叙述正确的是', QuestionType.multipleChoice)
          .multi(['反射的结构基础是反射弧', '反射弧包括感受器、传入神经、神经中枢、传出神经和效应器',
            '反射必须大脑皮层参与', '膝跳反射是非条件反射'], [0, 1, 3],
              why: '反射不一定需要大脑皮层参与，膝跳反射的神经中枢在脊髓。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('成年人可以有意识地控制排尿，而婴儿不能，这说明脊髓受大脑皮层的调控。', QuestionType.trueFalse)
          .judge(true, why: '婴儿的排尿反射中枢在脊髓，成年后大脑皮层发育成熟可以调控脊髓。')
          .knowledge('神经调节'))
      .build(),
];
