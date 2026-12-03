import '../domain/models.dart';
import '../engine/models/bio_more.dart';
import '../engine/models/chemistry_more.dart';
import '../engine/models/electricity_more.dart';
import '../engine/models/mechanics_more.dart';
import '../engine/models/newton_lab.dart';
import '../engine/models/tech_more.dart';
import 'builders.dart';

/// 第二批扩充：初中与高中物理、化学、生物、科技共 26 个实验
final List<Experiment> expandedExperiments = [
  // ───────────────────────── 初中物理：力的合成 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-force-vector',
    title: '力的合成与分解',
    subtitle: '两个力合成时合力有多大',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('会用平行四边形定则求合力')
      .goal('理解合力与两力夹角的关系')
      .apparatus('弹簧测力计')
      .apparatus('橡皮筋')
      .apparatus('白纸与刻度尺')
      .model(ForceVectorModel.new)
      .step(StepBuilder('设置两个力', '把 F₁ 设为 30 N，F₂ 设为 40 N。')
          .when('f1', 30.0)
          .when('f2', 40.0))
      .step(StepBuilder('读取合力', '观察平行四边形对角线的长度，读出合力大小。')
          .atLeast('resultant', 40.0))
      .step(StepBuilder('减小夹角', '把两力夹角改为 30°，比较合力变化。')
          .when('angle', 30.0))
      .step(StepBuilder('增大夹角', '把两力夹角改为 150°，观察合力的变化。')
          .when('angle', 150.0))
      .question(QuestionBuilder('两个力大小相等、夹角为 60° 时，合力大小等于', QuestionType.singleChoice)
          .choice(['一个分力的大小', '两个分力的大小', '两个分力大小之和', '无法确定'], [0],
              why: '等大两力夹角为 60° 时，合力等于其中一个分力的大小。')
          .knowledge('力的合成'))
      .question(QuestionBuilder('30 N 与 40 N 两个力垂直作用时，合力为', QuestionType.numeric)
          .numeric('50', tol: 0.05, why: 'F = √(30² + 40²) = 50 N。')
          .knowledge('力的合成'))
      .question(QuestionBuilder('在力的合成中，两力夹角越大，合力越小。', QuestionType.trueFalse)
          .judge(true, why: '由 F² = F₁² + F₂² + 2F₁F₂cosθ 可知，θ 越大合力越小。')
          .knowledge('力的合成'))
      .build(),

  // ───────────────────────── 初中物理：功与功率 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-work-power',
    title: '功与功率',
    subtitle: '做功多少与做功快慢',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('理解功的计算公式 W = Fs')
      .goal('理解功率表示做功的快慢')
      .apparatus('弹簧测力计')
      .apparatus('小车')
      .apparatus('秒表')
      .apparatus('刻度尺')
      .model(WorkPowerModel.new)
      .step(StepBuilder('设置拉力与距离', '把拉力设为 20 N，移动距离设为 5 m。')
          .when('force', 20.0)
          .when('distance', 5.0))
      .step(StepBuilder('读取做功多少', '观察读数中的做功大小。')
          .atLeast('work', 50.0))
      .step(StepBuilder('缩短时间', '把做功时间改为 5 s，观察功率变化。')
          .when('time', 5.0))
      .step(StepBuilder('比较功率', '记录此时的平均功率。')
          .atLeast('power', 15.0))
      .question(QuestionBuilder('功率是表示什么的物理量', QuestionType.singleChoice)
          .choice(['做功多少', '做功快慢', '物体的动能', '物体的重力'], [1],
              why: '功率 P = W/t 表示做功的快慢。')
          .knowledge('功率'))
      .question(QuestionBuilder('拉力 20 N 的物体沿力的方向移动 5 m，外力做功为', QuestionType.numeric)
          .numeric('100', tol: 0.05, why: 'W = Fs = 20 × 5 = 100 J。')
          .knowledge('功'))
      .question(QuestionBuilder('做功时间越短，在做功多少相同的情况下功率越大。', QuestionType.trueFalse)
          .judge(true, why: 'P = W/t，W 相同时 t 越小功率越大。')
          .knowledge('功率'))
      .build(),

  // ───────────────────────── 初中物理：动能与势能 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-energy',
    title: '动能与势能的转化',
    subtitle: '能量守恒的简单验证',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('理解动能与重力势能的概念')
      .goal('验证机械能转化过程中总量不变')
      .apparatus('小球')
      .apparatus('刻度尺')
      .apparatus('秒表')
      .apparatus('天平')
      .model(EnergyModel.new)
      .step(StepBuilder('设置动能条件', '把质量设为 2 kg，速度设为 3 m/s。')
          .when('mass', 2.0)
          .when('speed', 3.0))
      .step(StepBuilder('读取动能', '观察读数中的动能大小。')
          .atLeast('ke', 9.0))
      .step(StepBuilder('改变高度', '把高度改为 10 m，观察重力势能。')
          .when('height', 10.0))
      .step(StepBuilder('读取势能', '记录此时的重力势能。')
          .atLeast('pe', 100.0))
      .question(QuestionBuilder('质量为 2 kg 的物体速度为 3 m/s 时，动能为', QuestionType.numeric)
          .numeric('9', tol: 0.05, why: 'E动 = ½mv² = ½ × 2 × 9 = 9 J。')
          .knowledge('动能'))
      .question(QuestionBuilder('物体的速度越大，动能', QuestionType.singleChoice)
          .choice(['越大', '越小', '不变', '先增后减'], [0],
              why: '由 E动 = ½mv² 可知速度越大动能越大。')
          .knowledge('动能'))
      .question(QuestionBuilder('物体从高处下落时，重力势能转化为动能。', QuestionType.trueFalse)
          .judge(true, why: '不计空气阻力时，下落过程中重力势能减小、动能增大。')
          .knowledge('重力势能'))
      .build(),

  // ───────────────────────── 初中物理：滑轮组 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-pulley',
    title: '滑轮组的省力与费距离',
    subtitle: '任何机械都不省功',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('理解滑轮组可以省力但要多移动距离')
      .goal('理解机械效率的含义')
      .apparatus('定滑轮')
      .apparatus('动滑轮')
      .apparatus('细绳')
      .apparatus('钩码')
      .apparatus('弹簧测力计')
      .model(PulleyModel.new)
      .step(StepBuilder('设置装置', '把物重设为 60 N，承重绳段数设为 3。')
          .when('load', 60.0)
          .when('n', 3.0))
      .step(StepBuilder('读取拉力', '观察弹簧测力计的示数。')
          .atLeast('effort', 20.0))
      .step(StepBuilder('增加绳段数', '把承重绳段数改为 5，比较拉力变化。')
          .when('n', 5.0))
      .step(StepBuilder('降低效率', '把机械效率改为 0.8，观察拉力变化。')
          .when('eta', 0.8))
      .question(QuestionBuilder('使用任何机械时', QuestionType.singleChoice)
          .choice(['可以省功', '可以省力又省距离', '不能省功', '只能省距离'], [2],
              why: '任何机械都不能省功，省力必然费距离。')
          .knowledge('简单机械'))
      .question(QuestionBuilder('承重绳段数为 3 的滑轮组提升 60 N 的物体，机械效率为 90%，需要的拉力约为', QuestionType.numeric)
          .numeric('22.2', tol: 0.06, why: 'F = G/(nη) = 60/(3 × 0.9) ≈ 22.2 N。')
          .knowledge('滑轮组'))
      .question(QuestionBuilder('滑轮组越省力，绳子自由端移动的距离就越长。', QuestionType.trueFalse)
          .judge(true, why: '由 W = Fs = Gh 可知，省力越多 s 越大。')
          .knowledge('简单机械'))
      .build(),

  // ───────────────────────── 初中物理：自由落体 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-fall',
    title: '自由落体运动',
    subtitle: 'v² = 2gh 的应用',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解自由落体是初速度为零的匀加速运动')
      .goal('会用 v² = 2gh 估算落地速度')
      .apparatus('重物')
      .apparatus('刻度尺')
      .apparatus('秒表')
      .apparatus('电子天平')
      .model(FreeFallModel.new)
      .step(StepBuilder('设定高度', '把下落高度设为 20 m。')
          .when('h', 20.0))
      .step(StepBuilder('读取落地速度', '由高度算出落地速度并与测量值比较。')
          .atLeast('velocity', 19.0))
      .step(StepBuilder('改变高度', '把高度改为 45 m，再算一次落地速度。')
          .when('h', 45.0))
      .question(QuestionBuilder('自由落体运动的初速度', QuestionType.singleChoice)
          .choice(['为零', '不为零', '先增大后减小', '等于重力加速度'], [0],
              why: '自由落体是初速度为零的匀加速直线运动。')
          .knowledge('自由落体'))
      .question(QuestionBuilder('从 20 m 高处自由落体，落地速度约为（g 取 10 m/s²）', QuestionType.numeric)
          .numeric('20', tol: 0.05, why: 'v = √(2gh) = √(2 × 10 × 20) = 20 m/s。')
          .knowledge('自由落体'))
      .question(QuestionBuilder('自由落体运动的加速度大小约为 10 m/s²，与物体的质量无关。', QuestionType.trueFalse)
          .judge(true, why: '重力加速度是自由落体的加速度，与质量无关。')
          .knowledge('自由落体'))
      .build(),

  // ───────────────────────── 初中物理：电磁铁 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-electromagnet',
    title: '探究电磁铁磁性强弱',
    subtitle: '匝数与电流对磁性的影响',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(35)
      .goal('知道电磁铁的磁性强弱与哪些因素有关')
      .goal('会用电流大小和线圈匝数控制磁性')
      .apparatus('铁芯')
      .apparatus('漆包线')
      .apparatus('电源')
      .apparatus('电流表')
      .apparatus('大头针')
      .model(ElectromagnetModel.new)
      .step(StepBuilder('设置线圈', '把线圈匝数设为 100 匝，电流设为 1 A。')
          .when('turns', 100.0)
          .when('current', 1.0))
      .step(StepBuilder('观察吸起的大头针', '记录电磁铁的磁力。')
          .atLeast('force', 2.0))
      .step(StepBuilder('增大电流', '把电流改为 2 A，观察磁力变化。')
          .when('current', 2.0))
      .step(StepBuilder('比较磁力', '记录此时的磁力并与原来比较。')
          .atLeast('force', 3.0))
      .question(QuestionBuilder('电磁铁的磁性强弱与下列哪个因素无关', QuestionType.singleChoice)
          .choice(['线圈匝数', '电流大小', '铁芯材料', '电流方向'], [3],
              why: '电流方向只改变磁极方向，不改变磁性强弱。')
          .knowledge('电磁铁'))
      .question(QuestionBuilder('要增强电磁铁的磁性，可以', QuestionType.singleChoice)
          .choice(['减少匝数', '增大电流', '改变电流方向', '换用更细的导线'], [1],
              why: '线圈匝数越多、电流越大，磁性越强。')
          .knowledge('电磁铁'))
      .question(QuestionBuilder('电磁铁能吸引铁钉，说明它的铁芯被磁化成了磁体。', QuestionType.trueFalse)
          .judge(true, why: '磁性材料放入磁场中会被磁化而表现出磁性。')
          .knowledge('磁化'))
      .build(),

  // ───────────────────────── 初中物理：家庭电路 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-household',
    title: '家庭电路与用电器总功率',
    subtitle: '同时使用多个大功率用电器会怎样',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('知道家庭电路中用电器是并联的')
      .goal('会计算总功率与干路电流')
      .apparatus('电能表')
      .apparatus('空气开关')
      .apparatus('插线板')
      .apparatus('常用家用电器')
      .model(HouseholdModel.new)
      .step(StepBuilder('设置单个用电器', '把单个用电器功率设为 1000 W，使用 3 台。')
          .when('power', 1000.0)
          .when('count', 3.0))
      .step(StepBuilder('读取总功率', '观察干路上的总功率。')
          .atLeast('total', 2000.0))
      .step(StepBuilder('增加用电器', '把同时使用的用电器增加到 6 台。')
          .when('count', 6.0))
      .step(StepBuilder('观察电流', '查看干路电流是否超过安全值。')
          .atLeast('current', 20.0))
      .question(QuestionBuilder('家庭电路中各用电器之间的连接方式是', QuestionType.singleChoice)
          .choice(['串联', '并联', '有的串联有的并联', '不确定'], [1],
              why: '并联时各用电器都能独立工作，且两端电压都是 220 V。')
          .knowledge('家庭电路'))
      .question(QuestionBuilder('一台 1000 W 的电热器在 220 V 电路中工作时的电流约为', QuestionType.numeric)
          .numeric('4.55', tol: 0.06, why: 'I = P/U = 1000/220 ≈ 4.55 A。')
          .knowledge('家庭电路'))
      .question(QuestionBuilder('同时使用过多大功率用电器，容易使空气开关跳闸。', QuestionType.trueFalse)
          .judge(true, why: '干路电流过大时空气开关会自动断开，保护电路。')
          .knowledge('家庭电路'))
      .build(),

  // ───────────────────────── 高中物理：电阻定律 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-resist-law',
    title: '导体的电阻定律',
    subtitle: 'R = ρL/S',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解电阻是导体本身的一种性质')
      .goal('会用 R = ρL/S 分析电阻大小')
      .apparatus('金属导线')
      .apparatus('电流表')
      .apparatus('电压表')
      .apparatus('螺旋测微器')
      .model(ResistanceLawModel.new)
      .step(StepBuilder('选择铜导线', '材料选铜，导线长 2 m，横截面积 1 mm²。')
          .when('material', 0.0)
          .when('length', 2.0))
      .step(StepBuilder('读取电阻', '由公式算出导线的电阻。')
          .atLeast('resistance', 0.03))
      .step(StepBuilder('加长导线', '把导线长度改为 10 m，观察电阻变化。')
          .when('length', 10.0))
      .step(StepBuilder('更换材料', '把材料换成铁，比较电阻大小。')
          .when('material', 1.0))
      .question(QuestionBuilder('导体的电阻大小与下列哪个因素无关', QuestionType.singleChoice)
          .choice(['导体长度', '横截面积', '材料性质', '导体两端电压'], [3],
              why: '电阻由导体本身的长度、横截面积和材料决定，与电压、电流无关。')
          .knowledge('电阻定律'))
      .question(QuestionBuilder('一根铜导线长度变为原来的 2 倍、横截面积不变，电阻变为', QuestionType.singleChoice)
          .choice(['原来的一半', '与原来相等', '原来的 2 倍', '原来的 4 倍'], [2],
              why: '由 R = ρL/S 可知电阻与长度成正比。')
          .knowledge('电阻定律'))
      .question(QuestionBuilder('把导线的横截面积增大一倍，其电阻会减小为原来的一半。', QuestionType.trueFalse)
          .judge(true, why: '电阻与横截面积成反比。')
          .knowledge('电阻定律'))
      .build(),

  // ───────────────────────── 高中物理：圆周运动 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-circular',
    title: '圆周运动与向心力',
    subtitle: 'a = v²/r 与向心力',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解匀速圆周运动的向心加速度')
      .goal('会用 F = mv²/r 计算向心力')
      .apparatus('小球')
      .apparatus('细绳')
      .apparatus('光电门')
      .apparatus('秒表')
      .model(CircularMotionModel.new)
      .step(StepBuilder('设置半径与速度', '把半径设为 2 m，线速度设为 6 m/s。')
          .when('r', 2.0)
          .when('v', 6.0))
      .step(StepBuilder('读取向心加速度', '观察向心加速度读数。')
          .atLeast('acceleration', 15.0))
      .step(StepBuilder('减小半径', '把半径改为 1 m，比较向心加速度变化。')
          .when('r', 1.0))
      .step(StepBuilder('计算向心力', '记录此时需要的向心力。')
          .atLeast('force', 30.0))
      .question(QuestionBuilder('做匀速圆周运动的物体', QuestionType.singleChoice)
          .choice(['速度大小不变', '速度方向不变', '加速度为零', '处于平衡状态'], [0],
              why: '匀速圆周运动的线速度大小不变，但方向不断改变，因此有向心加速度。')
          .knowledge('圆周运动'))
      .question(QuestionBuilder('半径为 2 m、线速度为 6 m/s 时，向心加速度为', QuestionType.numeric)
          .numeric('18', tol: 0.05, why: 'a = v²/r = 36/2 = 18 m/s²。')
          .knowledge('向心加速度'))
      .question(QuestionBuilder('向心力是物体受到的某一个力，不是额外产生的力。', QuestionType.trueFalse)
          .judge(true, why: '向心力是径向合力的效果，由重力、绳的拉力等实际受力提供。')
          .knowledge('向心力'))
      .build(),

  // ───────────────────────── 高中物理：功与能 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-work-energy',
    title: '探究功与速度变化的关系',
    subtitle: '合外力做的功等于物体动能的变化量',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(45)
      .goal('理解动能定理的内容与适用范围')
      .goal('会用 W = Fs 与 Ek = ½mv² 进行定量计算')
      .goal('通过实验数据体会「功是改变动能的量」')
      .apparatus('小车')
      .apparatus('橡皮筋')
      .apparatus('打点计时器')
      .apparatus('刻度尺')
      .model(WorkEnergyModel.new)
      .step(StepBuilder('设定质量', '把小车质量设为 1.0 kg。')
          .when('mass', 1.0))
      .step(StepBuilder('设定恒力', '把恒力设为 5.0 N，位移设为 3.0 m。')
          .when('force', 5.0)
          .when('target', 3.0))
      .step(StepBuilder('推小车做功', '松开小车，观察功 W 与动能 Ek 是否相等。')
          .atLeast('v', 1.0))
      .step(StepBuilder('对比功与动能', '比较读数中的做功 W 和动能 Ek，验证动能定理。')
          .atLeast('work', 10.0))
      .question(QuestionBuilder('动能定理的表达式是', QuestionType.singleChoice)
          .choice(['W = Ek₁ - Ek₂', 'W = mv²', 'W = mgh', 'W = F·s/t'], [0],
              why: '合外力做的总功等于物体动能的变化量：W = ΔEk = ½mv² - ½mv(初)²。')
          .knowledge('动能定理'))
      .question(QuestionBuilder('质量 2.0 kg 的物体在恒力 10 N 作用下沿力的方向移动 3.0 m，求合外力做的功', QuestionType.numeric)
          .numeric('30', tol: 0.05,
              why: 'W = Fs = 10 N × 3.0 m = 30 J。')
          .knowledge('功的计算'))
      .question(QuestionBuilder('若物体初速度为零，合力做的功等于', QuestionType.singleChoice)
          .choice(['零', '物体的动能', '物体的重力势能', '物体的总机械能'], [1],
              why: '由动能定理 W = ΔEk = Ek - 0 = Ek。')
          .knowledge('动能定理'))
      .question(QuestionBuilder('关于动能定理的适用情况，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['对恒力做功适用', '对变力做功也适用', '只适用于直线运动', '任何过程都适用'], [0, 1, 3],
              why: '动能定理对恒力、变力、曲线运动都成立，是最普适的功能关系之一。')
          .level(2)
          .knowledge('动能定理'))
      .build(),

  // ───────────────────────── 高中物理：牛顿第三定律 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-newton3',
    title: '牛顿第三定律',
    subtitle: '作用力与反作用力',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('理解作用力与反作用力的关系')
      .goal('会计算加速度并比较相互作用力')
      .apparatus('力传感器')
      .apparatus('小车')
      .apparatus('砝码')
      .apparatus('打点计时器')
      .model(NewtonThirdModel.new)
      .step(StepBuilder('设置条件', '把质量设为 2 kg，合外力设为 10 N。')
          .when('mass', 2.0)
          .when('force', 10.0))
      .step(StepBuilder('计算加速度', '由 F = ma 求出加速度。')
          .atLeast('acceleration', 5.0))
      .step(StepBuilder('增大合外力', '把合外力改为 20 N，再算一次。')
          .when('force', 20.0))
      .step(StepBuilder('比较相互作用力', '观察反作用力的大小是否随之改变。')
          .whenNear('reaction', 20.0, 0.001))
      .question(QuestionBuilder('作用力与反作用力', QuestionType.singleChoice)
          .choice(['大小相等、方向相反', '作用在同一物体上', '可以相互抵消', '性质一定相同'], [0],
              why: '作用力与反作用力大小相等、方向相反，作用在两个不同物体上，不能相互抵消。')
          .knowledge('牛顿第三定律'))
      .question(QuestionBuilder('质量 2 kg 的物体受到 20 N 合外力时，加速度为', QuestionType.numeric)
          .numeric('10', tol: 0.05, why: 'a = F/m = 20/2 = 10 m/s²。')
          .knowledge('牛顿第二定律'))
      .question(QuestionBuilder('书放在水平桌面上，书对桌面的压力与桌面对书的支持力是一对平衡力。', QuestionType.trueFalse)
          .judge(false, why: '这两个力是一对作用力与反作用力，作用在两个不同物体上，不是平衡力。')
          .level(2)
          .knowledge('牛顿第三定律'))
      .build(),

  // ───────────────────────── 高中物理：电容器 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-capacitor',
    title: '电容器与电容',
    subtitle: 'Q = CU 与储能',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(40)
      .goal('理解电容器的电容与电荷量概念')
      .goal('会用 Q = CU 与 E = ½CU² 计算')
      .apparatus('电容器')
      .apparatus('灵敏电流计')
      .apparatus('直流电源')
      .apparatus('开关与导线')
      .model(CapacitorModel.new)
      .step(StepBuilder('设置电容器', '把电容设为 100 μF，电压设为 12 V。')
          .when('c', 100.0)
          .when('u', 12.0))
      .step(StepBuilder('读取电荷量', '观察电容器储存的电荷量。')
          .atLeast('q', 1000.0))
      .step(StepBuilder('提高电压', '把电压改为 24 V，再观察电荷量。')
          .when('u', 24.0))
      .step(StepBuilder('计算储能', '记录此时电容器储存的能量。')
          .atLeast('energy', 0.02))
      .question(QuestionBuilder('电容器的电容决定于', QuestionType.singleChoice)
          .choice(['电压', '电荷量', '两极板的正对面积、距离和介质', '与电压和电荷量都有关'], [2],
              why: '电容是电容器本身的属性，只由结构决定，与 Q、U 无关。')
          .knowledge('电容器'))
      .question(QuestionBuilder('电容 100 μF 的电容器接在 12 V 电源上，储存的电荷量为', QuestionType.numeric)
          .numeric('1200', tol: 0.05, why: 'Q = CU = 100 μF × 12 V = 1200 μC。')
          .knowledge('电容器'))
      .question(QuestionBuilder('电容器接在电压不变的电源上，增大电容，它储存的电荷量增多。', QuestionType.trueFalse)
          .judge(true, why: '由 Q = CU 可知，电压不变时电容越大电荷越多。')
          .knowledge('电容器'))
      .build(),

  // ───────────────────────── 高中物理：电动机 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-senior-motor',
    title: '电动机与反电动势',
    subtitle: '电能如何转化为机械能',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.analyze,
  )
      .forGrades([11, 12])
      .duration(45)
      .goal('理解电动机把电能转化为机械能')
      .goal('理解反电动势与线圈电阻发热')
      .apparatus('直流电动机')
      .apparatus('电流表与电压表')
      .apparatus('滑动变阻器')
      .apparatus('负载')
      .model(MotorModel.new)
      .step(StepBuilder('设置工作状态', '把电源电压设为 12 V，电流设为 2 A。')
          .when('u', 12.0)
          .when('i', 2.0))
      .step(StepBuilder('读取输入功率', '观察电动机输入的电功率。')
          .atLeast('power', 20.0))
      .step(StepBuilder('计算反电动势', '由 E反 = U − IR 算出反电动势。')
          .atLeast('back', 10.0))
      .step(StepBuilder('增大电流', '把电流改为 4 A，比较功率变化。')
          .when('i', 4.0))
      .question(QuestionBuilder('电动机工作时', QuestionType.singleChoice)
          .choice(['只把电能转化为机械能', '只把机械能转化为电能', '把电能转化为机械能，同时线圈发热', '把电能全部转化为内能'], [2],
              why: '电动机主要把电能转化为机械能，但线圈电阻上还会产生一部分热。')
          .knowledge('电动机'))
      .question(QuestionBuilder('电压 12 V、电流 2 A 时，电动机的输入功率为', QuestionType.numeric)
          .numeric('24', tol: 0.05, why: 'P = UI = 12 × 2 = 24 W。')
          .knowledge('电功率'))
      .question(QuestionBuilder('反电动势的方向与外加电压方向相反。', QuestionType.trueFalse)
          .judge(true, why: '反电动势由电磁感应产生，总是阻碍电流，所以与外加电压方向相反。')
          .level(2)
          .knowledge('反电动势'))
      .build(),

  // ───────────────────────── 化学：质量守恒 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-mass-conservation',
    title: '质量守恒定律',
    subtitle: '反应前后质量真的会变吗',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('理解质量守恒定律的内容')
      .goal('会分析有气体参加或生成的反应')
      .apparatus('锥形瓶')
      .apparatus('烧杯')
      .apparatus('电子天平')
      .apparatus('碳酸钠与稀盐酸')
      .model(MassConservationModel.new)
      .step(StepBuilder('称量药品', '把两种药品各设为 30 g。')
          .when('m1', 30.0)
          .when('m2', 30.0))
      .step(StepBuilder('敞口反应', '在敞口烧杯中反应，观察是否有气体逸出。')
          .atLeast('gas', 10.0))
      .step(StepBuilder('密闭反应', '把容器换成密闭锥形瓶，重新称量。')
          .when('sealed', 1.0))
      .step(StepBuilder('比较总质量', '比较反应前后的总质量。')
          .whenNear('after', 60.0, 0.001))
      .question(QuestionBuilder('化学反应前后，物质的总质量', QuestionType.singleChoice)
          .choice(['一定增加', '一定减少', '保持不变', '无法确定'], [2],
              why: '这是质量守恒定律，敞口装置中看起来质量变小是因为气体逸出了。')
          .knowledge('质量守恒定律'))
      .question(QuestionBuilder('质量守恒定律在化学计算中的重要应用是', QuestionType.singleChoice)
          .choice(['判断反应是否发生', '计算参加反应的物质质量', '判断反应快慢', '检验生成物性质'], [1],
              why: '可根据质量守恒计算反应物或生成物的质量。')
          .knowledge('质量守恒定律'))
      .question(QuestionBuilder('镁条在空气中燃烧后，生成物的质量大于镁条的质量。', QuestionType.trueFalse)
          .judge(true, why: '参加反应的氧气质量也被计入了生成物，总质量仍然守恒。')
          .level(2)
          .knowledge('质量守恒定律'))
      .build(),

  // ───────────────────────── 化学：酸碱指示剂 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-indicator',
    title: '酸碱指示剂的使用',
    subtitle: '用石蕊和酚酞检验溶液酸碱性',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道石蕊和酚酞在酸碱溶液中的颜色变化')
      .goal('会用指示剂检验溶液的酸碱性')
      .apparatus('紫色石蕊试纸')
      .apparatus('无色酚酞试液')
      .apparatus('白瓷板')
      .apparatus('玻璃棒')
      .model(IndicatorModel.new)
      .step(StepBuilder('调节为酸性', '把溶液 pH 调到 3。')
          .when('ph', 3.0))
      .step(StepBuilder('观察石蕊颜色', '记录紫色石蕊试液的颜色。')
          .whenText('litmus', (t) => t.contains('红')))
      .step(StepBuilder('调节为中性', '把 pH 调到 7，观察颜色变化。')
          .when('ph', 7.0))
      .step(StepBuilder('调节为碱性', '把 pH 调到 11，观察石蕊变成什么颜色。')
          .when('ph', 11.0)
          .whenText('litmus', (t) => t.contains('蓝')))
      .question(QuestionBuilder('紫色石蕊试液遇酸性溶液变成', QuestionType.singleChoice)
          .choice(['蓝色', '红色', '仍为紫色', '无色'], [1],
              why: '紫色石蕊遇酸变红、遇碱变蓝。')
          .knowledge('酸碱指示剂'))
      .question(QuestionBuilder('无色酚酞试液遇碱性溶液变成', QuestionType.singleChoice)
          .choice(['红色', '蓝色', '紫色', '仍为无色'], [0],
              why: '酚酞遇碱变红，在酸性和中性溶液中保持无色。')
          .knowledge('酸碱指示剂'))
      .question(QuestionBuilder('酸碱指示剂只能粗略地检验溶液的酸碱性，不能测定具体 pH 数值。', QuestionType.trueFalse)
          .judge(true, why: '要准确测定 pH 应该使用 pH 试纸或 pH 计。')
          .knowledge('酸碱指示剂'))
      .build(),

  // ───────────────────────── 化学：空气的成分 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-air',
    title: '空气的成分',
    subtitle: '氮气、氧气各占多少',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('记住空气中各成分的体积分数')
      .goal('理解空气是混合物')
      .apparatus('集气瓶')
      .apparatus('红磷')
      .apparatus('燃烧匙')
      .apparatus('量筒')
      .model(AirCompositionModel.new)
      .step(StepBuilder('选择氮气', '在气体种类中选择氮气。')
          .when('component', 0.0))
      .step(StepBuilder('读取体积分数', '读出氮气在空气中的体积分数。')
          .atLeast('percent', 70.0))
      .step(StepBuilder('选择氧气', '把气体种类切换为氧气。')
          .when('component', 1.0))
      .step(StepBuilder('比较体积分数', '比较氧气与氮气体积分数的差别。')
          .atMost('percent', 25.0))
      .question(QuestionBuilder('空气中体积分数最大的气体是', QuestionType.singleChoice)
          .choice(['氧气', '氮气', '二氧化碳', '稀有气体'], [1],
              why: '氮气约占空气体积的 78%，氧气约占 21%。')
          .knowledge('空气的成分'))
      .question(QuestionBuilder('空气中氧气的体积分数约为', QuestionType.numeric)
          .numeric('21', tol: 0.03, why: '氧气约占空气体积的 21%。')
          .knowledge('空气的成分'))
      .question(QuestionBuilder('空气属于纯净物。', QuestionType.trueFalse)
          .judge(false, why: '空气由氮气、氧气等多种物质混合而成，属于混合物。')
          .knowledge('空气的成分'))
      .build(),

  // ───────────────────────── 化学：原电池 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-galvanic',
    title: '原电池的构成条件',
    subtitle: '电子从哪里流向哪里',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解原电池的构成条件')
      .goal('会判断原电池的正负极')
      .apparatus('锌片')
      .apparatus('铜片')
      .apparatus('稀硫酸')
      .apparatus('电流计')
      .apparatus('导线')
      .model(GalvanicModel.new)
      .step(StepBuilder('选择两种金属', '电极 1 选铜，电极 2 选锌。')
          .when('m1', 0.0)
          .when('m2', 1.0))
      .step(StepBuilder('读取电压', '观察电流计是否有电流通过。')
          .atLeast('voltage', 1.0))
      .step(StepBuilder('判断负极', '判断哪个电极是负极。')
          .whenText('negative', (t) => t.contains('锌')))
      .step(StepBuilder('换成相同金属', '把两个电极都换成铜，观察还能否构成原电池。')
          .when('m2', 0.0))
      .question(QuestionBuilder('构成原电池的基本条件是', QuestionType.singleChoice)
          .choice(['两电极活泼性不同、能自发进行的氧化还原反应、电解质溶液、闭合回路', '只要有两种金属', '只要有电流', '只要是电解质溶液'], [0],
              why: '四个条件缺一不可，活性相同的两个电极无法构成原电池。')
          .knowledge('原电池'))
      .question(QuestionBuilder('在铜锌原电池中，作负极的是', QuestionType.singleChoice)
          .choice(['铜', '锌', '两者都是', '取决于溶液'], [1],
              why: '锌比铜活泼，锌失电子作负极发生氧化反应。')
          .knowledge('原电池'))
      .question(QuestionBuilder('原电池中电子由负极经外电路流向正极。', QuestionType.trueFalse)
          .judge(true, why: '电子由负极流出经外电路到达正极，电流方向与电子方向相反。')
          .knowledge('原电池'))
      .build(),

  // ───────────────────────── 化学：燃烧与灭火 ─────────────────────────
  ExperimentBuilder(
    id: 'chem-combustion',
    title: '燃烧的条件与灭火原理',
    subtitle: '破坏哪个条件就能灭火',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('记住燃烧的三个条件')
      .goal('会用灭火原理解释生活现象')
      .apparatus('酒精灯')
      .apparatus('木块')
      .apparatus('烧杯')
      .apparatus('二氧化碳')
      .model(CombustionModel.new)
      .step(StepBuilder('设置燃烧条件', '把温度设为 400 °C，氧气浓度保持 21%。')
          .when('temp', 400.0)
          .when('oxygen', 21.0))
      .step(StepBuilder('点火', '点击「点火」，观察是否燃烧。')
          .whenText('state', (t) => t.contains('正在燃烧')))
      .step(StepBuilder('降低温度', '把温度降到 100 °C，观察燃烧是否停止。')
          .when('temp', 100.0))
      .step(StepBuilder('分析灭火原理', '判断此时为什么不再燃烧。')
          .whenText('state', (t) => t.contains('未燃烧')))
      .question(QuestionBuilder('燃烧需要同时满足的条件是', QuestionType.singleChoice)
          .choice(['可燃物', '温度达到着火点', '与氧气接触', '可燃物、温度达到着火点和与氧气接触'], [3],
              why: '三个条件必须同时满足。')
          .knowledge('燃烧与灭火'))
      .question(QuestionBuilder('用水灭火的主要原理是', QuestionType.singleChoice)
          .choice(['降低可燃物的着火点', '隔绝氧气', '使可燃物温度降到着火点以下', '移走可燃物'], [2],
              why: '水吸热使可燃物温度降到着火点以下，着火点本身并没有改变。')
          .level(2)
          .knowledge('燃烧与灭火'))
      .question(QuestionBuilder('油锅着火时用水浇灭是正确的做法。', QuestionType.trueFalse)
          .judge(false, why: '油的密度比水小，水会浮在油上继续燃烧，应盖上锅盖隔绝空气。')
          .level(2)
          .knowledge('燃烧与灭火'))
      .build(),

  // ───────────────────────── 生物：细胞结构 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-cell-structure',
    title: '细胞的结构与功能',
    subtitle: '每个结构各司其职',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(35)
      .goal('认识动物细胞与植物细胞的主要结构')
      .goal('能说出各结构的功能')
      .apparatus('显微镜')
      .apparatus('人口腔上皮细胞装片')
      .apparatus('洋葱鳞片叶表皮装片')
      .apparatus('细胞结构模型')
      .model(CellStructureModel.new)
      .step(StepBuilder('选择细胞核', '在结构列表中选择细胞核。')
          .when('index', 3.0))
      .step(StepBuilder('说出功能', '读出细胞核的主要功能。')
          .whenText('function', (t) => t.contains('遗传物质')))
      .step(StepBuilder('选择线粒体', '把结构切换为线粒体。')
          .when('index', 4.0))
      .step(StepBuilder('选择叶绿体', '把结构切换为叶绿体，并说出它的功能。')
          .when('index', 5.0)
          .whenText('function', (t) => t.contains('光合作用')))
      .question(QuestionBuilder('控制细胞生命活动的结构是', QuestionType.singleChoice)
          .choice(['细胞壁', '细胞膜', '细胞核', '液泡'], [2],
              why: '细胞核内含有遗传物质，是细胞生命活动的控制中心。')
          .knowledge('细胞结构'))
      .question(QuestionBuilder('被称为「动力车间」的结构是', QuestionType.singleChoice)
          .choice(['叶绿体', '线粒体', '液泡', '核糖体'], [1],
              why: '线粒体是有氧呼吸的主要场所，为细胞提供能量。')
          .knowledge('细胞结构'))
      .question(QuestionBuilder('动物细胞有细胞壁而植物细胞没有。', QuestionType.trueFalse)
          .judge(false, why: '恰恰相反，植物细胞有细胞壁，动物细胞没有。')
          .knowledge('细胞结构'))
      .build(),

  // ───────────────────────── 生物：细胞呼吸 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-respiration',
    title: '细胞呼吸与能量释放',
    subtitle: '有氧呼吸与无氧呼吸',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('比较有氧呼吸与无氧呼吸的产物和能量')
      .goal('理解细胞呼吸是生命活动的动力来源')
      .apparatus('酵母菌培养液')
      .apparatus('葡萄糖溶液')
      .apparatus('锥形瓶')
      .apparatus('澄清石灰水')
      .model(RespirationModel.new)
      .step(StepBuilder('保证氧气充足', '把葡萄糖设为 2 g，氧气设为 12 g。')
          .when('glucose', 2.0)
          .when('oxygen', 12.0))
      .step(StepBuilder('计算释放能量', '比较有氧呼吸释放的能量。')
          .atLeast('energy', 25.0))
      .step(StepBuilder('制造缺氧环境', '把氧气减少到 3 g，观察呼吸类型变化。')
          .when('oxygen', 3.0))
      .step(StepBuilder('比较能量', '比较无氧呼吸释放的能量。')
          .atMost('energy', 10.0))
      .question(QuestionBuilder('有氧呼吸释放的能量比无氧呼吸', QuestionType.singleChoice)
          .choice(['多', '少', '一样多', '无法比较'], [0],
              why: '有氧呼吸彻底分解有机物，释放的能量多得多。')
          .knowledge('细胞呼吸'))
      .question(QuestionBuilder('人体剧烈运动时肌肉细胞进行无氧呼吸的产物是', QuestionType.singleChoice)
          .choice(['二氧化碳和水', '乳酸', '酒精', '氧气'], [1],
              why: '人体肌肉细胞无氧呼吸产生乳酸，会导致肌肉酸痛。')
          .knowledge('细胞呼吸'))
      .question(QuestionBuilder('光合作用与呼吸作用都能合成 ATP，为生命活动提供能量。', QuestionType.trueFalse)
          .judge(true, why: '二者都能合成 ATP，但光合作用合成的是供自身使用的 ATP。')
          .level(2)
          .knowledge('细胞呼吸'))
      .build(),

  // ───────────────────────── 生物：反射与神经调节 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-reflex',
    title: '反射与神经调节',
    subtitle: '条件反射和非条件反射',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.analyze,
  )
      .forGrades([8, 9, 10])
      .duration(35)
      .goal('说出反射弧的五个环节')
      .goal('区分条件反射与非条件反射')
      .apparatus('反射弧模型')
      .apparatus('秒表')
      .apparatus('铃铛')
      .apparatus('一次性手套')
      .model(ReflexModel.new)
      .step(StepBuilder('选择针刺刺激', '把刺激类型设为针刺手指。')
          .when('stimulus', 0.0))
      .step(StepBuilder('判断反射类型', '判断它是条件反射还是非条件反射。')
          .whenText('conclusion', (t) => t.contains('非条件反射')))
      .step(StepBuilder('换成铃声刺激', '把刺激类型切换为听到铃声。')
          .when('stimulus', 2.0))
      .step(StepBuilder('再次判断', '此时参与的神经中枢有什么不同。')
          .whenText('conclusion', (t) => t.contains('条件反射')))
      .question(QuestionBuilder('反射弧的结构基础不包括下列哪一部分', QuestionType.singleChoice)
          .choice(['感受器', '传入神经', '神经中枢', '大脑皮层语言区'], [3],
              why: '语言区不属于反射弧，反射弧由感受器、传入神经、神经中枢、传出神经和效应器组成。')
          .knowledge('反射弧'))
      .question(QuestionBuilder('缩手反射这类非条件反射的特点是', QuestionType.singleChoice)
          .choice(['反应慢', '反应快', '需要大脑皮层高级中枢参与', '受大脑皮层控制'], [1],
              why: '非条件反射的神经中枢在脊髓，反应快。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('望梅止渴属于条件反射。', QuestionType.trueFalse)
          .judge(true, why: '望梅止渴由后天生活经验形成，是条件反射。')
          .knowledge('神经调节'))
      .build(),

  // ───────────────────────── 生物：伴性遗传 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-sex-linked',
    title: '伴性遗传的特点',
    subtitle: '为什么男性患者比女性多',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解伴 X 隐性遗传的遗传特点')
      .goal('会分析简单的伴性遗传杂交组合')
      .apparatus('遗传图解纸')
      .apparatus('红笔')
      .apparatus('计算器')
      .model(SexLinkedModel.new)
      .step(StepBuilder('正常婚配', '先选正常女性与正常男性结婚。')
          .when('cross', 0.0))
      .step(StepBuilder('看子代患病情况', '查看子代中患病儿子的比例。')
          .atMost('son', 0.0))
      .step(StepBuilder('换成携带者母亲', '把杂交组合改为携带者女性与正常男性。')
          .when('cross', 1.0))
      .step(StepBuilder('统计患病比例', '查看子代中患病儿子的比例。')
          .atLeast('son', 50.0))
      .question(QuestionBuilder('伴 X 隐性遗传中患者男性多于女性，原因是', QuestionType.singleChoice)
          .choice(['男性只有一条 X 染色体', '女性两条 X 都会被表达', '男性 X 染色体更短', '与性别无关'], [0],
              why: '男性只有一条 X 染色体，只要带有致病基因就会患病。')
          .knowledge('伴性遗传'))
      .question(QuestionBuilder('携带者女性与正常男性婚配，子女中可能患病的部分是', QuestionType.singleChoice)
          .choice(['女儿', '儿子', '女儿和儿子都可能', '都不会患病'], [1],
              why: '携带者母亲的 X 染色体上带有致病基因，传给儿子的概率是 50%。')
          .knowledge('伴性遗传'))
      .question(QuestionBuilder('伴 X 隐性遗传会出现交叉遗传现象。', QuestionType.trueFalse)
          .judge(true, why: '患病女性的父亲和儿子往往都患病，表现为交叉遗传。')
          .level(2)
          .knowledge('伴性遗传'))
      .build(),

  // ───────────────────────── 生物：生物多样性 ─────────────────────────
  ExperimentBuilder(
    id: 'bio-biodiversity',
    title: '调查生物的多样性',
    subtitle: '用样方法估算物种丰富度',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会用样方法调查物种丰富度')
      .goal('理解生物多样性的三个层次')
      .apparatus('样方框')
      .apparatus('记录板')
      .apparatus('放大镜')
      .apparatus('卷尺')
      .model(BiodiversityModel.new)
      .step(StepBuilder('设置样方', '把调查面积设为 1000 m²，记录到 20 个物种。')
          .when('area', 1000.0)
          .when('species', 20.0))
      .step(StepBuilder('计算物种密度', '算出单位面积的物种数。')
          .atLeast('density', 20.0))
      .step(StepBuilder('扩大调查面积', '把面积扩大到 5000 m²，比较结果。')
          .when('area', 5000.0))
      .step(StepBuilder('增加物种数', '把记录到的物种数改为 60，再算一次。')
          .when('species', 60.0))
      .question(QuestionBuilder('用样方法调查植物种群密度时，样方大小要', QuestionType.singleChoice)
          .choice(['越大越准确', '越小越准确', '根据调查对象确定', '随机取任意大小'], [2],
              why: '样方大小要视调查对象而定，取样要随机。')
          .knowledge('种群密度调查'))
      .question(QuestionBuilder('生物多样性不包括下列哪一项', QuestionType.singleChoice)
          .choice(['基因多样性', '物种多样性', '生态系统多样性', '气候多样性'], [3],
              why: '生物多样性包括基因、物种和生态系统三个层次。')
          .knowledge('生物多样性'))
      .question(QuestionBuilder('在 1000 m² 内记录到 20 个物种，每 1000 m² 的物种数是 20 种。', QuestionType.trueFalse)
          .judge(true, why: '物种密度 = 物种数 ÷ 面积，换算成每 1000 m² 正好是 20 种。')
          .knowledge('种群密度调查'))
      .build(),

  // ───────────────────────── 科技：热敏电阻 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-thermistor',
    title: '用热敏电阻做温度报警器',
    subtitle: '温度变化怎样变成电信号',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解热敏电阻的阻值随温度变化的规律')
      .goal('能用传感器设计简单报警装置')
      .apparatus('NTC 热敏电阻')
      .apparatus('万用表')
      .apparatus('恒温水浴')
      .apparatus('蜂鸣器')
      .model(ThermistorModel.new)
      .step(StepBuilder('室温测量', '把温度设为 25 °C，测量阻值。')
          .when('temp', 25.0))
      .step(StepBuilder('记录阻值', '读出此时热敏电阻的阻值。')
          .atLeast('resistance', 9000.0))
      .step(StepBuilder('升高温度', '把温度升到 75 °C，再测一次。')
          .when('temp', 75.0))
      .step(StepBuilder('比较阻值', '比较两次测量的阻值差别。')
          .atMost('resistance', 6000.0))
      .question(QuestionBuilder('NTC 热敏电阻的阻值随温度升高而', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增后减'], [1],
              why: 'NTC 是负温度系数热敏电阻，温度越高阻值越小。')
          .knowledge('传感器'))
      .question(QuestionBuilder('温度由 25 °C 升高到 75 °C 时，NTC 热敏电阻阻值大约', QuestionType.singleChoice)
          .choice(['增大到原来的 2 倍', '减小到原来的一半', '保持不变', '变为零'], [1],
              why: '本模型中阻值由 10000 Ω 降到 5000 Ω，正好减半。')
          .knowledge('传感器'))
      .question(QuestionBuilder('热敏电阻可以直接用来测量温度。', QuestionType.trueFalse)
          .judge(true, why: '把阻值变化换算成温度变化，就能用热敏电阻测量温度。')
          .knowledge('传感器'))
      .build(),

  // ───────────────────────── 科技：光敏电阻 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-photoresistor',
    title: '光敏电阻与自动感应灯',
    subtitle: '天黑了灯怎么自己亮',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('理解光敏电阻的阻值与光照强度的关系')
      .goal('能设计简单的光控电路')
      .apparatus('光敏电阻')
      .apparatus('万用表')
      .apparatus('LED 与电池')
      .apparatus('遮光纸')
      .model(PhotoresistorModel.new)
      .step(StepBuilder('弱光条件', '把光照强度设为 20%。')
          .when('light', 0.2))
      .step(StepBuilder('记录阻值', '读出弱光下的阻值。')
          .atLeast('resistance', 15000.0))
      .step(StepBuilder('增强光照', '把光照强度提高到 90%。')
          .when('light', 0.9))
      .step(StepBuilder('比较阻值', '比较强光下的阻值。')
          .atMost('resistance', 5000.0))
      .question(QuestionBuilder('光敏电阻的阻值随光照强度增大而', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增后减'], [1],
              why: '光照越强，光敏电阻阻值越小。')
          .knowledge('传感器'))
      .question(QuestionBuilder('夜晚路灯自动亮起的光控电路中，光敏电阻应该', QuestionType.singleChoice)
          .choice(['与灯泡串联', '与灯泡并联', '接在控制电路中', '不需要接入电路'], [2],
              why: '光敏电阻应接在控制电路中，用光照变化来控制继电器。')
          .level(2)
          .knowledge('传感器'))
      .question(QuestionBuilder('光敏电阻和热敏电阻都属于传感器元件。', QuestionType.trueFalse)
          .judge(true, why: '它们分别把光照强度和温度的变化转化为电阻的变化。')
          .knowledge('传感器'))
      .build(),

  // ───────────────────────── 科技：PWM 调速 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-pwm',
    title: 'PWM 占空比调速',
    subtitle: '为什么改变占空比能改变转速',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解 PWM 脉冲宽度调制的原理')
      .goal('会用占空比解释电机调速')
      .apparatus('Arduino 控制板')
      .apparatus('直流电机')
      .apparatus('示波器')
      .apparatus('转速计')
      .model(PwmModel.new)
      .step(StepBuilder('设置占空比', '把占空比设为 30%。')
          .when('duty', 30.0))
      .step(StepBuilder('观察波形与转速', '观察脉冲波形并记录电机转速。')
          .atLeast('speed', 50.0))
      .step(StepBuilder('提高占空比', '把占空比提高到 80%。')
          .when('duty', 80.0))
      .step(StepBuilder('比较转速', '比较两个占空比对应的转速。')
          .atLeast('speed', 200.0))
      .question(QuestionBuilder('PWM 调速的实质是', QuestionType.singleChoice)
          .choice(['改变电源电压', '改变高电平占空比，改变平均电压', '改变电机匝数', '改变电流方向'], [1],
              why: 'PWM 通过改变单位时间内高电平的时间比例来改变平均电压。')
          .knowledge('控制技术'))
      .question(QuestionBuilder('占空比从 30% 提高到 80%，电机转速', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增后减'], [0],
              why: '平均电压升高，电机转速随之升高。')
          .knowledge('控制技术'))
      .question(QuestionBuilder('PWM 调速过程中加在电机上的电压是连续变化的。', QuestionType.trueFalse)
          .judge(false, why: '输出的是高低电平脉冲，只有平均值连续变化。')
          .level(2)
          .knowledge('控制技术'))
      .build(),

  // ───────────────────────── 科技：逻辑电路 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-logic',
    title: '逻辑电路与自动控制',
    subtitle: '与门、或门和非门',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('掌握与门、或门和非门的逻辑关系')
      .goal('能用逻辑电路设计简单控制系统')
      .apparatus('逻辑门电路板')
      .apparatus('LED 灯')
      .apparatus('开关')
      .apparatus('蜂鸣器')
      .model(LogicGateModel.new)
      .step(StepBuilder('选择与门', '把逻辑门切换为与门。')
          .when('gate', 0.0))
      .step(StepBuilder('输入全 1', '把输入 A 和 B 都设为 1，观察输出。')
          .when('a', 1.0)
          .when('b', 1.0)
          .when('output', 1.0))
      .step(StepBuilder('切换或门', '把逻辑门切换为或门。')
          .when('gate', 1.0))
      .step(StepBuilder('验证输出', '任一输入为 1 时或门的输出为 1。')
          .atLeast('output', 1.0))
      .question(QuestionBuilder('与门的逻辑关系是', QuestionType.singleChoice)
          .choice(['有 0 出 0，全 1 出 1', '有 1 出 1，全 0 出 0', '输入与输出相反', '输入输出无关'], [0],
              why: '与门相当于串联开关，全部满足条件才输出 1。')
          .knowledge('逻辑电路'))
      .question(QuestionBuilder('或门的输入 A=0、B=1 时，输出为', QuestionType.singleChoice)
          .choice(['0', '1', '不确定', '同时输出 0 和 1'], [1],
              why: '或门有 1 出 1。')
          .knowledge('逻辑电路'))
      .question(QuestionBuilder('非门的输出总是与输入相同。', QuestionType.trueFalse)
          .judge(false, why: '非门的作用是取反，输入与输出相反。')
          .knowledge('逻辑电路'))
      .build(),
];
