import '../domain/models.dart';
import '../engine/models/bio_tech_batch3.dart';
import '../engine/models/chemistry_batch3.dart';
import '../engine/models/core_lab2.dart';
import '../engine/models/physics_batch3.dart';
import 'builders.dart';

/// 第三批扩充：物理 20 个、化学 10 个、生物与科技 10 个，共 40 个实验
final List<Experiment> batch3Experiments = [
  // ───────────── 光的直线传播 ─────────────
  ExperimentBuilder(
    id: 'phy-shadow',
    title: '影子的形成与光沿直线传播',
    subtitle: '影子长度随光源位置怎么变',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道光在同种均匀介质中沿直线传播')
      .goal('会用相似三角形估算影长')
      .apparatus('手电筒')
      .apparatus('小木棒')
      .apparatus('白纸屏')
      .apparatus('刻度尺')
      .model(ShadowModel.new)
      .step(StepBuilder('设置装置', '光源高 3 m，物体高 1 m，物体到光屏 6 m。')
          .when('lightHeight', 3.0)
          .when('objectHeight', 1.0))
      .step(StepBuilder('读取影长', '由相似三角形算出光屏上的影长。')
          .atLeast('shadow', 1.0))
      .step(StepBuilder('降低光源', '把光源高度改为 2 m，观察影子变化。')
          .when('lightHeight', 2.0))
      .step(StepBuilder('比较影长', '比较两次的影长。')
          .atLeast('shadow', 5.0))
      .question(QuestionBuilder('影子的形成说明光在同种均匀介质中', QuestionType.singleChoice)
          .choice(['沿直线传播', '沿曲线传播', '速度越来越快', '会转弯'], [0],
              why: '影子是小孔成像的原理，说明光沿直线传播。')
          .knowledge('光的直线传播'))
      .question(QuestionBuilder('光源高度减小时，同一光屏上影子的长度', QuestionType.singleChoice)
          .choice(['变长', '变短', '不变', '先变长后变短'], [0],
              why: '光源越低，光线与地面夹角越小，影子越长。')
          .knowledge('光的直线传播'))
      .question(QuestionBuilder('小孔成像所成的像是倒立的实像。', QuestionType.trueFalse)
          .judge(true, why: '光沿直线传播使物像上下左右颠倒，成的是实像。')
          .knowledge('光的直线传播'))
      .question(QuestionBuilder('光源高 4 m、物体高 1 m、物体到光屏 6 m 时，影长约为', QuestionType.numeric)
          .numeric('2', tol: 0.08, why: '影长 = 6 × 1/(4 − 1) = 2 m。')
          .level(2)
          .knowledge('光的直线传播'))
      .build(),

  // ───────────── 眼睛与视力 ─────────────
  ExperimentBuilder(
    id: 'phy-eye',
    title: '眼睛与视力矫正',
    subtitle: '近视眼与远视眼',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('理解近视眼与远视眼的成因')
      .goal('知道矫正视力的方法')
      .apparatus('眼球模型')
      .apparatus('凹透镜')
      .apparatus('凸透镜')
      .apparatus('视力表')
      .model(EyeModel.new)
      .step(StepBuilder('正常眼', '眼睛类型选正常眼，观察 25 cm 处的物体。')
          .when('type', 0.0)
          .when('distance', 25.0))
      .step(StepBuilder('像的位置', '看像成在视网膜的哪个位置。')
          .whenText('position', (t) => t.contains('视网膜上')))
      .step(StepBuilder('换成近视眼', '把眼睛类型切换为近视眼。')
          .when('type', 1.0))
      .step(StepBuilder('选择矫正方案', '判断近视眼应该配哪种透镜。')
          .whenText('correction', (t) => t.contains('凹透镜')))
      .question(QuestionBuilder('近视眼的成因是', QuestionType.singleChoice)
          .choice(['晶状体太薄或眼球太短', '晶状体太厚或眼球太长', '晶状体太薄或眼球太长', '晶状体太厚或眼球太短'], [1],
              why: '近视眼晶状体太厚或眼球太长，像成在视网膜前面。')
          .knowledge('眼睛与视力'))
      .question(QuestionBuilder('近视眼应佩戴的透镜是', QuestionType.singleChoice)
          .choice(['凸透镜', '凹透镜', '平面镜', '不需要矫正'], [1],
              why: '凹透镜对光有发散作用，能使像重新落在视网膜上。')
          .knowledge('眼睛与视力'))
      .question(QuestionBuilder('眼睛既能看清远处物体，也能看清近处物体，这叫作调节。', QuestionType.trueFalse)
          .judge(true, why: '睫状体调节晶状体厚度改变焦距，使远近物体都能成像清晰。')
          .knowledge('眼睛与视力'))
      .build(),

  // ───────────── 串联电路 ─────────────
  ExperimentBuilder(
    id: 'phy-series',
    title: '串联电路的规律',
    subtitle: '电流处处相等，电压按比例分配',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(35)
      .goal('知道串联电路中电流处处相等')
      .goal('会用分压关系分析电压分配')
      .apparatus('电源')
      .apparatus('定值电阻')
      .apparatus('电流表')
      .apparatus('电压表')
      .model(SeriesCircuitModel.new)
      .step(StepBuilder('设置电路', 'R₁ 设为 10 Ω，R₂ 设为 20 Ω，电压 12 V。')
          .when('r1', 10.0)
          .when('r2', 20.0))
      .step(StepBuilder('读取电流', '读出电路中的电流。')
          .atLeast('current', 0.3))
      .step(StepBuilder('比较电压分配', '观察两个电阻分得的电压。')
          .atMost('u2', 10.0))
      .step(StepBuilder('降低电源电压', '把电源电压改为 6 V，再观察一次。')
          .when('v', 6.0))
      .question(QuestionBuilder('串联电路中的规律是', QuestionType.singleChoice)
          .choice(['电流处处相等，总电压等于各部分电压之和', '电压处处相等，总电流等于各支路电流之和', '电流与电阻成反比', '电压与电阻成正比'], [0],
              why: '串联电路电流处处相等，电压按电阻大小分配。')
          .knowledge('串联电路'))
      .question(QuestionBuilder('两个阻值分别为 10 Ω 和 20 Ω 的电阻串联接在 12 V 电源上，通过的电流为', QuestionType.numeric)
          .numeric('0.4', tol: 0.06, why: 'I = U/(R₁+R₂) = 12/30 = 0.4 A。')
          .knowledge('串联电路'))
      .question(QuestionBuilder('串联电路中把一个电阻换成阻值更大的电阻，电路中的电流会变大。', QuestionType.trueFalse)
          .judge(false, why: '总电阻变大，电流反而变小。')
          .knowledge('串联电路'))
      .question(QuestionBuilder('把串联电路中 10 Ω 的电阻换成 30 Ω，其他不变，则该电阻分得的电压', QuestionType.singleChoice)
          .choice(['变大', '变小', '不变', '先变大后变小'], [0],
              why: '串联电路电压按电阻比例分配，10 Ω 时分得 4 V，换成 30 Ω 后分得 7.2 V。')
          .level(2)
          .knowledge('串联电路'))
      .build(),

  // ───────────── 并联电路 ─────────────
  ExperimentBuilder(
    id: 'phy-parallel',
    title: '并联电路的规律',
    subtitle: '电压处处相等，电流按比例分配',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(35)
      .goal('知道并联电路中各支路电压相等')
      .goal('会分析干路与支路电流的关系')
      .apparatus('电源')
      .apparatus('定值电阻')
      .apparatus('电流表')
      .apparatus('导线')
      .model(ParallelCircuitModel.new)
      .step(StepBuilder('设置电路', '两支路电阻设为 10 Ω 和 20 Ω，电压 12 V。')
          .when('r1', 10.0)
          .when('r2', 20.0))
      .step(StepBuilder('读取干路电流', '读出干路中的电流。')
          .atLeast('current', 1.5))
      .step(StepBuilder('降低电源电压', '把电源电压改为 6 V，再观察支路电流。')
          .when('v', 6.0))
      .step(StepBuilder('比较等效电阻', '比较并联后的等效电阻与单个电阻的关系。')
          .atMost('total', 10.0))
      .question(QuestionBuilder('并联电路的特点是', QuestionType.singleChoice)
          .choice(['各支路电压相等，干路电流等于各支路电流之和', '电流处处相等', '总电阻等于各电阻之和', '各支路电流相等'], [0],
              why: '并联电路各支路两端电压相同，干路电流是各支路之和。')
          .knowledge('并联电路'))
      .question(QuestionBuilder('10 Ω 与 20 Ω 两个电阻并联，等效电阻为', QuestionType.numeric)
          .numeric('6.67', tol: 0.06, why: 'R = R₁R₂/(R₁+R₂) = 200/30 ≈ 6.67 Ω。')
          .knowledge('并联电路'))
      .question(QuestionBuilder('并联电路的总电阻比其中任何一个支路电阻都大。', QuestionType.trueFalse)
          .judge(false, why: '并联后总电阻比任一支路电阻都小。')
          .knowledge('并联电路'))
      .build(),

  // ───────────── 电能表 ─────────────
  ExperimentBuilder(
    id: 'phy-meter',
    title: '电能表与用电量的计算',
    subtitle: '一度电够用多久',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('会用 W = Pt 计算消耗的电能')
      .goal('知道 kW·h 与焦耳的换算关系')
      .apparatus('电能表')
      .apparatus('电热器')
      .apparatus('秒表')
      .apparatus('铭牌')
      .model(EnergyMeterModel.new)
      .step(StepBuilder('设置用电器', '用电器功率 1000 W，使用 2 小时。')
          .when('power', 1000.0)
          .when('hours', 2.0))
      .step(StepBuilder('读取电能', '读出电能表上消耗的电能。')
          .atLeast('energy', 1.5))
      .step(StepBuilder('延长使用时间', '把使用时间改为 5 小时。')
          .when('hours', 5.0))
      .step(StepBuilder('换算成焦耳', '把消耗的电能换算成焦耳。')
          .atLeast('joule', 1e7))
      .question(QuestionBuilder('1 kW·h 等于', QuestionType.numeric)
          .numeric('3600000', tol: 0.02, why: '1 kW·h = 1000 W × 3600 s = 3.6×10^6 J。')
          .knowledge('电能'))
      .question(QuestionBuilder('一台 1000 W 的电热器工作 2 小时消耗的电能为', QuestionType.numeric)
          .numeric('2', tol: 0.05, why: 'W = Pt = 1 kW × 2 h = 2 kW·h。')
          .knowledge('电能'))
      .question(QuestionBuilder('电能表测量的是电路中消耗电能的总和。', QuestionType.trueFalse)
          .judge(true, why: '电能表记录的是用户在一段时间内消耗的电能。')
          .knowledge('电能'))
      .build(),

  // ───────────── 力的三要素 ─────────────
  ExperimentBuilder(
    id: 'phy-force-element',
    title: '力的三要素',
    subtitle: '大小、方向、作用点缺一不可',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道力的三要素')
      .goal('体会作用点对力的效果的影响')
      .apparatus('钢尺')
      .apparatus('图钉')
      .apparatus('橡皮筋')
      .apparatus('小车')
      .model(ForceElementModel.new)
      .step(StepBuilder('设置力的大小', '把力的大小设为 10 N。')
          .when('magnitude', 10.0))
      .step(StepBuilder('设置方向', '把力的方向改为 45°。')
          .when('direction', 45.0))
      .step(StepBuilder('移动作用点', '把作用点移到物体的 80% 位置。')
          .when('point', 80.0))
      .step(StepBuilder('增大力', '把力的大小改为 20 N，比较效果。')
          .atLeast('magnitude', 20.0))
      .question(QuestionBuilder('力的三要素是', QuestionType.singleChoice)
          .choice(['大小、方向、作用点', '大小、质量、体积', '方向、速度、时间', '质量、体积、密度'], [0],
              why: '力的三要素共同决定力的作用效果。')
          .knowledge('力'))
      .question(QuestionBuilder('推小车时推车把手比推车中部更容易推动，这说明', QuestionType.singleChoice)
          .choice(['力的大小不同', '力的方向不同', '力的作用点不同', '力的种类不同'], [2],
              why: '作用点不同，力的作用效果不同。')
          .knowledge('力'))
      .question(QuestionBuilder('力可以脱离物体单独存在。', QuestionType.trueFalse)
          .judge(false, why: '力是物体对物体的作用，离开物体就不存在力。')
          .knowledge('力'))
      .build(),

  // ───────────── 重力与质量 ─────────────
  ExperimentBuilder(
    id: 'phy-gravity',
    title: '重力与质量的关系',
    subtitle: 'G = mg 的应用',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('会用 G = mg 计算重力')
      .goal('区分质量和重力')
      .apparatus('弹簧测力计')
      .apparatus('钩码')
      .apparatus('天平')
      .apparatus('砝码')
      .model(GravityModel.new)
      .step(StepBuilder('设置条件', '质量 2 kg，重力加速度 9.8 m/s²。')
          .when('mass', 2.0)
          .when('g', 9.8))
      .step(StepBuilder('读取重力', '算出物体受到的重力。')
          .atLeast('weight', 19.0))
      .step(StepBuilder('换到月球', '把重力加速度改为 1.6 m/s²。')
          .when('g', 1.6))
      .step(StepBuilder('比较大小', '比较同一物体在地球和月球上的重力。')
          .atMost('weight', 5.0))
      .question(QuestionBuilder('质量为 2 kg 的物体在地球上受到的重力约为', QuestionType.numeric)
          .numeric('20', tol: 0.06, why: 'G = mg = 2 × 10 = 20 N。')
          .knowledge('重力'))
      .question(QuestionBuilder('把物体带到月球上，下列说法正确的是', QuestionType.singleChoice)
          .choice(['质量和重力都变小', '质量变小，重力不变', '质量不变，重力变小', '质量和重力都不变'], [2],
              why: '质量是物质多少的度量，不随位置改变；月球上 g 变小，重力变小。')
          .knowledge('重力'))
      .question(QuestionBuilder('物体的重力大小与它的质量成正比。', QuestionType.trueFalse)
          .judge(true, why: '由 G = mg 可知，质量越大重力越大。')
          .knowledge('重力'))
      .build(),

  // ───────────── 弹簧测力计 ─────────────
  ExperimentBuilder(
    id: 'phy-spring-scale',
    title: '弹簧测力计与弹力',
    subtitle: 'F = kx 的观察',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('会使用弹簧测力计测拉力')
      .goal('知道在弹性限度内伸长与拉力成正比')
      .apparatus('弹簧测力计')
      .apparatus('钩码')
      .apparatus('刻度尺')
      .apparatus('铁架台')
      .model(SpringScaleModel.new)
      .step(StepBuilder('挂上钩码', '把拉力设为 5 N。')
          .when('force', 5.0))
      .step(StepBuilder('读伸长量', '由 F = kx 算出弹簧的伸长量。')
          .atLeast('extension', 0.2))
      .step(StepBuilder('加大拉力', '把拉力改为 10 N。')
          .when('force', 10.0))
      .step(StepBuilder('比较伸长量', '比较两次的伸长量倍数关系。')
          .atLeast('extension', 0.5))
      .question(QuestionBuilder('在弹性限度内，弹簧的伸长量与所受拉力', QuestionType.singleChoice)
          .choice(['成正比', '成反比', '无关', '不成比例'], [0],
              why: '这是弹簧的胡克定律 F = kx。')
          .knowledge('弹力'))
      .question(QuestionBuilder('弹簧测力计的原理是', QuestionType.singleChoice)
          .choice(['弹簧的伸长量与拉力成正比', '弹簧越长拉力越大', '弹簧的粗细决定拉力', '弹簧的质量决定拉力'], [0],
              why: '测力计通过伸长量的大小显示拉力大小。')
          .knowledge('弹力'))
      .question(QuestionBuilder('弹簧被拉长超过弹性限度后，撤去拉力仍能恢复原长。', QuestionType.trueFalse)
          .judge(false, why: '超过弹性限度后弹簧不能恢复原状。')
          .knowledge('弹力'))
      .build(),

  // ───────────── 平均速度 ─────────────
  ExperimentBuilder(
    id: 'phy-average-speed',
    title: '平均速度的计算',
    subtitle: '不能简单地把两段速度取平均',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('会用总路程除以总时间求平均速度')
      .goal('理解平均速度与分段速度的关系')
      .apparatus('秒表')
      .apparatus('刻度尺')
      .apparatus('自行车')
      .apparatus('运动场地图')
      .model(AverageSpeedModel.new)
      .step(StepBuilder('设置前段', '前段路程 30 m，段时间 10 s。')
          .when('s1', 30.0)
          .when('t1', 10.0))
      .step(StepBuilder('计算平均速度', '用总路程除以总时间算出平均速度。')
          .atLeast('v', 2.0))
      .step(StepBuilder('改变后段', '把后段路程改为 30 m。')
          .when('s2', 30.0))
      .step(StepBuilder('比较结果', '比较平均速度与两段速度的差别。')
          .atMost('v', 2.5))
      .question(QuestionBuilder('全程平均速度的正确算法是', QuestionType.singleChoice)
          .choice(['总路程除以总时间', '两段速度直接取算术平均', '两段速度相乘', '用最大速度'], [0],
              why: '平均速度必须用对应的总路程和总时间相除。')
          .knowledge('速度'))
      .question(QuestionBuilder('前段 30 m 用 10 s，后段 60 m 用 20 s，全程平均速度为', QuestionType.numeric)
          .numeric('3', tol: 0.06, why: 'v = (30+60)/(10+20) = 3 m/s。')
          .knowledge('速度'))
      .question(QuestionBuilder('平均速度就是全程中每一时刻速度的平均值。', QuestionType.trueFalse)
          .judge(false, why: '只有匀速运动时两者才相等。')
          .knowledge('速度'))
      .build(),

  // ───────────── 热传递 ─────────────
  ExperimentBuilder(
    id: 'phy-heat-transfer',
    title: '热传递的三种方式',
    subtitle: '传导、对流与辐射',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道热传递有传导、对流和辐射三种方式')
      .goal('会区分三种方式的特点')
      .apparatus('金属勺')
      .apparatus('烧杯')
      .apparatus('水')
      .apparatus('酒精灯')
      .model(HeatTransferModel.new)
      .step(StepBuilder('选择传导', '把热传递方式选为传导。')
          .when('method', 0.0))
      .step(StepBuilder('判断特点', '判断传导是否需要物质移动。')
          .whenText('name', (t) => t.contains('传导')))
      .step(StepBuilder('换成对流', '把热传递方式切换为对流。')
          .when('method', 1.0))
      .step(StepBuilder('换成辐射', '把热传递方式切换为辐射。')
          .when('method', 2.0))
      .question(QuestionBuilder('热传递的三种方式是', QuestionType.singleChoice)
          .choice(['传导、对流、辐射', '传导、对流、蒸发', '蒸发、凝结、液化', '辐射、反射、折射'], [0],
              why: '这三种方式都可以把热量从高温处传到低温处。')
          .knowledge('热传递'))
      .question(QuestionBuilder('下列热传递方式中不需要介质的是', QuestionType.singleChoice)
          .choice(['传导', '对流', '辐射', '都不是'], [2],
              why: '辐射以电磁波形式传播，真空中也能进行。')
          .knowledge('热传递'))
      .question(QuestionBuilder('用冰块给牛奶降温主要依靠热传导。', QuestionType.trueFalse)
          .judge(true, why: '冰与牛奶直接接触，靠传导和吸收热量降温。')
          .knowledge('热传递'))
      .build(),

  // ───────────── 热平衡 ─────────────
  ExperimentBuilder(
    id: 'phy-heat-balance',
    title: '热平衡方程的计算',
    subtitle: '热水与冷水混合后的温度',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.analyze,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('会用热平衡方程 Q吸 = Q放列式计算')
      .goal('理解不計热量损失时总热量守恒')
      .apparatus('量筒')
      .apparatus('温度计')
      .apparatus('烧杯')
      .apparatus('热水与冷水')
      .model(HeatBalanceModel.new)
      .step(StepBuilder('设置热水', '热水 100 g、80 °C。')
          .when('m1', 100.0)
          .when('t1', 80.0))
      .step(StepBuilder('计算混合温度', '由热平衡方程算出混合后的温度。')
          .atLeast('temperature', 30.0))
      .step(StepBuilder('增加冷水', '把冷水质量改为 400 g，再算一次。')
          .when('m2', 400.0))
      .step(StepBuilder('比较结果', '比较两次的混合温度。')
          .atMost('temperature', 35.0))
      .question(QuestionBuilder('热水与冷水混合后达到的温度', QuestionType.singleChoice)
          .choice(['高于冷水温度而低于热水温度', '等于热水温度', '等于冷水温度', '可能高于热水温度'], [0],
              why: '最终温度一定在两者之间。')
          .knowledge('热平衡'))
      .question(QuestionBuilder('100 g 80 °C 的热水与 200 g 20 °C 的冷水混合，混合温度约为', QuestionType.numeric)
          .numeric('40', tol: 0.08, why: 't = (42000×80 + 84000×20)/126000 = 40 °C。')
          .knowledge('热平衡'))
      .question(QuestionBuilder('混合过程中热水放出的热量等于冷水吸收的热量。', QuestionType.trueFalse)
          .judge(true, why: '不考虑热量损失时，热平衡方程就是这样的等式。')
          .knowledge('热平衡'))
      .build(),

  // ───────────── 梁的弯曲 ─────────────
  ExperimentBuilder(
    id: 'phy-beam',
    title: '梁的弯曲与材料强度',
    subtitle: '跨度越长越容易弯',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.design,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('知道梁的弯曲与跨度、载荷和材料有关')
      .goal('能设计更结实的结构')
      .apparatus('木条')
      .apparatus('钢条')
      .apparatus('塑料条')
      .apparatus('钩码')
      .model(BeamModel.new)
      .step(StepBuilder('设置木梁', '梁长 2 m，悬挂 20 N 重物，材料选松木。')
          .when('length', 2.0)
          .when('load', 20.0))
      .step(StepBuilder('读取弯曲量', '观察木梁被压弯的程度。')
          .atLeast('deflection', 0.1))
      .step(StepBuilder('换成钢梁', '把材料换成钢，比较弯曲量。')
          .when('material', 1.0))
      .step(StepBuilder('比较结果', '比较钢梁与木梁的弯曲量。')
          .atMost('deflection', 1.0))
      .question(QuestionBuilder('同样载荷下，钢梁比木梁', QuestionType.singleChoice)
          .choice(['弯曲得更小', '弯曲得更大', '弯曲程度相同', '无法比较'], [0],
              why: '钢的刚度比木大得多。')
          .knowledge('材料与结构'))
      .question(QuestionBuilder('在其他条件相同时，把梁的跨度加倍，弯曲量约变为', QuestionType.singleChoice)
          .choice(['2 倍', '4 倍', '8 倍', '不变'], [2],
              why: '弯曲量与跨度的三次方成正比。')
          .level(2)
          .knowledge('材料与结构'))
      .question(QuestionBuilder('房屋的承重柱做成空心圆管可以提高结构的稳定性。', QuestionType.trueFalse)
          .judge(true, why: '同样材料做成环形截面既省材料又能提高抗弯能力。')
          .level(2)
          .knowledge('材料与结构'))
      .build(),

  // ───────────── 重心与稳定 ─────────────
  ExperimentBuilder(
    id: 'phy-center-mass',
    title: '重心与物体的稳定性',
    subtitle: '底面越宽重心越低越稳',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('会判断物体的稳定性')
      .goal('理解重心高度与底面宽度的作用')
      .apparatus('长方体木块')
      .apparatus('支架')
      .apparatus('量角器')
      .apparatus('砝码')
      .model(CenterOfMassModel.new)
      .step(StepBuilder('设置物体', '底面宽 40 cm，重心高 30 cm。')
          .when('base', 40.0)
          .when('height', 30.0))
      .step(StepBuilder('求最大倾角', '算出不倾倒的最大倾角。')
          .atLeast('limit', 30.0))
      .step(StepBuilder('倾斜物体', '把倾角调到 40°。')
          .when('tilt', 40.0))
      .step(StepBuilder('观察结果', '判断物体是否倾倒。')
          .whenText('state', (t) => t.contains('倾倒')))
      .question(QuestionBuilder('提高物体稳定性的方法不包括', QuestionType.singleChoice)
          .choice(['增大底面宽度', '降低重心高度', '把物体包装得更轻', '加大支撑面积'], [2],
              why: '包装更轻不改变重心位置和支撑面大小。')
          .knowledge('重心'))
      .question(QuestionBuilder('重心越高、底面越窄的物体', QuestionType.singleChoice)
          .choice(['越容易倾倒', '越不容易倾倒', '稳定性不变', '无法判断'], [0],
              why: '重心高、支撑面窄时临界倾角更小。')
          .knowledge('重心'))
      .question(QuestionBuilder('不倒翁底部做成半球形是为了降低重心。', QuestionType.trueFalse)
          .judge(true, why: '半球形配重把重心压到很低的位置，使不倒翁不容易翻倒。')
          .knowledge('重心'))
      .build(),

  // ───────────── 闭合电路 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-source',
    title: '闭合电路的欧姆定律',
    subtitle: '电源有内阻会怎样',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解电源内阻对电路的影响')
      .goal('会区分电动势与路端电压')
      .apparatus('干电池')
      .apparatus('电阻箱')
      .apparatus('电流表')
      .apparatus('电压表')
      .model(SourceCircuitModel.new)
      .step(StepBuilder('设置电源', '电动势 12 V，内阻 1 Ω。')
          .when('emf', 12.0)
          .when('r', 1.0))
      .step(StepBuilder('读取电流', '读出电路中的电流。')
          .atLeast('current', 1.0))
      .step(StepBuilder('减小外电阻', '把外电阻改为 5 Ω，再观察电流。')
          .when('load', 5.0))
      .step(StepBuilder('比较路端电压', '比较路端电压与电动势。')
          .atMost('terminal', 12.0))
      .question(QuestionBuilder('电源内阻的存在使得路端电压', QuestionType.singleChoice)
          .choice(['小于电动势', '等于电动势', '大于电动势', '随外电阻增大而增大'], [0],
              why: 'U = E − Ir，内阻上有电压损失。')
          .knowledge('闭合电路欧姆定律'))
      .question(QuestionBuilder('电动势 12 V、内阻 1 Ω、外阻 11 Ω 时，电路中的电流为', QuestionType.numeric)
          .numeric('1', tol: 0.05, why: 'I = E/(R+r) = 12/12 = 1 A。')
          .knowledge('闭合电路欧姆定律'))
      .question(QuestionBuilder('外电路电阻增大时，路端电压增大。', QuestionType.trueFalse)
          .judge(true, why: '电流减小，内阻上的电压损失减小，路端电压接近电动势。')
          .knowledge('闭合电路欧姆定律'))
      .build(),

  // ───────────── 等效电阻 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-equivalent',
    title: '电阻的串并联等效',
    subtitle: '把复杂电路化简成一个电阻',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会用串并联规律化简电路')
      .goal('理解等效电阻的意义')
      .apparatus('电阻箱')
      .apparatus('万用表')
      .apparatus('导线')
      .apparatus('电池组')
      .model(EquivalentResistanceModel.new)
      .step(StepBuilder('设置电阻', 'R₁ 设为 10 Ω，R₂ 设为 20 Ω。')
          .when('r1', 10.0)
          .when('r2', 20.0))
      .step(StepBuilder('改为串联', '把连接方式改为串联。')
          .when('mode', 0.0))
      .step(StepBuilder('读取等效电阻', '读出串联时的等效电阻。')
          .atLeast('equivalent', 25.0))
      .step(StepBuilder('改为并联', '把连接方式改为并联，比较结果。')
          .when('mode', 1.0))
      .question(QuestionBuilder('两个电阻串联后的等效电阻', QuestionType.singleChoice)
          .choice(['等于两者之和', '等于两者之差', '小于任一个', '等于两者之积'], [0],
              why: '串联电阻等于各电阻之和。')
          .knowledge('电阻的串并联'))
      .question(QuestionBuilder('10 Ω 与 20 Ω 并联后的等效电阻约为', QuestionType.numeric)
          .numeric('6.7', tol: 0.08, why: 'R = R₁R₂/(R₁+R₂) = 200/30 ≈ 6.7 Ω。')
          .knowledge('电阻的串并联'))
      .question(QuestionBuilder('串联电路中接入一个大电阻，总电阻会变小。', QuestionType.trueFalse)
          .judge(false, why: '串联后总电阻变大。')
          .knowledge('电阻的串并联'))
      .question(QuestionBuilder('把 10 Ω 与 20 Ω 两个电阻并联后再与 10 Ω 串联，总电阻为', QuestionType.numeric)
          .numeric('16.67', tol: 0.08, why: '并联等效 6.67 Ω，再串联 10 Ω 共 16.67 Ω。')
          .level(2)
          .knowledge('电阻的串并联'))
      .build(),

  // ───────────── 带电粒子偏转 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-charge',
    title: '带电粒子在电场中的偏转',
    subtitle: '类平抛运动',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解带电粒子在匀强电场中的运动')
      .goal('会计算粒子经过偏转板后的偏移量')
      .apparatus('示波管')
      .apparatus('高压电源')
      .apparatus('偏转电极')
      .apparatus('荧光屏')
      .model(ChargeMotionModel.new)
      .step(StepBuilder('设置电压', '板间电压 12 V，板间距离 0.2 m。')
          .when('u', 12.0)
          .when('d', 0.2))
      .step(StepBuilder('读取场强', '算出板间电场强度。')
          .atLeast('field', 50.0))
      .step(StepBuilder('读取加速度', '由 a = qE/m 算出粒子的加速度。')
          .atLeast('acceleration', 100.0))
      .step(StepBuilder('增大电荷量', '把电荷量改为 4×10^-6 C，再算一次。')
          .when('q', 4.0))
      .question(QuestionBuilder('带电粒子在匀强电场中', QuestionType.singleChoice)
          .choice(['水平方向做匀速运动，竖直方向做匀加速运动', '两个方向都做匀加速运动', '做匀速圆周运动', '保持静止'], [0],
              why: '电场力只沿电场方向，水平方向不受力。')
          .knowledge('带电粒子在电场中的运动'))
      .question(QuestionBuilder('板间电压 12 V、板间距离 0.2 m 时，场强为', QuestionType.numeric)
          .numeric('60', tol: 0.05, why: 'E = U/d = 12/0.2 = 60 V/m。')
          .knowledge('带电粒子在电场中的运动'))
      .question(QuestionBuilder('带电粒子的电荷量增大时，它在相同电场中的偏转量增大。', QuestionType.trueFalse)
          .judge(true, why: '由 a = qE/m 可知电荷量越大加速度越大，偏转越大。')
          .knowledge('带电粒子在电场中的运动'))
      .build(),

  // ───────────── 碰撞与动量 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-collision',
    title: '一维碰撞中的动量守恒',
    subtitle: '系统总动量不变',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解动量守恒定律的适用条件')
      .goal('会用动量守恒分析碰撞问题')
      .apparatus('气垫导轨')
      .apparatus('滑块')
      .apparatus('光电门')
      .apparatus('打点计时器')
      .model(CollisionModel.new)
      .step(StepBuilder('设置条件', 'm₁ 为 1 kg、v₁ 为 4 m/s。')
          .when('m1', 1.0)
          .when('v1', 4.0))
      .step(StepBuilder('算总动量', '算出碰撞前的总动量。')
          .whenNear('momentum', 2.0, 0.001))
      .step(StepBuilder('检查动能', '比较碰撞前后的总动能。')
          .atMost('keAfter', 10.0))
      .step(StepBuilder('改变初速度', '把 v₂ 改为 0，再算一次总动量。')
          .when('v2', 0.0))
      .question(QuestionBuilder('动量守恒定律适用的条件是', QuestionType.singleChoice)
          .choice(['系统不受外力或合外力为零', '系统内有力就可以', '必须是弹性碰撞', '质量必须相等'], [0],
              why: '只要系统合外力为零，总动量就保持不变。')
          .knowledge('动量守恒定律'))
      .question(QuestionBuilder('1 kg 的物体以 4 m/s 与 2 kg 的物体以 1 m/s 反向碰撞，碰撞前总动量的大小为', QuestionType.numeric)
          .numeric('2', tol: 0.05, why: 'p = 1×4 + 2×(−1) = 2 kg·m/s。')
          .knowledge('动量守恒定律'))
      .question(QuestionBuilder('弹性碰撞中系统的总动能保持不变。', QuestionType.trueFalse)
          .judge(true, why: '弹性碰撞没有机械能损失，总动能守恒。')
          .knowledge('动量守恒定律'))
      .build(),

  // ───────────── 万有引力 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-gravity',
    title: '万有引力定律',
    subtitle: 'F = G m₁m₂/r²',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解万有引力定律的内容')
      .goal('会计算天体之间的引力')
      .apparatus('天平')
      .apparatus('铅球')
      .apparatus('游标卡尺')
      .apparatus('地球仪')
      .model(GravityLawModel.new)
      .step(StepBuilder('设置距离', '把距离设为 6.4×10^6 m。')
          .when('r', 6.4e6))
      .step(StepBuilder('读取引力', '算出地球对物体的万有引力。')
          .atLeast('force', 9.0))
      .step(StepBuilder('增大质量', '把物体质量改为 2 kg，再算一次。')
          .when('m2', 2.0))
      .step(StepBuilder('比较结果', '比较两次的引力大小。')
          .atLeast('force', 19.0))
      .question(QuestionBuilder('万有引力的大小与下列哪个因素无关', QuestionType.singleChoice)
          .choice(['两个物体的质量', '两物体间的距离', '物体的形状', '万有引力常量'], [2],
              why: '引力只与质量、距离和常量有关。')
          .knowledge('万有引力定律'))
      .question(QuestionBuilder('两个物体间距离变为原来的 2 倍，它们之间的万有引力变为', QuestionType.singleChoice)
          .choice(['原来的 4 倍', '原来的 2 倍', '原来的 1/2', '原来的 1/4'], [3],
              why: '引力与距离的平方成反比。')
          .knowledge('万有引力定律'))
      .question(QuestionBuilder('月球绕地球运动所需的向心力由万有引力提供。', QuestionType.trueFalse)
          .judge(true, why: '万有引力恰好充当圆周运动的向心力。')
          .knowledge('万有引力定律'))
      .build(),

  // ───────────── 全反射 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-total-reflection',
    title: '全反射与光导纤维',
    subtitle: '临界角的意义',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-optics',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('理解全反射产生的条件')
      .goal('知道光导纤维的工作原理')
      .apparatus('半圆形玻璃砖')
      .apparatus('激光笔')
      .apparatus('光导纤维')
      .apparatus('量角器')
      .model(TotalReflectionModel.new)
      .step(StepBuilder('小角度入射', '把入射角设为 30°。')
          .when('angle', 30.0))
      .step(StepBuilder('观察现象', '此时光从玻璃射向空气，会发生什么。')
          .whenText('state', (t) => t.contains('折射')))
      .step(StepBuilder('增大入射角', '把入射角改为 60°。')
          .when('angle', 60.0))
      .step(StepBuilder('观察全反射', '此时界面上有折射光吗。')
          .whenText('state', (t) => t.contains('全反射')))
      .question(QuestionBuilder('光从玻璃射向空气发生全反射的条件是', QuestionType.singleChoice)
          .choice(['入射角大于临界角', '入射角小于临界角', '入射角等于 90°', '与入射角无关'], [0],
              why: '玻璃折射率大于空气，只有超过临界角才全反射。')
          .knowledge('全反射'))
      .question(QuestionBuilder('玻璃折射率 1.5 时，玻璃射向空气的临界角约为', QuestionType.numeric)
          .numeric('41.8', tol: 0.05, why: 'sinC = n₂/n₁ = 1/1.5，C ≈ 41.8°。')
          .knowledge('全反射'))
      .question(QuestionBuilder('光导纤维利用的是光的全反射来传递信息。', QuestionType.trueFalse)
          .judge(true, why: '光在纤芯与包层界面不断发生全反射，从而沿纤维传播。')
          .knowledge('全反射'))
      .build(),

  // ───────────── 机械波 ─────────────
  ExperimentBuilder(
    id: 'phy-senior-wave',
    title: '机械波与波速',
    subtitle: 'v = fλ',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解波长、频率与波速的关系')
      .goal('知道波速由介质决定')
      .apparatus('绳')
      .apparatus('振动器')
      .apparatus('频闪灯')
      .apparatus('刻度尺')
      .model(WaveModel.new)
      .step(StepBuilder('设置振动', '频率 2 Hz，波长 1.5 m。')
          .when('f', 2.0)
          .when('wavelength', 1.5))
      .step(StepBuilder('计算波速', '由 v = fλ 算出波速。')
          .atLeast('speed', 2.5))
      .step(StepBuilder('提高频率', '把频率改为 4 Hz，波长不变。')
          .when('f', 4.0))
      .step(StepBuilder('比较周期', '比较波速和周期的变化。')
          .atMost('period', 0.3))
      .question(QuestionBuilder('决定波速大小的因素是', QuestionType.singleChoice)
          .choice(['介质和介质中的波型', '波源频率', '振幅', '波形'], [0],
              why: '波速由介质性质决定，与波源无关。')
          .knowledge('机械波'))
      .question(QuestionBuilder('频率 2 Hz、波长 1.5 m 的波的波速为', QuestionType.numeric)
          .numeric('3', tol: 0.05, why: 'v = fλ = 2 × 1.5 = 3 m/s。')
          .knowledge('机械波'))
      .question(QuestionBuilder('波沿介质传播，介质中的质点只在平衡位置附近振动，并不随波迁移。', QuestionType.trueFalse)
          .judge(true, why: '波传播的是振动形式和能量，不是物质。')
          .knowledge('机械波'))
      .question(QuestionBuilder('频率为 4 Hz、波速为 6 m/s 的波的波长为', QuestionType.numeric)
          .numeric('1.5', tol: 0.08, why: 'λ = v/f = 6/4 = 1.5 m。')
          .level(2)
          .knowledge('机械波'))
      .build(),

  // ───────────── 摩尔与微粒 ─────────────
  ExperimentBuilder(
    id: 'chem-mole-particles',
    title: '物质的量与微粒数',
    subtitle: '阿伏加德罗常数的意义',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会用 n = m/M 计算物质的量')
      .goal('理解阿伏加德罗常数的含义')
      .apparatus('电子天平')
      .apparatus('量筒')
      .apparatus('集气瓶')
      .apparatus('氧气')
      .model(AvogadroModel.new)
      .step(StepBuilder('称取气体', '取 16 g 氧气。')
          .when('m', 16.0))
      .step(StepBuilder('计算物质的量', '由 n = m/M 算出物质的量。')
          .atLeast('n', 0.9))
      .step(StepBuilder('改变体积', '把标准状况下的体积改为 11.2 L。')
          .when('v', 11.2))
      .step(StepBuilder('计算密度', '算出此时氧气的密度。')
          .atMost('density', 1.5))
      .question(QuestionBuilder('1 mol 任何物质含有的微粒数约为', QuestionType.numeric)
          .numeric('6.02', tol: 0.02, why: '1 mol 含 6.02×10²³ 个微粒。')
          .knowledge('物质的量'))
      .question(QuestionBuilder('16 g 氧气的物质的量为', QuestionType.numeric)
          .numeric('0.5', tol: 0.05, why: 'n = m/M = 16/32 = 0.5 mol。')
          .knowledge('物质的量'))
      .question(QuestionBuilder('标准状况下 1 mol 气体的体积约为 22.4 L。', QuestionType.trueFalse)
          .judge(true, why: '这就是气体摩尔体积，约为 22.4 L/mol。')
          .knowledge('物质的量'))
      .question(QuestionBuilder('标准状况下 11.2 L 氧气的物质的量为', QuestionType.numeric)
          .numeric('0.5', tol: 0.05, why: 'n = V/22.4 = 11.2/22.4 = 0.5 mol。')
          .level(2)
          .knowledge('物质的量'))
      .build(),

  // ───────────── 溶液稀释 ─────────────
  ExperimentBuilder(
    id: 'chem-dilution',
    title: '溶液的稀释计算',
    subtitle: 'c₁V₁ = c₂V₂',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会用稀释公式计算浓度')
      .goal('理解稀释时溶质的量不变')
      .apparatus('量筒')
      .apparatus('容量瓶')
      .apparatus('胶头滴管')
      .apparatus('NaOH 溶液')
      .model(DilutionModel.new)
      .step(StepBuilder('设置原溶液', '浓度 1 mol/L，体积 100 mL。')
          .when('c1', 1.0)
          .when('v1', 100.0))
      .step(StepBuilder('计算稀释后浓度', '把溶液稀释到 500 mL，算出浓度。')
          .atLeast('c2', 0.15))
      .step(StepBuilder('改变稀释体积', '把稀释后体积改为 200 mL。')
          .when('v2', 200.0))
      .step(StepBuilder('比较浓度', '比较两次稀释后的浓度。')
          .atLeast('c2', 0.45))
      .question(QuestionBuilder('溶液稀释过程中保持不变的是', QuestionType.singleChoice)
          .choice(['溶质的物质的量', '溶液的浓度', '溶液的体积', '溶质的质量分数'], [0],
              why: '加水稀释时溶质没有减少，只是被稀释了。')
          .knowledge('溶液的稀释'))
      .question(QuestionBuilder('1 mol/L 的盐酸 100 mL 稀释到 200 mL，浓度变为', QuestionType.numeric)
          .numeric('0.5', tol: 0.05, why: 'c₂ = c₁V₁/V₂ = 1×100/200 = 0.5 mol/L。')
          .knowledge('溶液的稀释'))
      .question(QuestionBuilder('稀释浓硫酸时可以把水慢慢倒进浓硫酸中。', QuestionType.trueFalse)
          .judge(false, why: '应当把浓硫酸慢慢倒入水中并不断搅拌，以免液体沸腾飞溅。')
          .level(2)
          .knowledge('溶液的稀释'))
      .question(QuestionBuilder('把 0.1 mol/L 的稀硫酸 200 mL 稀释到 1 L，所得溶液的物质的量浓度为', QuestionType.numeric)
          .numeric('0.02', tol: 0.08, why: 'c₂ = c₁V₁/V₂ = 0.1 × 0.2/1 = 0.02 mol/L。')
          .level(2)
          .knowledge('溶液的稀释'))
      .build(),

  // ───────────── 元素周期律 ─────────────
  ExperimentBuilder(
    id: 'chem-periodic',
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

  // ───────────── 化学反应热 ─────────────
  ExperimentBuilder(
    id: 'chem-enthalpy',
    title: '放热反应与吸热反应',
    subtitle: '反应热的判断',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会判断放热反应与吸热反应')
      .goal('理解化学反应伴随能量变化')
      .apparatus('镁条')
      .apparatus('烧杯')
      .apparatus('氢氧化钡与氯化铵')
      .apparatus('温度计')
      .model(EnthalpyModel.new)
      .step(StepBuilder('选择镁条燃烧', '把反应选为镁条燃烧。')
          .when('reaction', 0.0))
      .step(StepBuilder('判断类型', '判断它是放热反应还是吸热反应。')
          .whenText('type', (t) => t.contains('放热')))
      .step(StepBuilder('换成Ba(OH)₂与NH₄Cl', '把反应换成氢氧化钡与氯化铵。')
          .when('reaction', 1.0))
      .step(StepBuilder('再次判断', '此时反应吸收还是放出热量。')
          .whenText('type', (t) => t.contains('吸热')))
      .question(QuestionBuilder('下列反应中属于放热反应的是', QuestionType.singleChoice)
          .choice(['镁条在空气中燃烧', 'Ba(OH)₂ 与 NH₄Cl 晶体反应', 'C + CO₂ 高温生成 CO', '电解水'], [0],
              why: '燃烧反应放出大量热；Ba(OH)₂ 与 NH₄Cl 反应吸热使烧杯变冷。')
          .knowledge('化学反应与能量'))
      .question(QuestionBuilder('化学反应中能量变化的形式主要是', QuestionType.singleChoice)
          .choice(['热能和化学能', '动能和势能', '电能和磁能', '光能和核能'], [0],
              why: '化学反应常伴随热量变化，本质是化学能与热能的转化。')
          .knowledge('化学反应与能量'))
      .question(QuestionBuilder('所有化学反应都是放热反应。', QuestionType.trueFalse)
          .judge(false, why: '既有放热反应也有吸热反应。')
          .knowledge('化学反应与能量'))
      .build(),

  // ───────────── 电解池 ─────────────
  ExperimentBuilder(
    id: 'chem-electrolytic',
    title: '电解池的电极反应',
    subtitle: '阴极析出铜还是铁',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会判断电解池的阴极和阳极')
      .goal('理解阴极析出金属的顺序规律')
      .apparatus('电解槽')
      .apparatus('石墨电极')
      .apparatus('铁片')
      .apparatus('硫酸铜溶液')
      .model(ElectrolyticCellModel.new)
      .step(StepBuilder('选择石墨电极', '把两个电极都设为石墨。')
          .when('electrode', 0.0))
      .step(StepBuilder('判断阴极产物', '判断阴极上析出什么物质。')
          .whenText('cathode', (t) => t.contains('铜')))
      .step(StepBuilder('换成铁阴极', '把阴极换成铁片。')
          .when('electrode', 1.0))
      .step(StepBuilder('再判断一次', '此时阴极上析出什么。')
          .whenText('cathode', (t) => t.contains('铁')))
      .question(QuestionBuilder('电解池中阴极上发生的反应是', QuestionType.singleChoice)
          .choice(['还原反应', '氧化反应', '既不氧化也不还原', '中和反应'], [0],
              why: '阴极得电子，发生还原反应。')
          .knowledge('电解池'))
      .question(QuestionBuilder('电解硫酸铜溶液时，若阳极用石墨，则阳极上', QuestionType.singleChoice)
          .choice(['析出氧气', '析出铜', '溶解石墨', '析出氢气'], [0],
              why: '石墨不参与反应，溶液中的 OH- 放电生成氧气。')
          .level(2)
          .knowledge('电解池'))
      .question(QuestionBuilder('电解池中阳极接电源正极。', QuestionType.trueFalse)
          .judge(true, why: '阳极与电源正极相连，电流从阳极流出。')
          .knowledge('电解池'))
      .build(),

  // ───────────── 电解质 ─────────────
  ExperimentBuilder(
    id: 'chem-electrolyte',
    title: '电解质与非电解质',
    subtitle: '溶液为什么能导电',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会判断电解质与非电解质')
      .goal('理解离子是溶液导电的原因')
      .apparatus('烧杯')
      .apparatus('石墨电极')
      .apparatus('电流计')
      .apparatus('NaCl、蔗糖、醋酸溶液')
      .model(IonModel.new)
      .step(StepBuilder('放入氯化钠', '溶质选择氯化钠。')
          .when('solute', 0.0))
      .step(StepBuilder('测导电性', '观察电流计是否有明显偏转。')
          .atLeast('conduct', 0.9))
      .step(StepBuilder('换成蔗糖', '把溶质换成蔗糖。')
          .when('solute', 1.0))
      .step(StepBuilder('再测一次', '此时电流计指针是否偏转。')
          .atMost('conduct', 0.05))
      .question(QuestionBuilder('下列物质中属于电解质的是', QuestionType.singleChoice)
          .choice(['氯化钠', '蔗糖', '酒精', '二氧化碳'], [0],
              why: 'NaCl 在水溶液中或熔融状态下能导电，属于电解质；蔗糖、酒精、二氧化碳为非电解质。')
          .knowledge('电解质'))
      .question(QuestionBuilder('蔗糖水溶液不能导电的原因是', QuestionType.singleChoice)
          .choice(['蔗糖在水中不电离出离子', '蔗糖不溶于水', '蔗糖分子带电', '水中没有自由离子'], [0],
              why: '溶液中不存在能自由移动的离子，所以不导电。')
          .knowledge('电解质'))
      .question(QuestionBuilder('醋酸是弱电解质，它在水中只部分电离。', QuestionType.trueFalse)
          .judge(true, why: '弱电解质在水中部分电离，溶液导电能力较弱。')
          .knowledge('电解质'))
      .build(),

  // ───────────── 金属活动性 ─────────────
  ExperimentBuilder(
    id: 'chem-metal-activity',
    title: '金属活动性顺序',
    subtitle: '谁能把酸里的氢置换出来',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('记住常见金属的活动性顺序')
      .goal('会用金属与稀盐酸反应比较活动性')
      .apparatus('稀盐酸')
      .apparatus('铜片')
      .apparatus('铁钉')
      .apparatus('镁条')
      .model(MetalActivityModel.new)
      .step(StepBuilder('放入镁条', '把金属切换为镁。')
          .when('metal', 2.0))
      .step(StepBuilder('观察现象', '看是否有气泡产生。')
          .whenText('conclusion', (t) => t.contains('氢气')))
      .step(StepBuilder('换成铜', '把金属切换为铜。')
          .when('metal', 0.0))
      .step(StepBuilder('再观察', '这次能否反应。')
          .whenText('conclusion', (t) => t.contains('不能')))
      .question(QuestionBuilder('在金属活动性顺序中，铜的位置在', QuestionType.singleChoice)
          .choice(['氢的后面', '氢的前面', '钾的前面', '钙的前面'], [0],
              why: 'K Ca Na Mg Al Zn Fe Sn Pb (H) Cu Hg Ag Pt Au，铜在氢之后。')
          .knowledge('金属活动性'))
      .question(QuestionBuilder('能与稀盐酸反应生成氢气的金属是', QuestionType.singleChoice)
          .choice(['镁', '铜', '银', '金'], [0],
              why: '只有排在氢前面的金属才能置换出稀酸中的氢。')
          .knowledge('金属活动性'))
      .question(QuestionBuilder('铁钉放入硫酸铜溶液中，溶液由蓝色变为浅绿色。', QuestionType.trueFalse)
          .judge(true, why: '铁的活动性比铜强，把铜置换出来。')
          .knowledge('金属活动性'))
      .build(),

  // ───────────── 常见的酸 ─────────────
  ExperimentBuilder(
    id: 'chem-acid',
    title: '常见的酸及其性质',
    subtitle: '盐酸、硫酸与浓硫酸',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道盐酸和硫酸的组成与性质')
      .goal('了解浓硫酸的强腐蚀性')
      .apparatus('稀盐酸')
      .apparatus('稀硫酸')
      .apparatus('浓硫酸')
      .apparatus('石蕊试纸')
      .model(AcidModel.new)
      .step(StepBuilder('选择稀盐酸', '把酸选为稀盐酸。')
          .when('acid', 0.0))
      .step(StepBuilder('归纳共性', '找出它体现出的酸的共同性质。')
          .whenText('conclusion', (t) => t.contains('酸')))
      .step(StepBuilder('换成浓硫酸', '把酸换成浓硫酸。')
          .when('acid', 2.0))
      .step(StepBuilder('注意安全', '观察浓硫酸特有的性质。')
          .whenText('character', (t) => t.contains('腐蚀')))
      .question(QuestionBuilder('浓硫酸溶于水时', QuestionType.singleChoice)
          .choice(['放出大量热', '吸收大量热', '放出气体', '不发生变化'], [0],
              why: '浓硫酸稀释放出大量热，所以要慢慢把浓硫酸倒入水中并搅拌。')
          .knowledge('常见的酸'))
      .question(QuestionBuilder('能使紫色石蕊试液变红的溶液一定显酸性。', QuestionType.singleChoice)
          .choice(['正确', '错误', '无法判断', '只在酸中成立'], [0],
              why: '这正是酸碱指示剂的作用。')
          .knowledge('常见的酸'))
      .question(QuestionBuilder('盐酸和硫酸都是酸，都能与活泼金属反应放出氢气。', QuestionType.trueFalse)
          .judge(true, why: '这是酸的共同性质之一。')
          .knowledge('常见的酸'))
      .build(),

  // ───────────── 中和反应 ─────────────
  ExperimentBuilder(
    id: 'chem-neutralization',
    title: '中和反应',
    subtitle: '酸和碱到底发生了什么',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('理解中和反应的实质')
      .goal('会根据量的关系判断是否恰好完全反应')
      .apparatus('烧杯')
      .apparatus('量筒')
      .apparatus('稀盐酸')
      .apparatus('氢氧化钠溶液')
      .model(NeutralizationModel.new)
      .step(StepBuilder('等量混合', '盐酸和氢氧化钠溶液各 50 mL。')
          .when('acid', 50.0)
          .when('base', 50.0))
      .step(StepBuilder('判断反应结果', '两者是否恰好完全反应。')
          .whenText('state', (t) => t.contains('恰好完全反应')))
      .step(StepBuilder('增加碱', '把氢氧化钠溶液加到 100 mL。')
          .when('base', 100.0))
      .step(StepBuilder('判断过量', '此时哪一种物质过量。')
          .whenText('state', (t) => t.contains('氢氧化钠过量')))
      .question(QuestionBuilder('中和反应的实质是', QuestionType.singleChoice)
          .choice(['H+ 与 OH- 结合生成水分子', '酸和碱互相溶解', '生成盐就结束', '生成氢气'], [0],
              why: '溶液中的 H+ 和 OH- 结合成水，剩余的离子形成盐。')
          .knowledge('中和反应'))
      .question(QuestionBuilder('中和反应属于', QuestionType.singleChoice)
          .choice(['复分解反应', '化合反应', '分解反应', '置换反应'], [0],
              why: '酸与碱交换成分生成盐和水，属于复分解反应。')
          .knowledge('中和反应'))
      .question(QuestionBuilder('向硫酸铜溶液中加入过量的氢氧化钠溶液，沉淀会部分溶解。', QuestionType.trueFalse)
          .judge(true, why: '氢氧化钠过量时，两性氢氧化铜会溶解形成配合物。')
          .level(2)
          .knowledge('中和反应'))
      .build(),

  // ───────────── 碳单质 ─────────────
  ExperimentBuilder(
    id: 'chem-carbon',
    title: '碳单质的结构与用途',
    subtitle: '金刚石、石墨与活性炭',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道碳单质之间的结构差异')
      .goal('能把结构和性质用途联系起来')
      .apparatus('金刚石')
      .apparatus('石墨')
      .apparatus('活性炭')
      .apparatus('球形分子模型')
      .model(CarbonModel.new)
      .step(StepBuilder('选择金刚石', '把碳单质选为金刚石。')
          .when('type', 0.0))
      .step(StepBuilder('说出结构', '说出金刚石的碳原子排列方式。')
          .whenText('structure', (t) => t.contains('正四面体')))
      .step(StepBuilder('换成活性炭', '把碳单质换成活性炭。')
          .when('type', 2.0))
      .step(StepBuilder('说出结构', '活性炭的结构有什么特点。')
          .whenText('structure', (t) => t.contains('疏松多孔')))
      .question(QuestionBuilder('金刚石和石墨的物理性质差异很大，原因是', QuestionType.singleChoice)
          .choice(['碳原子排列方式不同', '碳元素不同', '原子个数不同', '原子大小不同'], [0],
              why: '同种元素可以组成不同单质，性质差异源于结构不同。')
          .knowledge('碳单质'))
      .question(QuestionBuilder('活性炭可用于净水和防毒面具，利用的是它的', QuestionType.singleChoice)
          .choice(['疏松多孔的结构', '硬度大', '导电性好', '能燃烧'], [0],
              why: '疏松多孔的结构具有很强的吸附性。')
          .knowledge('碳单质'))
      .question(QuestionBuilder('石墨用作铅笔芯和电极，主要利用它的导电性和质软。', QuestionType.trueFalse)
          .judge(true, why: '石墨质软、导电，是良好的导体材料。')
          .knowledge('碳单质'))
      .question(QuestionBuilder('金刚石和石墨都是由碳元素组成的单质，它们的化学性质', QuestionType.singleChoice)
          .choice(['相同', '不同', '部分相同', '无法比较'], [0],
              why: '同种元素形成的单质化学性质相同，物理性质因结构不同而有差异。')
          .level(2)
          .knowledge('碳单质'))
      .build(),

  // ───────────── 突变与选择 ─────────────
  ExperimentBuilder(
    id: 'bio-mutation',
    title: '基因突变与自然选择',
    subtitle: '变异是不定向的，选择是定向的',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解突变和自然选择的区别')
      .goal('会用有利变异积累解释生物进化')
      .apparatus('果蝇培养瓶')
      .apparatus('镊子')
      .apparatus('放大镜')
      .apparatus('记录表')
      .model(MutationModel.new)
      .step(StepBuilder('设置种群', '种群数量 1000，突变率 0.01。')
          .when('population', 1000.0)
          .when('rate', 0.01))
      .step(StepBuilder('统计突变个体', '算出每代发生突变的个体数。')
          .atLeast('mutants', 5.0))
      .step(StepBuilder('加大选择压力', '把选择压力改为 0.5。')
          .when('selection', 0.5))
      .step(StepBuilder('统计存活者', '算出能存活下来的突变个体数。')
          .atLeast('survived', 9.0))
      .question(QuestionBuilder('基因突变的特点是', QuestionType.singleChoice)
          .choice(['不定向的', '定向的', '只发生在生殖细胞中', '一定会遗传给后代'], [0],
              why: '突变是不定向的，自然选择才是定向的。')
          .knowledge('基因突变'))
      .question(QuestionBuilder('自然选择决定生物进化方向，直接决定进化的是', QuestionType.singleChoice)
          .choice(['有利变异', '遗传和变异', '生物的迁入和迁出', '种群大小'], [1],
              why: '遗传和变异是基础，自然选择通过积累有利变异决定方向。')
          .level(2)
          .knowledge('自然选择'))
      .question(QuestionBuilder('有利变异是环境为了适应需要而定向产生的。', QuestionType.trueFalse)
          .judge(false, why: '变异是不定向的，环境只负责选择已有的有利变异。')
          .level(2)
          .knowledge('生物进化'))
      .build(),

  // ───────────── 翻译过程 ─────────────
  ExperimentBuilder(
    id: 'bio-protein',
    title: '遗传信息如何变成蛋白质',
    subtitle: '密码子与氨基酸',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('理解密码子的含义')
      .goal('知道碱基序列决定氨基酸序列')
      .apparatus('密码子表')
      .apparatus('遗传信息示意图')
      .apparatus('计算器')
      .apparatus('记录表')
      .model(ProteinSynthesisModel.new)
      .step(StepBuilder('选择片段一', '选择 DNA 模板链片段一。')
          .when('base', 0.0))
      .step(StepBuilder('写出密码子', '写出对应的 mRNA 密码子。')
          .whenText('codons', (t) => t.contains('ATG')))
      .step(StepBuilder('换成片段二', '把片段换成片段二。')
          .when('base', 1.0))
      .step(StepBuilder('判断是否终止', '这个片段是否含有终止密码子。')
          .whenText('stop', (t) => t.contains('继续')))
      .question(QuestionBuilder('决定氨基酸的密码子由几个碱基组成', QuestionType.singleChoice)
          .choice(['3 个', '2 个', '4 个', '6 个'], [0],
              why: 'mRNA 上每 3 个相邻碱基决定 1 个氨基酸，称为一个密码子。')
          .knowledge('基因的表达'))
      .question(QuestionBuilder('mRNA 上碱基的排列顺序决定', QuestionType.singleChoice)
          .choice(['蛋白质的氨基酸顺序', '氨基酸的种类', 'DNA 的结构', '细胞器的数量'], [0],
              why: '碱基序列决定氨基酸序列，进而决定蛋白质的结构。')
          .knowledge('基因的表达'))
      .question(QuestionBuilder('终止密码子也能编码一个氨基酸。', QuestionType.trueFalse)
          .judge(false, why: '终止密码子只表示翻译结束，不编码氨基酸。')
          .level(2)
          .knowledge('基因的表达'))
      .build(),

  // ───────────── 群落演替 ─────────────
  ExperimentBuilder(
    id: 'bio-succession',
    title: '群落的演替',
    subtitle: '从裸地到森林',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道初生演替与次生演替的区别')
      .goal('理解群落演替过程中物种组成的变化')
      .apparatus('样方框')
      .apparatus('记录板')
      .apparatus('卷尺')
      .apparatus('相机')
      .model(SuccessionModel.new)
      .step(StepBuilder('从裸地开始', '把演替时间设为 0。')
          .when('year', 0.0))
      .step(StepBuilder('判断阶段', '此时群落处于什么阶段。')
          .whenText('stage', (t) => t.contains('裸地')))
      .step(StepBuilder('推进时间', '把演替时间设为 3。')
          .when('year', 3.0))
      .step(StepBuilder('判断阶段', '此时群落处于什么阶段。')
          .whenText('stage', (t) => t.contains('乔木')))
      .question(QuestionBuilder('火灾过后的草原发生的演替属于', QuestionType.singleChoice)
          .choice(['次生演替', '初生演替', '没有演替', '不能确定'], [0],
              why: '原有土壤条件保留，属于次生演替，速度比初生演替快。')
          .knowledge('群落演替'))
      .question(QuestionBuilder('群落演替过程中物种丰富度的变化趋势是', QuestionType.singleChoice)
          .choice(['逐渐增加', '逐渐减少', '保持不变', '先增后减'], [0],
              why: '演替过程中物种数目增多，群落结构越来越复杂。')
          .knowledge('群落演替'))
      .question(QuestionBuilder('人类活动对群落演替总是起破坏作用。', QuestionType.trueFalse)
          .judge(false, why: '合理的人类活动可以改变演替的速度和方向。')
          .knowledge('群落演替'))
      .question(QuestionBuilder('在裸地上进行的演替和火灾后草原上的演替相比', QuestionType.singleChoice)
          .choice(['前者是初生演替、速度慢，后者是次生演替、速度快', '两者都是初生演替', '两者都是次生演替', '速度完全相同'], [0],
              why: '初生演替从没有土壤的地方开始，经历的时间长；次生演替保留了原有土壤条件，速度快。')
          .level(2)
          .knowledge('群落演替'))
      .build(),

  // ───────────── 能量流动 ─────────────
  ExperimentBuilder(
    id: 'bio-energy-flow',
    title: '生态系统的能量流动',
    subtitle: '为什么食物链都很短',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('掌握能量流动的特点')
      .goal('会算营养级之间的能量传递')
      .apparatus('生态缸')
      .apparatus('水草')
      .apparatus('小鱼')
      .apparatus('能量金字塔模型')
      .model(EnergyFlowModel.new)
      .step(StepBuilder('设置太阳能', '生产者固定 10000 J 能量，传递效率 20%。')
          .when('producer', 10000.0)
          .when('efficiency', 0.2))
      .step(StepBuilder('算初级消费者', '算出初级消费者获得的能量。')
          .atLeast('primary', 1500.0))
      .step(StepBuilder('算最高营养级', '算出最高营养级获得的能量。')
          .atMost('tertiary', 100.0))
      .step(StepBuilder('降低效率', '把传递效率改为 10%，再比较。')
          .when('efficiency', 0.1))
      .question(QuestionBuilder('生态系统中能量流动的特点是', QuestionType.singleChoice)
          .choice(['单向流动、逐级递减', '循环流动、保持不变', '双向流动、逐级增加', '单向流动、逐级增加'], [0],
              why: '能量不能循环使用，且沿食物链逐级递减。')
          .knowledge('生态系统能量流动'))
      .question(QuestionBuilder('生态系统中能量在相邻两个营养级之间的传递效率一般为', QuestionType.singleChoice)
          .choice(['10% 到 20%', '50% 到 60%', '80% 到 90%', '接近 100%'], [0],
              why: '大部分能量通过呼吸作用以热能散失，传递效率只有 10% 到 20%。')
          .knowledge('生态系统能量流动'))
      .question(QuestionBuilder('食物链一般不会超过 4 到 5 个营养级，是因为能量逐级递减。', QuestionType.trueFalse)
          .judge(true, why: '能量递减使最高营养级能获得的能量太少，无法维持大量个体。')
          .knowledge('生态系统能量流动'))
      .question(QuestionBuilder('流入生态系统的总能量是', QuestionType.singleChoice)
          .choice(['生产者固定的太阳能总量', '所有生物呼吸作用释放的热能', '分解者分解有机物得到的能量', '消费者摄入食物的总能量'], [0],
              why: '流经生态系统的总能量是生产者固定的太阳能总量。')
          .level(2)
          .knowledge('生态系统能量流动'))
      .build(),

  // ───────────── 蒸腾作用 ─────────────
  ExperimentBuilder(
    id: 'bio-transpiration',
    title: '植物的蒸腾作用',
    subtitle: '水怎样从叶片跑掉',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('理解蒸腾作用的过程与意义')
      .goal('会分析影响蒸腾作用的因素')
      .apparatus('带叶枝条')
      .apparatus('锥形瓶')
      .apparatus('凡士林')
      .apparatus('天平')
      .model(TranspirationModel.new)
      .step(StepBuilder('设置条件', '光照强度 80%，空气湿度 50%。')
          .when('light', 0.8)
          .when('humidity', 0.5))
      .step(StepBuilder('计算蒸腾速率', '算出此时的蒸腾速率。')
          .atLeast('rate', 30.0))
      .step(StepBuilder('增大湿度', '把空气湿度改为 90%。')
          .when('humidity', 0.9))
      .step(StepBuilder('再算一次', '比较两次的蒸腾速率。')
          .atMost('rate', 15.0))
      .question(QuestionBuilder('植物蒸腾作用的主要部位是', QuestionType.singleChoice)
          .choice(['叶片的气孔', '根', '茎', '花'], [0],
              why: '水分主要通过叶片上的气孔散失。')
          .knowledge('植物的蒸腾作用'))
      .question(QuestionBuilder('空气湿度越大，蒸腾作用', QuestionType.singleChoice)
          .choice(['越弱', '越强', '不变', '先变强后变弱'], [0],
              why: '空气湿度大时叶片内外水蒸气浓度差小，蒸腾变弱。')
          .knowledge('植物的蒸腾作用'))
      .question(QuestionBuilder('蒸腾作用散失水分并拉动水和无机盐向上运输。', QuestionType.trueFalse)
          .judge(true, why: '蒸腾产生的拉力是植物吸水的主要动力。')
          .knowledge('植物的蒸腾作用'))
      .build(),

  // ───────────── 食物与消化 ─────────────
  ExperimentBuilder(
    id: 'bio-digestion',
    title: '食物中的营养物质',
    subtitle: '糖类、蛋白质与脂肪',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道三大营养物质及其供能特点')
      .goal('会看食品营养成分表')
      .apparatus('米饭')
      .apparatus('馒头')
      .apparatus('牛奶')
      .apparatus('营养成分表')
      .model(DigestionModel.new)
      .step(StepBuilder('选择米饭', '把食物选为米饭。')
          .when('food', 0.0))
      .step(StepBuilder('判断主要供能物质', '判断米饭的主要供能物质是什么。')
          .whenText('main', (t) => t.contains('糖类')))
      .step(StepBuilder('换成馒头', '把食物换成馒头。')
          .when('food', 1.0))
      .step(StepBuilder('换成牛奶', '把食物换成牛奶，比较供能物质的差别。')
          .when('food', 2.0)
          .whenText('main', (t) => t.contains('脂肪')))
      .question(QuestionBuilder('人体最主要的供能物质是', QuestionType.singleChoice)
          .choice(['糖类', '蛋白质', '脂肪', '维生素'], [0],
              why: '糖类是生命活动的主要供能物质。')
          .knowledge('人体的营养'))
      .question(QuestionBuilder('在人体内，脂肪的主要作用是', QuestionType.singleChoice)
          .choice(['主要作为储能物质', '主要供能', '构成细胞膜', '调节新陈代谢'], [0],
              why: '脂肪是体内主要的储能物质。')
          .knowledge('人体的营养'))
      .question(QuestionBuilder('维生素不为人体提供能量，但对维持生命活动必不可少。', QuestionType.trueFalse)
          .judge(true, why: '维生素不供能，但参与调节代谢、预防疾病。')
          .knowledge('人体的营养'))
      .question(QuestionBuilder('某人每天需要能量 8400 kJ，若全部由糖类提供，需要糖类约', QuestionType.numeric)
          .numeric('525', tol: 0.08, why: '糖类每克供能约 16 kJ，8400/16 = 525 g。')
          .level(2)
          .knowledge('人体的营养'))
      .build(),

  // ───────────── 病毒与细菌 ─────────────
  ExperimentBuilder(
    id: 'bio-virus',
    title: '病毒与细菌',
    subtitle: '为什么病毒只能寄生生活',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道病毒没有细胞结构')
      .goal('区分病毒与细菌的基本特征')
      .apparatus('病毒结构模型')
      .apparatus('细菌模型')
      .apparatus('电子显微镜照片')
      .apparatus('放大镜')
      .model(VirusModel.new)
      .step(StepBuilder('观察病毒', '把观察对象选为病毒。')
          .when('type', 0.0))
      .step(StepBuilder('判断结构', '判断病毒有没有细胞结构。')
          .whenText('structure', (t) => t.contains('没有细胞结构')))
      .step(StepBuilder('换成细菌', '把观察对象换成细菌。')
          .when('type', 1.0))
      .step(StepBuilder('归纳特点', '细菌属于哪类生物。')
          .whenText('conclusion', (t) => t.contains('单细胞')))
      .question(QuestionBuilder('下列关于病毒的说法正确的是', QuestionType.singleChoice)
          .choice(['病毒没有细胞结构', '病毒能独立生活', '病毒有细胞壁', '病毒能独立进行光合作用'], [0],
              why: '病毒只由蛋白质外壳和内部遗传物质组成，必须寄生在活细胞内。')
          .knowledge('病毒'))
      .question(QuestionBuilder('细菌属于', QuestionType.singleChoice)
          .choice(['单细胞原核生物', '多细胞真核生物', '没有细胞结构的生物', '病毒'], [0],
              why: '细菌是单细胞生物，只有核糖体，没有成形的细胞核。')
          .knowledge('细菌'))
      .question(QuestionBuilder('病毒可以用细菌的培养基单独培养。', QuestionType.trueFalse)
          .judge(false, why: '病毒必须寄生在活细胞内才能繁殖。')
          .knowledge('病毒'))
      .build(),

  // ───────────── 有丝分裂 ─────────────
  ExperimentBuilder(
    id: 'bio-cell-division',
    title: '细胞的有丝分裂',
    subtitle: '染色体的行为',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('掌握有丝分裂各时期的特点')
      .goal('理解染色体与 DNA 的数量变化')
      .apparatus('洋葱根尖切片')
      .apparatus('显微镜')
      .apparatus('解离液')
      .apparatus('龙胆紫溶液')
      .model(CellDivisionModel.new)
      .step(StepBuilder('观察间期', '把分裂时期选为间期。')
          .when('stage', 0.0))
      .step(StepBuilder('确认时期', '确认当前是不是间期。')
          .whenText('stage', (t) => t.contains('间期')))
      .step(StepBuilder('切换到后期', '把时期切换为后期。')
          .when('stage', 3.0))
      .step(StepBuilder('确认时期', '确认当前是不是后期。')
          .whenText('stage', (t) => t.contains('后期')))
      .question(QuestionBuilder('有丝分裂中期着丝点排列在赤道板上', QuestionType.singleChoice)
          .choice(['正确', '错误', '只在植物细胞中正确', '只在动物细胞中正确'], [0],
              why: '中期染色体的着丝点排列在赤道板两侧，是观察染色体形态数目的最佳时期。')
          .knowledge('有丝分裂'))
      .question(QuestionBuilder('有丝分裂过程中 DNA 含量加倍发生在', QuestionType.singleChoice)
          .choice(['间期', '前期', '中期', '末期'], [0],
              why: '间期完成 DNA 分子的复制，染色体数目不变但 DNA 数目加倍。')
          .knowledge('有丝分裂'))
      .question(QuestionBuilder('有丝分裂后期，着丝点分裂，染色体数目暂时加倍。', QuestionType.trueFalse)
          .judge(true, why: '后期着丝点分裂，姐妹染色单体分开成为两条染色体。')
          .level(2)
          .knowledge('有丝分裂'))
      .build(),

  // ───────────── 声音传感器 ─────────────
  ExperimentBuilder(
    id: 'tech-sound-sensor',
    title: '声音传感器与听力保护',
    subtitle: '分贝计的应用',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('理解分贝与响度的关系')
      .goal('能用声音传感器设计报警装置')
      .apparatus('声音传感器')
      .apparatus('分贝计')
      .apparatus('蜂鸣器')
      .apparatus('Arduino 控制板')
      .model(SoundSensorModel.new)
      .step(StepBuilder('设置安静环境', '声音强度设为 30 dB，声源为普通说话。')
          .when('level', 30.0)
          .when('kind', 0.0))
      .step(StepBuilder('判断安全', '判断此时是否安全。')
          .whenText('state', (t) => t.contains('安全')))
      .step(StepBuilder('提高声强', '把声音强度提高到 100 dB。')
          .when('level', 100.0))
      .step(StepBuilder('再次判断', '此时对听力有没有危害。')
          .whenText('state', (t) => t.contains('超过安全值')))
      .question(QuestionBuilder('为保护听力，声音不应超过', QuestionType.singleChoice)
          .choice(['90 dB', '50 dB', '30 dB', '120 dB'], [0],
              why: '超过 90 dB 长时间会损伤听力，超过 50 dB 会影响睡眠和正常工作。')
          .knowledge('传感器'))
      .question(QuestionBuilder('声音传感器把声音的强弱转换成', QuestionType.singleChoice)
          .choice(['电信号', '温度', '光', '质量'], [0],
              why: '传感器把非电量转换为可测量的电信号。')
          .knowledge('传感器'))
      .question(QuestionBuilder('分贝值越大，声音听起来越响。', QuestionType.trueFalse)
          .judge(true, why: '分贝数越大表示声音越强。')
          .knowledge('传感器'))
      .question(QuestionBuilder('在嘈杂的街道上人们往往会自动提高说话音量，这种现象说明', QuestionType.singleChoice)
          .choice(['声音的响度与客观环境有关', '声音的频率由人控制', '声音在真空中传播更快', '分贝计会改变声音'], [0],
              why: '背景噪声越强，人为会提高说话响度以保证交流清晰。')
          .level(2)
          .knowledge('传感器'))
      .build(),

  // ───────────── 加速度传感器 ─────────────
  ExperimentBuilder(
    id: 'tech-accel-sensor',
    title: '加速度传感器',
    subtitle: '手机计步是怎么做到的',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('理解加速度传感器的原理')
      .goal('能用传感器设计计步与防摔装置')
      .apparatus('三轴加速度传感器')
      .apparatus('Arduino 控制板')
      .apparatus('显示屏')
      .apparatus('手机')
      .model(AccelSensorModel.new)
      .step(StepBuilder('静止状态', '把加速度设为 0。')
          .when('a', 0.0))
      .step(StepBuilder('判断状态', '此时物体是静止还是运动的。')
          .whenText('direction', (t) => t.contains('静止')))
      .step(StepBuilder('加速运动', '把加速度设为 5 m/s²。')
          .when('a', 5.0))
      .step(StepBuilder('判断方向', '此时物体是加速还是减速。')
          .whenText('direction', (t) => t.contains('向前')))
      .question(QuestionBuilder('加速度传感器测量的是', QuestionType.singleChoice)
          .choice(['速度变化的快慢', '物体速度', '物体位移', '物体的质量'], [0],
              why: '加速度描述速度变化的快慢。')
          .knowledge('传感器'))
      .question(QuestionBuilder('手机计步功能主要利用的是', QuestionType.singleChoice)
          .choice(['加速度传感器', '光敏电阻', '热敏电阻', '声音传感器'], [0],
              why: '每走一步身体会有节奏性的加速度变化。')
          .knowledge('传感器'))
      .question(QuestionBuilder('物体做匀速直线运动时加速度为零。', QuestionType.trueFalse)
          .judge(true, why: '速度大小和方向都不变，加速度为零。')
          .knowledge('传感器'))
      .question(QuestionBuilder('手机从 1 m 高处自由下落，落地瞬间加速度约为', QuestionType.numeric)
          .numeric('10', tol: 0.08, why: '自由落体加速度恒为 g，约 10 m/s²。')
          .level(2)
          .knowledge('传感器'))
      .build(),
];
