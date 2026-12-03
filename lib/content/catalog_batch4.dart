import '../engine/models/batch4_chem_bio.dart';
import '../engine/models/batch4_physics.dart';
import '../domain/models.dart';
import 'builders.dart';

/// 第四批扩充：物理 9 个、化学 5 个、生物与科技 6 个，共 20 个实验
final List<Experiment> batch4Experiments = [
  // ───────────── 光的偏振 ─────────────
  ExperimentBuilder(
    id: 'phy-polarization',
    title: '光的偏振现象',
    subtitle: '两片偏振片夹角与透射光强',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-optics',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道偏振光与自然光的区别')
      .goal('会用马吕斯定律分析透射光强')
      .apparatus('偏振片（两片）')
      .apparatus('光源')
      .apparatus('光强计')
      .model(PolarizationModel.new)
      .step(StepBuilder('调节夹角', '把两片偏振片的夹角设为 0°，观察透射光最强。')
          .when('angle', 0.0))
      .step(StepBuilder('改变夹角', '把夹角改为 60°，观察透射光强的变化。')
          .when('angle', 60.0)
          .atMost('transmitted', 30.0))
      .step(StepBuilder('垂直放置', '把夹角设为 90°，观察现象。')
          .when('angle', 90.0)
          .atMost('transmitted', 1.0))
      .question(QuestionBuilder('自然光通过偏振片后成为', QuestionType.singleChoice)
          .choice(['偏振光', '自然光', '红外线', '紫外线'], [0],
              why: '偏振片只让沿某一特定方向振动的光通过，出来的就是偏振光。')
          .knowledge('光的偏振'))
      .question(QuestionBuilder('两片偏振片夹角增大时，透射光强', QuestionType.singleChoice)
          .choice(['变小', '变大', '不变', '先变大后变小'], [0],
              why: '由马吕斯定律 I = I0cos²θ 可知，夹角越大透射光越弱。')
          .knowledge('光的偏振'))
      .question(QuestionBuilder('入射光强 100 lx，夹角 60° 时透射光强为 25 lx。', QuestionType.trueFalse)
          .judge(true, why: 'I = 100 × cos²60° = 100 × 0.25 = 25 lx。')
          .knowledge('光的偏振'))
      .question(QuestionBuilder('入射光强 200 lx，夹角 60° 时透射光强为', QuestionType.numeric)
          .numeric('50', tol: 0.05, why: 'I = 200 × cos²60° = 50 lx。')
          .level(2)
          .knowledge('光的偏振'))
      .build(),

  // ───────────── 电磁感应 ─────────────
  ExperimentBuilder(
    id: 'phy-induction-coil',
    title: '电磁感应与感应电流',
    subtitle: '线圈运动产生感应电动势',
    subject: Subject.physics,
    stage: GradeStage.senior,
    moduleId: 'phy-senior-elec',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道产生感应电流的条件')
      .goal('理解 E = NBLv 与线圈匝数、速度的关系')
      .apparatus('蹄形磁铁')
      .apparatus('线圈')
      .apparatus('电流计')
      .model(InductionCoilModel.new)
      .step(StepBuilder('设置线圈', '线圈匝数设为 20 匝，速度设为 2 m/s。')
          .when('turns', 20.0)
          .when('speed', 2.0))
      .step(StepBuilder('提高速度', '把速度提高到 8 m/s，观察电流表示数。')
          .when('speed', 8.0)
          .atLeast('current', 0.6))
      .step(StepBuilder('增加匝数', '把匝数改为 40 匝，观察电流表示数的变化。')
          .when('turns', 40.0)
          .atLeast('current', 1.2))
      .question(QuestionBuilder('产生感应电流的条件是', QuestionType.singleChoice)
          .choice(['闭合电路的一部分导体做切割磁感线运动', '导体静止在磁场中', '电路断开', '磁铁静止不动'], [0],
              why: '只有闭合电路的一部分导体切割磁感线时才会产生感应电流。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('线圈匝数加倍而其他条件不变，感应电动势', QuestionType.singleChoice)
          .choice(['加倍', '减半', '不变', '变为四倍'], [0],
              why: '由 E = NBLv 可知，感应电动势与匝数成正比。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('速度提高到原来的 4 倍，感应电流也提高到原来的 4 倍。', QuestionType.trueFalse)
          .judge(true, why: 'E = NBLv 与 v 成正比，电阻不变时电流与电动势成正比。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('20 匝线圈以 4 m/s 匀速切割磁感线，电动势为 1.6 V，则电流为', QuestionType.numeric)
          .numeric('0.8', tol: 0.05, why: 'I = E/R = 1.6/2 = 0.8 A。')
          .level(2)
          .knowledge('电磁感应'))
      .build(),

  // ───────────── 热传递方式 ─────────────
  ExperimentBuilder(
    id: 'phy-heat-way',
    title: '热传递的三种方式',
    subtitle: '传导、对流与辐射的比较',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('区分热传导、热对流和热辐射')
      .goal('知道热辐射不需要介质')
      .apparatus('铁棒')
      .apparatus('烧杯')
      .apparatus('酒精灯')
      .model(HeatWayModel.new)
      .step(StepBuilder('观察传导', '选择热传导，温度差设为 40 °C。')
          .when('way', 0.0)
          .when('deltaT', 40.0))
      .step(StepBuilder('观察对流', '切换到热对流，比较两者的热量。')
          .when('way', 1.0)
          .atMost('heat', 18.0))
      .step(StepBuilder('观察辐射', '切换到热辐射，观察传递的热量。')
          .when('way', 2.0)
          .atMost('heat', 15.0))
      .question(QuestionBuilder('热传导的特点是', QuestionType.singleChoice)
          .choice(['需要相互接触，靠物质内部传热', '靠液体流动传热', '不需要介质', '只在真空中进行'], [0],
              why: '热传导必须靠接触，靠物质内部分子的无规则运动传递热量。')
          .knowledge('热传递'))
      .question(QuestionBuilder('太阳的热量传到地球，主要通过', QuestionType.singleChoice)
          .choice(['热辐射', '热传导', '热对流', '热蒸发'], [0],
              why: '太阳与地球之间是真空，只能靠热辐射传热。')
          .knowledge('热传递'))
      .question(QuestionBuilder('热对流必须要有能够流动的液体或气体才能发生。', QuestionType.trueFalse)
          .judge(true, why: '对流靠液体或气体的循环流动传热，固体中不能发生对流。')
          .knowledge('热传递'))
      .question(QuestionBuilder('铁棒一端放在热水中，另一端也会变热，这属于', QuestionType.singleChoice)
          .choice(['热传导', '热对流', '热辐射', '蒸发'], [0],
              why: '固体铁靠内部传导热量，属于热传导。')
          .knowledge('热传递'))
      .build(),

  // ───────────── 沸点与气压 ─────────────
  ExperimentBuilder(
    id: 'phy-boiling',
    title: '水的沸点与气压',
    subtitle: '高原上水为什么不到 100 °C 就沸腾',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道液体沸点随气压变化')
      .goal('理解高原水沸点低于 100 °C 的原因')
      .apparatus('烧杯')
      .apparatus('温度计')
      .apparatus('气压计')
      .model(BoilingModel.new)
      .step(StepBuilder('标准气压', '把气压设为 101 kPa，读取沸点。')
          .when('pressure', 101.0))
      .step(StepBuilder('高原气压', '把气压降到 60 kPa，模拟高原环境。')
          .when('pressure', 60.0)
          .atMost('boilPoint', 90.0))
      .step(StepBuilder('高压锅', '把气压升到 120 kPa，观察沸点。')
          .when('pressure', 120.0)
          .atLeast('boilPoint', 100.0))
      .question(QuestionBuilder('水的沸点随大气压的升高而', QuestionType.singleChoice)
          .choice(['升高', '降低', '不变', '先升后降'], [0],
              why: '外界气压越大，液体内部要达到的沸点越高。')
          .knowledge('沸点与气压'))
      .question(QuestionBuilder('在西藏高原上烧水，水沸腾时的温度', QuestionType.singleChoice)
          .choice(['低于 100 °C', '等于 100 °C', '高于 100 °C', '等于 0 °C'], [0],
              why: '高原气压低，水的沸点低于 100 °C。')
          .knowledge('沸点与气压'))
      .question(QuestionBuilder('用高压锅煮饭熟得更快，是因为锅内气压增大后水的沸点升高。', QuestionType.trueFalse)
          .judge(true, why: '锅内密闭气压升高，水的沸点高于 100 °C，温度更高所以熟得快。')
          .knowledge('沸点与气压'))
      .question(QuestionBuilder('气压为 60 kPa 时水的沸点比 101 kPa 时低约', QuestionType.numeric)
          .numeric('12', tol: 0.12, why: '沸点随气压下降约 0.28 °C/kPa，降低 41 kPa 约降低 11.5 °C。')
          .level(2)
          .knowledge('沸点与气压'))
      .build(),

  // ───────────── 燃料热值 ─────────────
  ExperimentBuilder(
    id: 'phy-fuel-heat',
    title: '燃料的热值',
    subtitle: '相同质量的不同燃料放热多少',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-heat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解热值的物理意义')
      .goal('会用 Q = mq 计算放出的热量')
      .apparatus('酒精灯')
      .apparatus('烧杯')
      .apparatus('温度计')
      .model(FuelHeatModel.new)
      .step(StepBuilder('选择燃料', '选择天然气，燃料质量设为 10 g。')
          .when('fuel', 0.0)
          .when('mass', 10.0))
      .step(StepBuilder('换用酒精', '把燃料改为酒精，比较放出的热量。')
          .when('fuel', 1.0)
          .atMost('heat', 3.0e6))
      .step(StepBuilder('增加质量', '把酒精质量改为 40 g，观察放热变化。')
          .when('fuel', 1.0)
          .when('mass', 40.0)
          .atLeast('heat', 1.1e6))
      .question(QuestionBuilder('热值的物理意义是', QuestionType.singleChoice)
          .choice(['1 kg 某种燃料完全燃烧放出的热量', '燃料的总质量', '燃烧时的温度', '燃料燃烧的速率'], [0],
              why: '热值 q 是 1 kg 某种燃料完全燃烧时放出的热量，单位 J/kg。')
          .knowledge('热值'))
      .question(QuestionBuilder('质量和完全燃烧状况相同时，酒精灯和煤油灯发出热量不同，原因是', QuestionType.singleChoice)
          .choice(['燃料的热值不同', '燃料的质量不同', '燃料的种类相同', '点燃的时间不同'], [0],
              why: '燃烧放出的热量由质量和热值共同决定，质量相同时热值大的放热多。')
          .knowledge('热值'))
      .question(QuestionBuilder('完全燃烧 2 kg 热值为 3×10^7 J/kg 的燃料，放出的热量是 6×10^7 J。', QuestionType.trueFalse)
          .judge(true, why: 'Q = mq = 2 × 3×10^7 = 6×10^7 J。')
          .knowledge('热值'))
      .question(QuestionBuilder('完全燃烧 0.5 kg 热值为 3×10^7 J/kg 的燃料，放出热量为', QuestionType.numeric)
          .numeric('1.5e7', tol: 0.05, why: 'Q = mq = 0.5 × 3×10^7 = 1.5×10^7 J。')
          .level(2)
          .knowledge('热值'))
      .build(),

  // ───────────── 轮轴 ─────────────
  ExperimentBuilder(
    id: 'phy-wheel-axle',
    title: '轮轴与简单机械',
    subtitle: '轮越大越省力',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道轮轴是省力杠杆的变形')
      .goal('会用 FR = F′r 分析省力效果')
      .apparatus('轮轴')
      .apparatus('绳')
      .apparatus('钩码')
      .model(WheelAxleModel.new)
      .step(StepBuilder('初始状态', '轮半径 10 cm，轴半径 4 cm，动力 50 N。')
          .when('radius', 10.0)
          .when('loadRadius', 4.0)
          .when('force', 50.0))
      .step(StepBuilder('减小轴半径', '把轴半径改为 2 cm，观察能提升的重物。')
          .when('loadRadius', 2.0)
          .atLeast('load', 240.0))
      .step(StepBuilder('计算省力倍数', '比较两者的省力效果。')
          .atLeast('load', 240.0))
      .question(QuestionBuilder('轮轴省力的条件是', QuestionType.singleChoice)
          .choice(['轮半径大于轴半径', '轮半径小于轴半径', '两者相等', '与半径无关'], [0],
              why: '轮半径比轴半径大时是省力轮轴，反过来则是费力的。')
          .knowledge('简单机械'))
      .question(QuestionBuilder('轮半径 20 cm、轴半径 5 cm 时是', QuestionType.singleChoice)
          .choice(['省力轮轴', '费力轮轴', '不省力也不费力', '无法判断'], [0],
              why: '轮半径大于轴半径，属于省力轮轴。')
          .knowledge('简单机械'))
      .question(QuestionBuilder('使用轮轴时要多移动距离才能省力。', QuestionType.trueFalse)
          .judge(true, why: '任何省力机械都要多移动距离，这是功的原理决定的。')
          .knowledge('简单机械'))
      .question(QuestionBuilder('轮半径 12 cm、轴半径 3 cm，用 60 N 的力能提升', QuestionType.numeric)
          .numeric('240', tol: 0.03, why: 'F′ = FR/r = 60 × 12/3 = 240 N。')
          .level(2)
          .knowledge('简单机械'))
      .build(),

  // ───────────── 声音的特性 ─────────────
  ExperimentBuilder(
    id: 'phy-sound-property',
    title: '声音的三个特性',
    subtitle: '音调、响度与音色',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-sound',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('区分音调、响度和音色')
      .goal('知道音调由频率决定、响度由振幅决定')
      .apparatus('示波器')
      .apparatus('音叉')
      .apparatus('扬声器')
      .model(SoundPropertyModel.new)
      .step(StepBuilder('研究音调', '选择音调，把频率调到较大，观察波形变密。')
          .when('property', 0.0)
          .when('value', 80.0))
      .step(StepBuilder('研究响度', '选择响度，把振幅调到最大，观察波形变大。')
          .when('property', 1.0)
          .when('value', 90.0))
      .step(StepBuilder('研究音色', '选择音色，观察波形形状的差别。')
          .when('property', 2.0))
      .question(QuestionBuilder('音调的高低由', QuestionType.singleChoice)
          .choice(['频率', '振幅', '发声体的材料', '传播速度'], [0],
              why: '频率越高，振动越快，听起来音调越高。')
          .knowledge('声音的特性'))
      .question(QuestionBuilder('用不同乐器演奏同一首曲子，区别在于', QuestionType.singleChoice)
          .choice(['音色', '音调', '响度', '传播介质'], [0],
              why: '不同乐器的材料和结构不同，音色不同。')
          .knowledge('声音的特性'))
      .question(QuestionBuilder('响度由振幅决定，振幅越大响度越大。', QuestionType.trueFalse)
          .judge(true, why: '振幅越大，转换成的声能越多，人耳感觉到的响度越大。')
          .knowledge('声音的特性'))
      .question(QuestionBuilder('男低音和女高音在同一首歌中听起来不同，主要差别在', QuestionType.singleChoice)
          .choice(['音调', '响度', '音色', '频率和音色都不同'], [0],
              why: '男低音与女高音的音调不同，这是最明显的区别。')
          .knowledge('声音的特性'))
      .build(),

  // ───────────── 摩擦力 ─────────────
  ExperimentBuilder(
    id: 'phy-friction-factor',
    title: '滑动摩擦力的大小',
    subtitle: '压力、粗糙程度与接触面积',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道滑动摩擦力与压力和粗糙程度有关')
      .goal('知道摩擦力与接触面积无关')
      .apparatus('木块')
      .apparatus('弹簧测力计')
      .apparatus('砝码')
      .model(FrictionFactorModel.new)
      .step(StepBuilder('测定摩擦力', '压力 100 N，粗糙程度系数 0.4，读出摩擦力。')
          .when('pressure', 100.0)
          .when('roughness', 0.4)
          .atMost('friction', 45.0))
      .step(StepBuilder('增大压力', '把压力改为 300 N，观察摩擦力变化。')
          .when('pressure', 300.0)
          .atLeast('friction', 115.0))
      .step(StepBuilder('增大接触面积', '改变接触面积，摩擦力保持不变。')
          .when('factor', 2.0)
          .atMost('friction', 130.0))
      .question(QuestionBuilder('滑动摩擦力的大小与', QuestionType.singleChoice)
          .choice(['压力大小和接触面粗糙程度', '接触面积大小', '物体运动速度', '物体的形状'], [0],
              why: '滑动摩擦力只与压力大小和接触面粗糙程度有关。')
          .knowledge('摩擦力'))
      .question(QuestionBuilder('把物块从平放改成侧放，接触面积变大，滑动摩擦力', QuestionType.singleChoice)
          .choice(['不变', '变大', '变小', '先变大后变小'], [0],
              why: '滑动摩擦力与接触面积无关，所以摩擦力不变。')
          .knowledge('摩擦力'))
      .question(QuestionBuilder('压力增大到原来的 3 倍，接触面粗糙程度不变，摩擦力也增大到 3 倍。', QuestionType.trueFalse)
          .judge(true, why: '由 f = μF 可知，压力增大 3 倍摩擦力也增大 3 倍。')
          .knowledge('摩擦力'))
      .question(QuestionBuilder('压力 200 N、粗糙程度系数 0.3 时，滑动摩擦力为', QuestionType.numeric)
          .numeric('60', tol: 0.03, why: 'f = μF = 0.3 × 200 = 60 N。')
          .level(2)
          .knowledge('摩擦力'))
      .build(),

  // ───────────── 动能与势能 ─────────────
  ExperimentBuilder(
    id: 'phy-ke-pe',
    title: '动能与重力势能',
    subtitle: '动能和势能可以相互转化',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道动能与质量和速度的关系')
      .goal('知道重力势能与质量和高度的关系')
      .apparatus('斜面')
      .apparatus('小车')
      .apparatus('刻度尺')
      .model(KineticEnergyModel.new)
      .step(StepBuilder('静止释放', '质量 2 kg，速度 0 m/s，高度 3 m。')
          .when('mass', 2.0)
          .when('speed', 0.0)
          .when('height', 3.0))
      .step(StepBuilder('增大速度', '把速度改为 4 m/s，观察动能变化。')
          .when('speed', 4.0)
          .atLeast('ke', 16.0))
      .step(StepBuilder('增大质量', '把质量改为 4 kg，观察动能变化。')
          .when('mass', 4.0)
          .atLeast('ke', 32.0))
      .question(QuestionBuilder('物体的动能跟', QuestionType.singleChoice)
          .choice(['质量和速度的平方有关', '高度有关', '体积有关', '形状有关'], [0],
              why: 'E_k = ½mv²，与质量和速度的平方成正比。')
          .knowledge('动能'))
      .question(QuestionBuilder('重力势能与', QuestionType.singleChoice)
          .choice(['质量和高度有关', '速度有关', '体积有关', '密度有关'], [0],
              why: 'E_p = mgh，与质量和高度成正比。')
          .knowledge('重力势能'))
      .question(QuestionBuilder('速度增大到原来的 2 倍，动能增大到原来的 4 倍。', QuestionType.trueFalse)
          .judge(true, why: '动能与速度的平方成正比，速度翻倍则动能变为 4 倍。')
          .knowledge('动能'))
      .question(QuestionBuilder('质量 2 kg、速度 6 m/s 的物体，动能为', QuestionType.numeric)
          .numeric('36', tol: 0.03, why: 'E_k = ½ × 2 × 6² = 36 J。')
          .level(2)
          .knowledge('动能'))
      .build(),

  // ───────────── 物体的浮沉 ─────────────
  ExperimentBuilder(
    id: 'phy-float-sink',
    title: '物体的浮沉条件',
    subtitle: '浮力、重力与密度的比较',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-junior-mech',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('会用密度关系判断物体的浮沉')
      .goal('理解浮力等于排开液体所受重力')
      .apparatus('水槽')
      .apparatus('木块')
      .apparatus('铁块')
      .model(FloatSinkModel.new)
      .step(StepBuilder('木块入水', '体积 100 cm³，密度 800 kg/m³，液体密度 1000 kg/m³。')
          .when('volume', 100.0)
          .when('density', 800.0)
          .when('liquidDensity', 1000.0)
          .whenText('conclusion', (t) => t.contains('上浮')))
      .step(StepBuilder('换成铁块', '把物体密度改为 7800 kg/m³。')
          .when('density', 7800.0)
          .whenText('conclusion', (t) => t.contains('下沉')))
      .step(StepBuilder('换成食盐水', '把液体密度改为 1200 kg/m³，再观察。')
          .when('liquidDensity', 1200.0)
          .atLeast('density', 7800.0))
      .question(QuestionBuilder('浸没在液体中的物体', QuestionType.singleChoice)
          .choice(['上浮、悬浮或下沉，取决于密度关系', '一定上浮', '一定下沉', '一定悬浮'], [0],
              why: 'ρ物小于 ρ液上浮，等于则悬浮，大于则下沉。')
          .knowledge('浮沉条件'))
      .question(QuestionBuilder('把同一铁块放入水中和盐水中，在盐水中', QuestionType.singleChoice)
          .choice(['受到的浮力更大', '受到的浮力更小', '浮力不变', '浮力变为零'], [0],
              why: '浸没时 V排 不变，盐水密度大，浮力 F浮 = ρ液gV排 更大。')
          .knowledge('浮力'))
      .question(QuestionBuilder('物体浸没在液体中时，浮力等于物体所受重力。', QuestionType.trueFalse)
          .judge(false, why: '浮力等于排开液体所受重力，只有悬浮时才等于物重。')
          .knowledge('浮力'))
      .question(QuestionBuilder('体积 200 cm³ 的木块（密度 600 kg/m³）完全浸入水中，浮力约为', QuestionType.numeric)
          .numeric('2', tol: 0.06, why: 'F浮 = ρ水gV排 = 1000 × 10 × 200×10^-6 = 2 N。')
          .level(2)
          .knowledge('浮力'))
      .build(),

  // ───────────── 化学方程式配平 ─────────────
  ExperimentBuilder(
    id: 'chem-equation-balance',
    title: '化学方程式的配平',
    subtitle: '依据质量守恒定律配平',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('知道配平的依据是质量守恒定律')
      .goal('会按最小公倍数法配平常见方程式')
      .apparatus('试管')
      .apparatus('酒精灯')
      .apparatus('集气瓶')
      .model(EquationBalanceModel.new)
      .step(StepBuilder('氢气燃烧', '选择氢气燃烧的方程式。')
          .when('reaction', 0.0))
      .step(StepBuilder('铝燃烧', '切换到铝燃烧，观察配平结果。')
          .when('reaction', 2.0)
          .whenText('equation', (t) => t.contains('4Al')))
      .step(StepBuilder('甲烷燃烧', '切换到甲烷燃烧的方程式。')
          .when('reaction', 4.0)
          .whenText('equation', (t) => t.contains('2O2')))
      .question(QuestionBuilder('化学方程式配平的依据是', QuestionType.singleChoice)
          .choice(['质量守恒定律', '元素周期律', '阿伏加德罗定律', '勒夏特列原理'], [0],
              why: '配平就是使反应前后各种原子的数目相等，依据质量守恒定律。')
          .knowledge('化学方程式'))
      .question(QuestionBuilder('配平后的化学方程式，反应物与生成物的化学计量数之比为', QuestionType.singleChoice)
          .choice(['最简整数比', '任意整数比', '小数比', '质量比'], [0],
              why: '配平要求各物质的化学计量数化为最简整数比。')
          .knowledge('化学方程式'))
      .question(QuestionBuilder('2H₂ + O₂ → 2H₂O 中反应物与生成物的分子个数比为 2 : 1 : 2。', QuestionType.trueFalse)
          .judge(true, why: '系数即分子个数比，H₂ : O₂ : H₂O = 2 : 1 : 2。')
          .knowledge('化学方程式'))
      .question(QuestionBuilder('铝与氧气反应生成氧化铝，配平后氧气的系数为', QuestionType.numeric)
          .numeric('3', tol: 0.01, why: '4Al + 3O₂ → 2Al₂O₃，氧气系数为 3。')
          .level(2)
          .knowledge('化学方程式'))
      .build(),

  // ───────────── 溶液的稀释与配制 ─────────────
  ExperimentBuilder(
    id: 'chem-solution-prep',
    title: '溶液的稀释与配制',
    subtitle: '加水稀释与加溶质配制的区别',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道稀释时溶质的物质的量不变')
      .goal('理解配制与稀释的区别')
      .apparatus('容量瓶')
      .apparatus('量筒')
      .apparatus('胶头滴管')
      .model(SolutionPrepModel.new)
      .step(StepBuilder('稀释操作', '选择稀释，体积 100 mL，浓度 1.0 mol/L。')
          .when('mode', 0.0)
          .when('volume', 100.0)
          .when('concentration', 1.0))
      .step(StepBuilder('配制操作', '切换到配制，观察需要的溶质质量。')
          .when('mode', 1.0)
          .whenText('conclusion', (t) => t.contains('需要溶质')))
      .step(StepBuilder('改变体积', '把体积改为 500 mL，再观察。')
          .when('volume', 500.0)
          .atLeast('neededMass', 9.0))
      .question(QuestionBuilder('把 100 mL 1 mol/L 的盐酸稀释到 500 mL，稀释后浓度为', QuestionType.singleChoice)
          .choice(['0.2 mol/L', '5 mol/L', '1 mol/L', '2 mol/L'], [0],
              why: '稀释时溶质的量不变，c₁V₁ = c₂V₂，c₂ = 1×100/500 = 0.2 mol/L。')
          .knowledge('溶液的稀释'))
      .question(QuestionBuilder('配制一定物质的量浓度的溶液时，需要用到的仪器有', QuestionType.multipleChoice)
          .multi(['容量瓶', '量筒', '胶头滴管', '天平'], [0, 2, 3],
              why: '配制需要容量瓶、胶头滴管和天平（称量固体），量筒用于量取液体体积。')
          .knowledge('溶液的配制'))
      .question(QuestionBuilder('稀释前后，溶液中溶质的物质的量不变。', QuestionType.trueFalse)
          .judge(true, why: '稀释只是加水，溶质的量没有改变。')
          .knowledge('溶液的稀释'))
      .question(QuestionBuilder('配制 250 mL 0.2 mol/L 的氯化钠溶液，需要氯化钠', QuestionType.numeric)
          .numeric('2.93', tol: 0.05, why: 'n = 0.2 × 0.25 = 0.05 mol，m = 0.05 × 58.5 = 2.925 g。')
          .level(2)
          .knowledge('溶液的配制'))
      .build(),

  // ───────────── 空气的成分 ─────────────
  ExperimentBuilder(
    id: 'chem-air-component',
    title: '空气的成分',
    subtitle: '氮气、氧气与稀有气体',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('记住空气中各成分的体积分数')
      .goal('会用实验方法检验空气中的氧气')
      .apparatus('集气瓶')
      .apparatus('玻璃片')
      .apparatus('燃烧匙')
      .model(AirComponentModel.new)
      .step(StepBuilder('观察氮气', '选择氮气，查看它在空气中的占比。')
          .when('focus', 0.0))
      .step(StepBuilder('观察氧气', '切换到氧气，查看占比。')
          .when('focus', 1.0))
      .step(StepBuilder('观察稀有气体', '切换到稀有气体，查看占比。')
          .when('focus', 2.0))
      .question(QuestionBuilder('空气中体积分数最大的气体是', QuestionType.singleChoice)
          .choice(['氮气', '氧气', '二氧化碳', '稀有气体'], [0],
              why: '氮气约占空气体积的 78%，是含量最多的成分。')
          .knowledge('空气的成分'))
      .question(QuestionBuilder('空气中的氧气约占', QuestionType.singleChoice)
          .choice(['五分之一', '四分之三', '百分之一', '二分之一'], [0],
              why: '氧气约占空气体积的 21%，接近五分之一。')
          .knowledge('空气的成分'))
      .question(QuestionBuilder('用红磷在空气中燃烧测定氧气含量，反应消耗掉的是空气中的氧气。', QuestionType.trueFalse)
          .judge(true, why: '红磷燃烧消耗氧气，容器内压强减小，进入的水填补空隙。')
          .knowledge('空气的成分'))
      .question(QuestionBuilder('空气中氧气的体积分数约为', QuestionType.numeric)
          .numeric('21', tol: 0.05, why: '氧气约占空气体积的 21%。')
          .level(1)
          .knowledge('空气的成分'))
      .build(),

  // ───────────── 金属与酸反应 ─────────────
  ExperimentBuilder(
    id: 'chem-metal-acid',
    title: '金属与酸反应的速率',
    subtitle: '金属种类、浓度与温度的影响',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道金属活动性越强与酸反应越快')
      .goal('知道浓度和温度对反应速率的影响')
      .apparatus('试管')
      .apparatus('稀盐酸')
      .apparatus('镁条')
      .apparatus('锌粒')
      .model(MetalAcidModel.new)
      .step(StepBuilder('镁与盐酸', '选择镁，盐酸浓度 2 mol/L，温度 20 °C。')
          .when('metal', 0.0)
          .when('acid', 2.0)
          .when('temp', 20.0))
      .step(StepBuilder('换成铁', '把金属换成铁，观察气泡变化。')
          .when('metal', 2.0)
          .atMost('rate', 0.6))
      .step(StepBuilder('升温', '换回镁并把温度升到 50 °C，观察反应明显加快。')
          .when('metal', 0.0)
          .when('temp', 50.0)
          .atLeast('rate', 1.2))
      .question(QuestionBuilder('金属与稀盐酸反应的速率与金属活动性', QuestionType.singleChoice)
          .choice(['活动性越强反应越快', '活动性越弱反应越快', '无关', '只与金属质量有关'], [0],
              why: '活动性越强的金属越容易失去电子，与酸反应越快。')
          .knowledge('金属活动性'))
      .question(QuestionBuilder('升高温度会加快化学反应速率。', QuestionType.trueFalse)
          .judge(true, why: '温度升高使分子运动加快，有效碰撞增多，反应加快。')
          .knowledge('反应速率'))
      .question(QuestionBuilder('增大盐酸浓度会加快金属与酸的反应。', QuestionType.trueFalse)
          .judge(true, why: '浓度增大，单位体积内的粒子数增多，反应加快。')
          .knowledge('反应速率'))
      .question(QuestionBuilder('在稀盐酸中，镁比铁反应快，主要原因是镁的', QuestionType.singleChoice)
          .choice(['金属活动性更强', '密度更小', '熔点更低', '颜色不同'], [0],
              why: '镁的活动性比铁强，更容易与酸发生置换反应。')
          .knowledge('金属活动性'))
      .build(),

  // ───────────── 溶解度曲线 ─────────────
  ExperimentBuilder(
    id: 'chem-solubility',
    title: '固体物质的溶解度曲线',
    subtitle: '溶解度随温度的变化',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-quant',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会读溶解度曲线')
      .goal('知道多数固体溶解度随温度升高而增大')
      .apparatus('烧杯')
      .apparatus('温度计')
      .apparatus('玻璃棒')
      .model(SolubilityModel.new)
      .step(StepBuilder('硝酸钾', '选择硝酸钾，温度设为 40 °C。')
          .when('substance', 0.0)
          .when('temp', 40.0))
      .step(StepBuilder('升温到 80 °C', '观察溶解度的明显增大。')
          .when('temp', 80.0)
          .atLeast('solubility', 115.0))
      .step(StepBuilder('换成氢氧化钙', '换成氢氧化钙，观察曲线随温度下降。')
          .when('substance', 2.0)
          .atMost('solubility', 0.2))
      .question(QuestionBuilder('大多数固体物质的溶解度随温度升高而', QuestionType.singleChoice)
          .choice(['增大', '减小', '不变', '先增大后减小'], [0],
              why: '多数固体溶解度随温度升高而增大，氢氧化钙等是例外。')
          .knowledge('溶解度'))
      .question(QuestionBuilder('氢氧化钙的溶解度随温度升高而减小。', QuestionType.trueFalse)
          .judge(true, why: '氢氧化钙是溶解度曲线随温度下降而下降的典型物质。')
          .knowledge('溶解度'))
      .question(QuestionBuilder('要配制硝酸钾的不饱和溶液，可以采用的方法是', QuestionType.singleChoice)
          .choice(['升高温度', '降低温度', '加入硝酸钾固体至不再溶解再降温', '加入水'], [0],
              why: '升温能增大硝酸钾的溶解度而不增加溶质，溶液仍不饱和。')
          .knowledge('溶解度'))
      .question(QuestionBuilder('20 °C 时硝酸钾的溶解度约为', QuestionType.numeric)
          .numeric('31.6', tol: 0.03, why: '由曲线读出 20 °C 时硝酸钾溶解度约为 31.6 g。')
          .level(2)
          .knowledge('溶解度'))
      .build(),

  // ───────────── 质量守恒 ─────────────
  ExperimentBuilder(
    id: 'chem-mass-conservation-detail',
    title: '质量守恒定律',
    subtitle: '从宏观和微观两个角度看',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('知道反应前后总质量不变')
      .goal('从微观角度理解质量守恒的本质')
      .apparatus('锥形瓶')
      .apparatus('气球')
      .apparatus('铁架台')
      .model(MassConservationDetailModel.new)
      .step(StepBuilder('宏观观察', '选择宏观视角，读取天平读数。')
          .when('view', 0.0)
          .whenText('conclusion', (t) => t.contains('52')))
      .step(StepBuilder('微观解释', '切换到微观视角，看分子的变化。')
          .when('view', 1.0)
          .whenText('conclusion', (t) => t.contains('数目')))
      .question(QuestionBuilder('质量守恒定律的内容是', QuestionType.singleChoice)
          .choice(['参加反应的各物质的质量总和等于反应后生成物的质量总和', '反应前后质量不变', '化学反应前后分子数目不变', '化学反应一定放热'], [0],
              why: '质量守恒定律强调参加反应的物质与生成物的质量总和相等。')
          .knowledge('质量守恒定律'))
      .question(QuestionBuilder('从微观角度看，质量守恒的原因是', QuestionType.singleChoice)
          .choice(['反应前后原子的种类、数目和质量都不变', '分子体积变小', '反应放热', '物质状态改变'], [0],
              why: '化学反应只是原子的重新组合，原子本身没有改变。')
          .knowledge('质量守恒定律'))
      .question(QuestionBuilder('镁条在空气中燃烧后，生成物的质量大于镁条的质量。', QuestionType.trueFalse)
          .judge(true, why: '结合了空气中的氧气，所以生成氧化镁的质量更大，但参加反应的氧气质量也算在内。')
          .knowledge('质量守恒定律'))
      .question(QuestionBuilder('10 g 硫与 10 g 氧气恰好完全反应，生成二氧化硫的质量为', QuestionType.numeric)
          .numeric('20', tol: 0.03, why: '恰好完全反应时质量守恒，生成物为 20 g。')
          .level(2)
          .knowledge('质量守恒定律'))
      .build(),

  // ───────────── 细胞呼吸 ─────────────
  ExperimentBuilder(
    id: 'bio-respiration-detail',
    title: '细胞呼吸的三个阶段',
    subtitle: '有氧呼吸在哪里进行、产生多少 ATP',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道有氧呼吸的三个阶段及其场所')
      .goal('理解有氧呼吸产生的 ATP 远多于无氧呼吸')
      .apparatus('显微镜')
      .apparatus('线粒体模型')
      .apparatus('培养皿')
      .model(CellRespirationDetailModel.new)
      .step(StepBuilder('糖酵解', '选择糖酵解阶段，氧气供应 100%。')
          .when('stage', 0.0)
          .when('oxygen', 100.0))
      .step(StepBuilder('电子传递链', '切换到电子传递链阶段。')
          .when('stage', 2.0)
          .atLeast('atp', 25.0))
      .step(StepBuilder('缺氧环境', '把氧气降到 10%，观察 ATP 变化。')
          .when('oxygen', 10.0)
          .atMost('atp', 3.0))
      .question(QuestionBuilder('有氧呼吸中产生 ATP 最多的阶段是', QuestionType.singleChoice)
          .choice(['电子传递链', '糖酵解', '柠檬酸循环', '光合作用'], [0],
              why: '电子传递链在线粒体内膜上进行，产生的 ATP 最多。')
          .knowledge('细胞呼吸'))
      .question(QuestionBuilder('有氧呼吸的主要场所是', QuestionType.singleChoice)
          .choice(['线粒体', '核糖体', '高尔基体', '液泡'], [0],
              why: '有氧呼吸的主要场所是线粒体，糖酵解在细胞质基质中进行。')
          .knowledge('细胞呼吸'))
      .question(QuestionBuilder('缺少氧气时，细胞只能进行无氧呼吸，产生的 ATP 很少。', QuestionType.trueFalse)
          .judge(true, why: '无氧呼吸只在细胞质基质中进行，产生的 ATP 远少于有氧呼吸。')
          .knowledge('细胞呼吸'))
      .question(QuestionBuilder('1 分子葡萄糖通过有氧呼吸彻底分解能产生约', QuestionType.numeric)
          .numeric('30', tol: 0.08, why: '有氧呼吸彻底分解 1 分子葡萄糖产生约 30 个 ATP。')
          .level(2)
          .knowledge('细胞呼吸'))
      .build(),

  // ───────────── 遗传概率 ─────────────
  ExperimentBuilder(
    id: 'bio-inheritance-probability',
    title: '遗传病的患病概率',
    subtitle: '四种遗传方式的概率计算',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('会比较常染色体与伴 X 染色体遗传的特点')
      .goal('会计算常见遗传病的患病概率')
      .apparatus('家系图板')
      .apparatus('骰子')
      .apparatus('遗传卡牌')
      .model(InheritanceProbabilityModel.new)
      .step(StepBuilder('常染色体显性', '选择常染色体显性，基因频率 0.10。')
          .when('mode', 0.0)
          .when('p', 0.10))
      .step(StepBuilder('常染色体隐性', '切换到常染色体隐性，观察概率变化。')
          .when('mode', 1.0)
          .atMost('risk', 0.02))
      .step(StepBuilder('伴 X 隐性', '切换到伴 X 隐性遗传。')
          .when('mode', 3.0)
          .atMost('risk', 0.02))
      .question(QuestionBuilder('伴 X 隐性遗传中患者男性多于女性，主要因为', QuestionType.singleChoice)
          .choice(['男性只有一条 X 染色体，携带致病基因就会发病', '男性体力更好', '男性寿命更长', '男性不遗传给女儿'], [0],
              why: '男性只有一条 X 染色体，隐性致病基因没有正常基因与之抵消。')
          .knowledge('伴性遗传'))
      .question(QuestionBuilder('常染色体隐性遗传病患者的双亲都是携带者。', QuestionType.trueFalse)
          .judge(true, why: '患者基因型为 aa，双亲各提供一个 a，因此双亲都是 Aa 携带者。')
          .knowledge('常染色体遗传'))
      .question(QuestionBuilder('某隐性致病基因频率为 0.1，则男性患者约占', QuestionType.numeric)
          .numeric('1', tol: 0.05, why: '男性患者频率 = 0.1 × 0.1 = 0.01，即 1%。')
          .level(2)
          .knowledge('伴性遗传'))
      .question(QuestionBuilder('伴 X 显性遗传的特点是', QuestionType.singleChoice)
          .choice(['女性患者多于男性，且有交叉遗传现象', '男性患者多于女性', '男女一样多', '不会出现交叉遗传'], [0],
              why: '女性有两条 X 染色体，患病机会更大，且会出现交叉遗传。')
          .knowledge('伴性遗传'))
      .build(),

  // ───────────── 生态系统的能量流动 ─────────────
  ExperimentBuilder(
    id: 'bio-energy-flow-detail',
    title: '生态系统的能量流动',
    subtitle: '能量沿食物链逐级递减',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道能量流动的特点是单向流动、逐级递减')
      .goal('会计算相邻营养级之间的传递效率')
      .apparatus('生态瓶')
      .apparatus('水生植物')
      .apparatus('小鱼')
      .model(EnergyFlowDetailModel.new)
      .step(StepBuilder('生产者', '选择生产者营养级。')
          .when('level', 0.0))
      .step(StepBuilder('初级消费者', '切换到初级消费者，计算传递效率。')
          .when('level', 1.0)
          .atMost('efficiency', 11.0))
      .step(StepBuilder('次级消费者', '切换到次级消费者，观察能量递减。')
          .when('level', 2.0)
          .atMost('energy', 200.0))
      .question(QuestionBuilder('生态系统中能量流动的特点是', QuestionType.singleChoice)
          .choice(['单向流动、逐级递减', '双向流动、逐级递增', '循环流动、保持不变', '只在一个营养级内流动'], [0],
              why: '能量沿食物链单向流动，每一营养级的大部分能量通过呼吸作用散失。')
          .knowledge('能量流动'))
      .question(QuestionBuilder('相邻两个营养级之间的能量传递效率一般为', QuestionType.singleChoice)
          .choice(['10% ~ 20%', '50% ~ 60%', '70% ~ 80%', '90% 以上'], [0],
              why: '教材中给出的经验范围是 10%~20%。')
          .knowledge('能量流动'))
      .question(QuestionBuilder('食物链越长，营养级越多，能量流失就越多。', QuestionType.trueFalse)
          .judge(true, why: '营养级越多，逐级递减后剩余的能量越少。')
          .knowledge('能量流动'))
      .question(QuestionBuilder('生产者固定的总能量为 10000，某营养级获得 100，其传递效率为', QuestionType.numeric)
          .numeric('1', tol: 0.05, why: '100 ÷ 10000 = 1%。')
          .level(2)
          .knowledge('能量流动'))
      .build(),

  // ───────────── 碳循环 ─────────────
  ExperimentBuilder(
    id: 'bio-carbon-cycle-detail',
    title: '生态系统的碳循环',
    subtitle: '碳在生物群落与无机环境之间循环',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道碳循环是全球性循环')
      .goal('知道光合作用和呼吸作用是碳循环的关键环节')
      .apparatus('生态缸')
      .apparatus('水藻')
      .apparatus('小鱼')
      .model(CarbonCycleDetailModel.new)
      .step(StepBuilder('光合作用', '选择光合作用环节。')
          .when('focus', 0.0))
      .step(StepBuilder('呼吸作用', '切换到呼吸作用环节。')
          .when('focus', 1.0))
      .step(StepBuilder('分解作用', '切换到分解作用环节。')
          .when('focus', 2.0))
      .question(QuestionBuilder('碳在生物群落与无机环境之间循环的过程属于', QuestionType.singleChoice)
          .choice(['全球性循环', '区域性循环', '局域性循环', '物质循环'], [0],
              why: '碳在大气、海洋、陆地之间循环，是全球性的循环。')
          .knowledge('碳循环'))
      .question(QuestionBuilder('在碳循环中，连接生物群落与无机环境的两个关键环节是', QuestionType.singleChoice)
          .choice(['光合作用和呼吸作用', '捕食和分解', '呼吸作用和燃烧', '光合作用和蒸腾作用'], [0],
              why: '绿色植物吸收大气中的 CO₂，生物通过呼吸作用把 CO₂ 释放回大气。')
          .knowledge('碳循环'))
      .question(QuestionBuilder('呼吸作用和光合作用在碳循环中的地位相反但相互联系。', QuestionType.trueFalse)
          .judge(true, why: '光合作用固定碳，呼吸作用释放碳，二者共同维持大气中 CO₂ 的相对稳定。')
          .knowledge('碳循环'))
      .question(QuestionBuilder('减少二氧化碳排放可以减缓温室效应，措施之一是', QuestionType.singleChoice)
          .choice(['植树造林', '增加化石燃料燃烧', '砍伐森林', '焚烧秸秆'], [0],
              why: '植物通过光合作用吸收二氧化碳，能降低大气中 CO₂ 的含量。')
          .knowledge('碳循环'))
      .build(),

  // ───────────── 血液的气体运输 ─────────────
  ExperimentBuilder(
    id: 'bio-blood-gas',
    title: '血液中的气体运输',
    subtitle: '肺泡处和组织处的成分差异',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道氧气由肺泡进入血液')
      .goal('知道二氧化碳由血液进入组织细胞')
      .apparatus('模拟肺泡装置')
      .apparatus('显微镜')
      .apparatus('红细胞悬液')
      .model(BloodGasModel.new)
      .step(StepBuilder('肺泡处', '选择肺泡处，查看血液成分。')
          .when('site', 0.0)
          .atLeast('oxygen', 90.0))
      .step(StepBuilder('组织处', '切换到组织处，观察变化。')
          .when('site', 1.0)
          .atMost('oxygen', 30.0)
          .atLeast('co2', 40.0))
      .question(QuestionBuilder('人体内进行气体交换的主要场所是', QuestionType.singleChoice)
          .choice(['肺泡', '鼻腔', '气管', '咽'], [0],
              why: '肺泡壁和毛细血管壁都只有一层细胞，便于气体交换。')
          .knowledge('气体交换'))
      .question(QuestionBuilder('氧气进入血液后，主要由红细胞运输。', QuestionType.trueFalse)
          .judge(true, why: '红细胞中的血红蛋白能与氧结合，把氧送到全身各组织。')
          .knowledge('气体交换'))
      .question(QuestionBuilder('血液中的二氧化碳主要由组织细胞产生并排入血液。', QuestionType.trueFalse)
          .judge(true, why: '组织细胞进行呼吸作用产生二氧化碳，由血液运送到肺排出。')
          .knowledge('气体交换'))
      .question(QuestionBuilder('动脉血与静脉血相比，主要区别是动脉血中', QuestionType.singleChoice)
          .choice(['氧气含量高、二氧化碳含量低', '二氧化碳含量高', '两者一样', '没有氧气'], [0],
              why: '动脉血刚从肺获得氧，静脉血则把氧交给了组织细胞。')
          .knowledge('气体交换'))
      .build(),

  // ───────────── 神经冲动的传导 ─────────────
  ExperimentBuilder(
    id: 'bio-nerve-impulse',
    title: '神经冲动的传导',
    subtitle: '兴奋在神经纤维上的传导',
    subject: Subject.biology,
    stage: GradeStage.senior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道兴奋在神经纤维上双向传导')
      .goal('知道在突触处单向传递')
      .apparatus('神经标本')
      .apparatus('电流表')
      .apparatus('微电极')
      .model(NerveImpulseModel.new)
      .step(StepBuilder('正向传导', '选择正向，时间设为 0 ms 后观察兴奋点移动。')
          .when('direction', 0.0)
          .when('time', 50.0)
          .atLeast('position', 0.4))
      .step(StepBuilder('反向传导', '切换到反向，观察兴奋点位置。')
          .when('direction', 1.0)
          .when('time', 50.0)
          .atMost('position', 0.6))
      .question(QuestionBuilder('神经纤维上兴奋的传导方向是', QuestionType.singleChoice)
          .choice(['双向的', '只能从树突传到轴突', '只能从轴突传到树突', '与刺激部位无关'], [0],
              why: '在神经纤维上某处受到刺激，兴奋可向两侧传导。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('兴奋在神经元之间（突触处）的传递是单向的。', QuestionType.trueFalse)
          .judge(true, why: '神经递质只能由突触前膜释放，作用于突触后膜，所以是单向的。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('神经冲动在神经纤维上以什么形式传导', QuestionType.singleChoice)
          .choice(['电信号（局部电流）', '化学信号', '声波', '光信号'], [0],
              why: '兴奋在神经纤维上以电信号形式传导，神经元之间才靠化学信号。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('神经冲动传导的速度大约为', QuestionType.numeric)
          .numeric('100', tol: 0.05, why: '神经冲动在神经纤维上的传导速度可达每秒几十到上百米。')
          .level(2)
          .knowledge('神经调节'))
      .build(),

  // ───────────── 桥梁结构 ─────────────
  ExperimentBuilder(
    id: 'tech-bridge-structure',
    title: '桥梁的承重能力',
    subtitle: '桥型与跨度对承载力的影响',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(35)
      .goal('知道跨度越大桥梁承载能力越弱')
      .goal('知道拱形与悬索结构能减小弯矩')
      .apparatus('纸桥模型')
      .apparatus('砝码')
      .apparatus('钢尺')
      .model(BridgeStructureModel.new)
      .step(StepBuilder('平桥', '选择平桥，跨度 20 m，载重 10 t。')
          .when('type', 0.0)
          .when('span', 20.0)
          .when('load', 10.0))
      .step(StepBuilder('改用拱桥', '切换到拱桥，比较承载能力。')
          .when('type', 1.0)
          .atLeast('capacity', 40.0))
      .step(StepBuilder('增大跨度', '把跨度改为 50 m，观察承载能力下降。')
          .when('span', 50.0)
          .atMost('capacity', 40.0))
      .question(QuestionBuilder('影响桥梁承载能力的主要因素是', QuestionType.multipleChoice)
          .multi(['跨度', '结构形式', '桥面宽度', '所用材料'], [0, 1, 3],
              why: '跨度、结构形式和材料强度都会影响承载能力，桥面宽度主要影响的是分布荷载。')
          .knowledge('结构与承载'))
      .question(QuestionBuilder('拱形桥比平桥承载能力强，原因是', QuestionType.singleChoice)
          .choice(['拱能把压力转化为沿拱轴的压力', '拱形更美观', '拱桥用的材料更少', '拱桥更矮'], [0],
              why: '拱形结构主要承受压力，混凝土和石材抗压能力强。')
          .knowledge('结构与承载'))
      .question(QuestionBuilder('跨度越大，桥梁的承载能力越强。', QuestionType.trueFalse)
          .judge(false, why: '跨度越大弯矩越大，承载能力反而越弱。')
          .knowledge('结构与承载'))
      .question(QuestionBuilder('某桥跨度 30 m 时承载能力为 40 t，则跨度增大到 60 m 时承载能力约为', QuestionType.numeric)
          .numeric('20', tol: 0.06, why: '承载能力与跨度近似成反比，跨度翻倍承载能力减半。')
          .level(2)
          .knowledge('结构与承载'))
      .build(),

  // ───────────── 结构稳定性 ─────────────
  ExperimentBuilder(
    id: 'tech-stability',
    title: '结构的稳定性',
    subtitle: '重心与支撑面的关系',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-structure',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道重心越低、支撑面越大越稳定')
      .goal('会用临界倾角判断物体是否倾倒')
      .apparatus('长方体木块')
      .apparatus('斜面')
      .apparatus('砝码')
      .model(StabilityModel.new)
      .step(StepBuilder('水平放置', '底面宽 20 cm，倾角 0°。')
          .when('width', 20.0)
          .when('lean', 0.0))
      .step(StepBuilder('逐渐倾斜', '把倾角设为 15°，观察是否倾倒。')
          .when('lean', 15.0)
          .atLeast('critical', 15.0))
      .step(StepBuilder('加宽底面', '把底面宽度改为 50 cm，比较临界倾角。')
          .when('width', 50.0)
          .atLeast('critical', 30.0))
      .question(QuestionBuilder('提高物体稳定性的方法有', QuestionType.multipleChoice)
          .multi(['降低重心', '增大支撑面', '减小支撑面', '把重心移到物体底部'], [0, 1, 3],
              why: '降低重心、增大支撑面、把重心移到底部都能提高稳定性。')
          .knowledge('结构与稳定'))
      .question(QuestionBuilder('重心越高，物体越稳定。', QuestionType.trueFalse)
          .judge(false, why: '重心越高，倾倒时重力作用线越容易超出支撑面，越不稳定。')
          .knowledge('结构与稳定'))
      .question(QuestionBuilder('支撑面越大，物体允许的最大倾角', QuestionType.singleChoice)
          .choice(['越大', '越小', '不变', '先增大后减小'], [0],
              why: '支撑面越大，重力作用线越不容易越出支撑面，越稳定。')
          .knowledge('结构与稳定'))
      .question(QuestionBuilder('底面宽度由 20 cm 增加到 40 cm 时，临界倾角约增大到原来的', QuestionType.numeric)
          .numeric('2', tol: 0.08, why: '临界倾角与底面宽度近似成正比，宽度翻倍临界角也约翻倍。')
          .level(2)
          .knowledge('结构与稳定'))
      .build(),

  // ───────────── 太阳能电池 ─────────────
  ExperimentBuilder(
    id: 'tech-solar-cell',
    title: '太阳能电池的光电转换',
    subtitle: '光照强度与入射角的影响',
    subject: Subject.technology,
    stage: GradeStage.senior,
    moduleId: 'tech-sensor',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('知道光照强度越大输出功率越大')
      .goal('知道入射角越接近 90° 输出功率越小')
      .apparatus('太阳能电池板')
      .apparatus('光强计')
      .apparatus('数字表')
      .model(SolarCellModel.new)
      .step(StepBuilder('垂直入射', '光照 800 W/m²，入射角 90°。')
          .when('light', 800.0)
          .when('angle', 90.0))
      .step(StepBuilder('减小入射角', '把入射角改为 30°，观察输出功率。')
          .when('angle', 30.0)
          .atLeast('power', 130.0))
      .step(StepBuilder('增强光照', '把光照强度升到 1000 W/m²。')
          .when('light', 1000.0)
          .atLeast('power', 160.0))
      .question(QuestionBuilder('太阳能电池的输出功率随入射角增大而', QuestionType.singleChoice)
          .choice(['减小', '增大', '不变', '先增大后减小'], [0],
              why: '接收到的光功率与入射角的余弦成正比。')
          .knowledge('光电转换'))
      .question(QuestionBuilder('太阳能电池是把光能直接转化为电能的装置。', QuestionType.trueFalse)
          .judge(true, why: '太阳能电池利用光伏效应把光能直接转化为电能。')
          .knowledge('光电转换'))
      .question(QuestionBuilder('阴天时太阳能电池的输出功率会', QuestionType.singleChoice)
          .choice(['明显下降', '明显上升', '保持不变', '变为无穷大'], [0],
              why: '光照强度下降，光电流随之减小。')
          .knowledge('光电转换'))
      .question(QuestionBuilder('光照强度 1000 W/m²、入射角 60° 时，输出功率约为', QuestionType.numeric)
          .numeric('100', tol: 0.08, why: 'P = 1000 × 0.2 × cos60° = 100 W。')
          .level(2)
          .knowledge('光电转换'))
      .build(),
];
