import '../domain/models.dart';
import '../engine/models/electricity_extra.dart';
import '../engine/models/mechanics_extra.dart';
import '../engine/models/optics_extra.dart';
import '../engine/models/tech_extra.dart';
import 'builders.dart';

/// 初中与科技模块的实验目录（第一批扩充）
final List<Experiment> juniorExperiments = [
  // ───────────────────────── 初中物理：液体压强 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-pressure',
    title: '探究液体压强的特点',
    subtitle: 'p = ρgh 与压强随深度的变化',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('理解液体压强公式 p = ρgh')
      .goal('探究压强与深度、密度的关系')
      .goal('比较液体内部各个方向的压强')
      .apparatus('透明塑料桶')
      .apparatus('水')
      .apparatus('压强传感器')
      .apparatus('刻度尺')
      .model(PressureModel.new)
      .step(StepBuilder('设定水的高度', '把深度 h 设为 0.50 m，密度设为水的 1000 kg/m3。')
          .when('depth', 0.5)
          .when('density', 1000.0))
      .step(StepBuilder('读取压强', '观察压强计读数，记录此时液体压强。')
          .atLeast('pressure', 1000.0))
      .step(StepBuilder('改变深度', '把深度增加到 1.00 m，比较压强变化。')
          .when('depth', 1.0))
      .step(StepBuilder('改变液体', '把密度改为 13600 kg/m3（汞），观察压强变化。')
          .when('density', 13600.0))
      .question(QuestionBuilder('液体内部压强随深度的变化规律是', QuestionType.singleChoice)
          .choice(['不变', '随深度线性增大', '随深度平方增大', '随深度减小'], [1],
              why: '由 p = ρgh 可知，在密度一定时压强与深度成正比。')
          .knowledge('液体压强'))
      .question(QuestionBuilder('深度 0.5 m 处的水产生的压强约为', QuestionType.numeric)
          .numeric('4900', tol: 0.05, why: 'p = ρgh = 1000 × 9.8 × 0.5 = 4900 Pa。')
          .knowledge('液体压强'))
      .question(QuestionBuilder('液体内部向各个方向的压强都相等。', QuestionType.trueFalse)
          .judge(true, why: '这是液体内部压强的重要特点，静止液体中同一深度各个方向压强相等。')
          .knowledge('液体压强'))
      .question(QuestionBuilder('把水的密度换成汞，在相同深度处压强会变小。', QuestionType.trueFalse)
          .judge(false, why: '汞的密度比水大得多，同深度处压强更大。')
          .level(2)
          .knowledge('液体压强'))
      .build(),

  // ───────────────────────── 初中物理：滑动摩擦力 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-friction',
    title: '探究滑动摩擦力的大小',
    subtitle: 'f = μN 与压力、粗糙程度的关系',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(35)
      .goal('测量滑动摩擦力的大小')
      .goal('探究摩擦力与压力的关系')
      .apparatus('长木板')
      .apparatus('木块')
      .apparatus('弹簧测力计')
      .apparatus('砝码')
      .model(FrictionModel.new)
      .step(StepBuilder('设置压力', '把压力设为 20 N，动摩擦因数设为 0.25。')
          .when('normal', 20.0)
          .when('mu', 0.25))
      .step(StepBuilder('水平拉动木块', '点击「水平拉动木块」，读出测力计示数。')
          .atLeast('friction', 1.0))
      .step(StepBuilder('增大压力', '把压力改为 40 N，比较摩擦力变化。')
          .when('normal', 40.0))
      .step(StepBuilder('改变粗糙程度', '把动摩擦因数改为 0.50，观察摩擦力变化。')
          .when('mu', 0.5))
      .question(QuestionBuilder('滑动摩擦力的大小与压力', QuestionType.singleChoice)
          .choice(['成正比', '成反比', '无关', '与压力平方成正比'], [0],
              why: '由 f = μN 可知，在接触面粗糙程度不变时摩擦力与压力成正比。')
          .knowledge('滑动摩擦力'))
      .question(QuestionBuilder('压力 40 N、动摩擦因数 0.5 时，滑动摩擦力为', QuestionType.numeric)
          .numeric('20', tol: 0.05, why: 'f = μN = 0.5 × 40 = 20 N。')
          .knowledge('滑动摩擦力'))
      .question(QuestionBuilder('木块在水平面上做匀速直线运动时，拉力大小等于滑动摩擦力。', QuestionType.trueFalse)
          .judge(true, why: '匀速直线运动处于平衡状态，水平方向合力为零，拉力与摩擦力是一对平衡力。')
          .knowledge('二力平衡'))
      .build(),

  // ───────────────────────── 初中物理：斜面与机械效率 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-incline',
    title: '斜面与机械效率',
    subtitle: '省力与做功多少的关系',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(40)
      .goal('理解功和机械效率的含义')
      .goal('探究斜面倾角对机械效率的影响')
      .apparatus('斜面')
      .apparatus('小车')
      .apparatus('弹簧测力计')
      .apparatus('刻度尺')
      .model(InclineModel.new)
      .step(StepBuilder('设定参数', '把物重设为 20 N，斜面高设为 0.60 m。')
          .when('useful', 12.0))
      .step(StepBuilder('读取拉力', '观察沿斜面向上拉动的力，记录读数。')
          .atLeast('pull', 1.0))
      .step(StepBuilder('减小摩擦', '把动摩擦因数改为 0，比较拉力变化。')
          .when('mu', 0.0))
      .step(StepBuilder('增加斜面长度', '把斜面长度改到 2.00 m 以上，观察拉力变化。')
          .atMost('pull', 9.0))
      .question(QuestionBuilder('关于斜面的机械效率，下列说法正确的是', QuestionType.singleChoice)
          .choice(['斜面越陡，机械效率越高', '斜面越光滑，机械效率越高', '斜面越长，机械效率越高', '机械效率可以达到 100%'], [1],
              why: '摩擦是额外功的主要来源，斜面越光滑额外功越少，机械效率越高；但有用功与总功之比总小于 1。')
          .level(2)
          .knowledge('机械效率'))
      .question(QuestionBuilder('使用斜面可以省力，但不能省', QuestionType.singleChoice)
          .choice(['功', '距离', '时间', '力'], [0],
              why: '任何机械都不能省功，斜面省力必然要多移动距离。')
          .knowledge('功'))
      .question(QuestionBuilder('滑磨摩擦越大，机械效率越低。', QuestionType.trueFalse)
          .judge(true, why: '额外功增大使总功变大，而有用功不变，机械效率随之降低。')
          .knowledge('机械效率'))
      .build(),

  // ───────────────────────── 初中物理：光的反射 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-reflection',
    title: '探究光的反射规律',
    subtitle: '反射角等于入射角',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('掌握光的反射定律')
      .goal('理解镜面反射与漫反射')
      .apparatus('激光笔')
      .apparatus('平面镜')
      .apparatus('光屏')
      .apparatus('量角器')
      .model(ReflectionModel.new)
      .step(StepBuilder('让光垂直入射', '把入射角设为 0°，观察反射光线。')
          .when('incident', 0.0))
      .step(StepBuilder('斜射入射', '把入射角设为 40°，量出反射角。')
          .when('incident', 40.0))
      .step(StepBuilder('转动镜面', '把镜面转角设为 30°，观察反射光线随之改变。')
          .when('mirror', 30.0))
      .question(QuestionBuilder('光的反射定律中，反射角与入射角的关系是', QuestionType.singleChoice)
          .choice(['反射角大于入射角', '反射角等于入射角', '反射角小于入射角', '没有固定关系'], [1],
              why: '反射角等于入射角，这是光反射的基本规律。')
          .knowledge('光的反射'))
      .question(QuestionBuilder('入射光线、反射光线与法线三者', QuestionType.singleChoice)
          .choice(['不一定在同一平面内', '一定在同一平面内', '互相垂直', '可以平行'], [1],
              why: '反射光线、入射光线和法线在同一平面内，反射光线与入射光线关于法线对称。')
          .knowledge('光的反射'))
      .question(QuestionBuilder('我们能看见本身不发光的黑板，是因为发生了漫反射。', QuestionType.trueFalse)
          .judge(true, why: '黑板表面粗糙，光射到上面发生漫反射，进入了各个方向的眼睛。')
          .knowledge('漫反射'))
      .build(),

  // ───────────────────────── 初中物理：平面镜成像 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-mirror',
    title: '探究平面镜成像的特点',
    subtitle: '像与物关于镜面对称',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('掌握平面镜成像的三个特点')
      .goal('会用光屏验证虚像')
      .apparatus('平面镜')
      .apparatus('蜡烛')
      .apparatus('光屏')
      .apparatus('刻度尺')
      .model(MirrorModel.new)
      .step(StepBuilder('放置物体', '把物到镜面的距离设为 30 cm。')
          .when('u', 30.0))
      .step(StepBuilder('记录像的位置', '把距离改为 50 cm，读出像到镜面的距离。')
          .when('imageDist', 50.0))
      .step(StepBuilder('改变距离', '把距离改为 70 cm，观察像的位置是否随之改变。')
          .when('imageDist', 70.0))
      .question(QuestionBuilder('平面镜所成的像是', QuestionType.singleChoice)
          .choice(['倒立缩小的实像', '正立等大的虚像', '正立放大的虚像', '倒立放大的实像'], [1],
              why: '平面镜成像成正立、等大的虚像，像与物关于镜面对称。')
          .knowledge('平面镜成像'))
      .question(QuestionBuilder('光屏能否承接平面镜所成的像', QuestionType.singleChoice)
          .choice(['能', '不能', '有时能', '取决于光源'], [1],
              why: '平面镜成的是虚像，光线并没有真正会聚到像的位置，所以光屏接不到。')
          .knowledge('虚像'))
      .question(QuestionBuilder('物体远离平面镜时，像的大小不变。', QuestionType.trueFalse)
          .judge(true, why: '平面镜成像时像与物大小始终相等，只是不随距离改变。')
          .knowledge('平面镜成像'))
      .build(),

  // ───────────────────────── 初中物理：光的色散 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-dispersion',
    title: '观察光的色散',
    subtitle: '白光由七种色光组成',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-light',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('知道白光是复色光')
      .goal('理解三棱镜对不同色光偏折程度不同')
      .apparatus('三棱镜')
      .apparatus('白纸')
      .apparatus('手电筒')
      .model(DispersionModel.new)
      .step(StepBuilder('让白光通过三棱镜', '把入射角设为 50°，观察彩色光带。')
          .when('angle', 50.0))
      .step(StepBuilder('数一数色光', '把入射角改成 65°，数出光带中包含几种颜色。')
          .when('angle', 65.0)
          .when('colors', 7.0))
      .question(QuestionBuilder('白光通过三棱镜后被分解成', QuestionType.singleChoice)
          .choice(['两种色光', '三种色光', '七种色光', '十种色光'], [2],
              why: '白光由红、橙、黄、绿、蓝、靛、紫七种色光组成，通过三棱镜后被分解。')
          .knowledge('光的色散'))
      .question(QuestionBuilder('在三棱镜中偏折程度最大的是', QuestionType.singleChoice)
          .choice(['红光', '黄光', '绿光', '紫光'], [3],
              why: '紫光波长最短，折射率最大，偏折程度最大；红光偏折最小。')
          .level(2)
          .knowledge('光的色散'))
      .question(QuestionBuilder('红、绿、蓝三种色光混合可以合成白光。', QuestionType.trueFalse)
          .judge(true, why: '三原色光等强度混合可以复合成白光。')
          .knowledge('三原色'))
      .build(),

  // ───────────────────────── 初中物理：滑动变阻器 ─────────────────────────
  ExperimentBuilder(
    id: 'phy-rheostat',
    title: '滑动变阻器的使用',
    subtitle: '通过改变接入电阻调节电流',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('掌握滑动变阻器的连接方法')
      .goal('理解它改变电路电流的原理')
      .apparatus('滑动变阻器')
      .apparatus('电池组')
      .apparatus('电流表')
      .apparatus('小灯泡')
      .model(RheostatModel.new)
      .step(StepBuilder('设置电路', '把电源电压设为 6 V，定值电阻设为 20 Ω，接入电阻设为 10 Ω。')
          .when('resistance', 30.0))
      .step(StepBuilder('移动滑片', '把接入电阻设为 20 Ω，观察电流变小。')
          .when('r', 20.0))
      .step(StepBuilder('减小接入电阻', '把接入电阻改为 5 Ω，观察电流变大。')
          .when('r', 5.0))
      .question(QuestionBuilder('滑动变阻器通过改变什么来改变电路中的电流', QuestionType.singleChoice)
          .choice(['接入电路的电阻丝长度', '电源电压', '电流表量程', '导线粗细'], [0],
              why: '滑片移动改变了接入电路中电阻丝的长度，从而改变总电阻和电流。')
          .knowledge('滑动变阻器'))
      .question(QuestionBuilder('定值电阻 20 Ω、接入电阻 10 Ω、电压 6 V 时，电路中的电流是', QuestionType.numeric)
          .numeric('0.2', tol: 0.05, why: 'I = U/(R0+R) = 6/30 = 0.2 A。')
          .knowledge('欧姆定律'))
      .question(QuestionBuilder('滑动变阻器接入电路时，必须接「一上一下」两个接线柱。', QuestionType.trueFalse)
          .judge(true, why: '「一上一下」才能把滑片与电阻丝的一段接入电路；若接「上下」则电阻恒为 0。')
          .knowledge('滑动变阻器'))
      .build(),

  // ───────────────────────── 科技：结构稳定性 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-truss',
    title: '三角形桁架的稳定性',
    subtitle: '为什么工程中爱用三角形结构',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解三角形具有稳定性')
      .goal('为生活场景选择合适的结构形式')
      .apparatus('木条')
      .apparatus('钉子')
      .apparatus('橡皮筋')
      .apparatus('砝码')
      .model(TrussModel.new)
      .step(StepBuilder('搭建三角形桁架', '把结构切换为三角形桁架。')
          .when('shape', 0.0))
      .step(StepBuilder('施加荷载', '点击「施加荷载」，观察结构是否变形。')
          .whenText('conclusion', (t) => t.contains('稳定')))
      .step(StepBuilder('搭建四边形框架', '把结构切换为四边形框架，再施加荷载。')
          .when('shape', 1.0))
      .question(QuestionBuilder('三角形具有稳定性，这一性质在生活中的应用不包括', QuestionType.singleChoice)
          .choice(['自行车三角架', '屋顶桁架', '方形相框', '桥梁支架'], [2],
              why: '方形相框容易变形，需要加斜撑加固；自行车架、屋顶与桥梁支架都利用了三角形的稳定性。')
          .knowledge('结构稳定性'))
      .question(QuestionBuilder('四边形容易变形的原因是可以', QuestionType.singleChoice)
          .choice(['分割成三角形', '加一根斜撑', '减小材料', '增加重力'], [1],
              why: '四边形不具有稳定性，容易变形，加斜撑可以把它分割成三角形。')
          .knowledge('结构稳定性'))
      .build(),

  // ───────────────────────── 科技：齿轮传动 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-gear',
    title: '齿轮传动的传动比',
    subtitle: '转速与转矩之间的取舍',
    subject: Subject.technology,
    stage: GradeStage.junior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.analyze,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解齿轮传动的传动比')
      .goal('学会根据任务选择齿轮组合')
      .apparatus('主动齿轮')
      .apparatus('从动齿轮')
      .apparatus('电动机')
      .apparatus('转速表')
      .model(GearModel.new)
      .step(StepBuilder('设置齿轮', '把主动轮设为 20 齿，从动轮设为 40 齿。')
          .when('ratio', 2.0))
      .step(StepBuilder('读取转速', '主动轮转速 120 r/min，观察从动轮转速。')
          .atLeast('speed', 1.0))
      .step(StepBuilder('改变齿数比', '把从动轮改为 20 齿，观察传动比变化。')
          .when('ratio', 1.0))
      .question(QuestionBuilder('主动轮 20 齿、从动轮 40 齿时，从动轮的转速是主动轮的', QuestionType.singleChoice)
          .choice(['2 倍', '1/2', '相等', '4 倍'], [1],
              why: '传动比 i = n1/n2 = z2/z1 = 40/20 = 2，说明 n2 = n1/2。')
          .knowledge('齿轮传动'))
      .question(QuestionBuilder('齿轮减速时，从动轮的输出转矩', QuestionType.singleChoice)
          .choice(['变小', '变大', '不变', '变为零'], [1],
              why: '理想情况下转矩与转速成反比，减速的同时输出转矩变大。')
          .knowledge('齿轮传动'))
      .build(),

  // ───────────────────────── 科技：光控台灯 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-light-control',
    title: '光敏电阻自动调光台灯',
    subtitle: '用闭环控制让桌面照度保持恒定',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('理解开环控制与闭环控制的区别')
      .goal('设计恒定照度的自动调光方案')
      .apparatus('光敏电阻')
      .apparatus('Arduino 控制板')
      .apparatus('LED 灯板')
      .apparatus('照度传感器')
      .model(LightControlModel.new)
      .step(StepBuilder('模拟夜晚', '把环境光照设为 0.20，设定照度设为 0.60。')
          .when('ambient', 0.2)
          .when('target', 0.6))
      .step(StepBuilder('打开台灯', '点击「打开台灯」，观察灯功率自动升高。')
          .atLeast('lamp', 0.3))
      .step(StepBuilder('模拟白天', '把环境光升到 0.70，观察台灯功率自动降低。')
          .when('ambient', 0.7))
      .question(QuestionBuilder('光控台灯中，光敏电阻的作用是', QuestionType.singleChoice)
          .choice(['执行机构', '检测与反馈', '提供电源', '显示读数'], [1],
              why: '光敏电阻检测环境光强弱并把信号反馈给控制器，属于反馈环节。')
          .knowledge('闭环控制'))
      .question(QuestionBuilder('如果把光敏电阻去掉，台灯就只能按固定亮度工作，这属于', QuestionType.singleChoice)
          .choice(['闭环控制', '开环控制', '自动控制', '手动控制'], [1],
              why: '没有检测与反馈环节，无法根据实际输出修正输入，就是开环控制。')
          .knowledge('开环与闭环'))
      .question(QuestionBuilder('闭环控制系统的输出会随着输入的变化而自动调整。', QuestionType.trueFalse)
          .judge(true, why: '闭环控制通过反馈不断比较输出与目标并修正，因此能自动适应变化。')
          .knowledge('闭环控制'))
      .build(),

  // ───────────────────────── 科技：红外避障 ─────────────────────────
  ExperimentBuilder(
    id: 'tech-infrared',
    title: '红外避障传感器',
    subtitle: '机器人如何察觉障碍物',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.design,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('了解红外传感器的工作原理')
      .goal('比较红外与超声波传感器的特点')
      .apparatus('红外传感器')
      .apparatus('Arduino 控制板')
      .apparatus('小车')
      .apparatus('蜂鸣器')
      .model(InfraredModel.new)
      .step(StepBuilder('设置探测距离', '把红外探测距离设为 30 cm。')
          .when('distance', 30.0))
      .step(StepBuilder('放置障碍物', '点击「放置障碍物」，观察小车反应。')
          .whenText('conclusion', (t) => t.contains('障碍物')))
      .step(StepBuilder('缩小探测距离', '把探测距离改为 15 cm，再放置障碍物。')
          .when('distance', 15.0))
      .question(QuestionBuilder('与超声波相比，红外传感器的一个特点是', QuestionType.singleChoice)
          .choice(['可以穿透障碍物', '不能穿透障碍物', '可以测量液体内部', '不需要电源'], [1],
              why: '红外线不能穿透不透明物体，恰好可以用来检测障碍物。')
          .knowledge('红外传感器'))
      .question(QuestionBuilder('超声波传感器利用回波时间测距，红外传感器主要依靠', QuestionType.singleChoice)
          .choice(['回波时间', '反射红外线的强度', '声音大小', '温度变化'], [1],
              why: '红外传感器通过检测反射回来的红外光强弱来判断距离和障碍。')
          .knowledge('红外传感器'))
      .build(),
];
