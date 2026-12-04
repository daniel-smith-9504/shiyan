import 'dart:math' as math;

import '../domain/models.dart';
import '../engine/models/misc.dart';
import '../engine/models/physics_batch3.dart';
import '../engine/models/science_lab.dart';
import 'builders.dart';

/// 有机化学 · 近代科学史 · 综合科学 · 家庭科学 · 体育运动科学
final List<Experiment> organicAndScienceExperiments = [
  // ───────────────────── 有机化学 ─────────────────────
  ExperimentBuilder(
    id: 'org-alkane-combustion',
    title: '烷烃的燃烧与耗氧量',
    subtitle: '写出烷烃的燃烧方程式，核算完全燃烧的耗氧量',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-organic',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(30)
      .goal('掌握烷烃的通式 CnH2n+2')
      .goal('会写烷烃完全燃烧的化学方程式')
      .goal('理解燃烧产物质量比与耗氧量的关系')
      .apparatus('燃烧匙')
      .apparatus('酒精灯')
      .apparatus('集气瓶')
      .model(AlkaneCombustionModel.new)
      .step(StepBuilder('选择甲烷', '把碳原子数调到 1、氢原子数调到 4，对应甲烷 CH₄。')
          .whenAll([('c', 1.0), ('h', 4.0)]))
      .step(StepBuilder('核算耗氧量', '完全燃烧 1 mol CH₄ 需要 2 mol 氧气，读出装置给出的耗氧量。')
          .whenNear('o2', 2.0, 0.05))
      .step(StepBuilder('换成乙烷', '把碳原子数调到 2、氢原子数调到 6，观察耗氧量如何变化。')
          .whenAll([('c', 2.0), ('h', 6.0)]))
      .step(StepBuilder('记录相对分子质量', '乙烷的相对分子质量为 30，与通式计算结果一致。')
          .whenNear('mr', 30.0, 0.5))
      .question(QuestionBuilder('甲烷完全燃烧的化学方程式是', QuestionType.singleChoice)
          .choice(['CH₄ + O₂ → CO₂ + H₂O', 'CH₄ + 2O₂ → CO₂ + 2H₂O',
            '2CH₄ + 3O₂ → 2CO + 4H₂O', 'CH₄ + O₂ → CO + H₂O'], [1],
              why: '甲烷完全燃烧时碳生成 CO₂、氢生成 H₂O，配平后 1 mol CH₄ 需要 2 mol O₂。')
          .knowledge('烷烃燃烧'))
      .question(QuestionBuilder('烷烃的通式是', QuestionType.singleChoice)
          .choice(['CnHn', 'CnH2n', 'CnH2n+2', 'CnHn+2'], [2],
              why: '烷烃是链状饱和烃，每个碳原子连两个氢，通式为 CnH2n+2。')
          .knowledge('烷烃通式'))
      .question(QuestionBuilder('1 mol 丙烷完全燃烧需要氧气的物质的量是', QuestionType.numeric)
          .numeric('5', tol: 0.01,
              why: 'C3H8 + 5O₂ → 3CO₂ + 4H₂O，1 mol 丙烷需要 5 mol 氧气。')
          .knowledge('烷烃燃烧'))
      .question(QuestionBuilder('下列关于烷烃完全燃烧的说法正确的是', QuestionType.multipleChoice)
          .multi(['属于氧化反应', '生成物只有二氧化碳和水', '燃烧产物中水与二氧化碳的质量比固定',
            '烷烃分子中碳、氢个数比一定为 1∶2'], [0, 1, 3],
              why: '烷烃通式 CnH2n+2 中碳氢个数比为 n∶(2n+2)，并非固定 1∶2；同一烷烃燃烧时产物质量比固定。')
          .knowledge('烷烃燃烧'))
      .build(),

  ExperimentBuilder(
    id: 'org-esterification',
    title: '酯化反应',
    subtitle: '乙酸与乙醇生成乙酸乙酯，观察可逆反应与分层现象',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-organic',
    kind: ExperimentKind.explore,
  )
      .forGrades([10, 11, 12])
      .duration(40)
      .goal('会写乙酸与乙醇的酯化方程式')
      .goal('理解酯化反应的可逆性与浓硫酸的作用')
      .goal('观察乙酸乙酯的油层与香味')
      .apparatus('试管')
      .apparatus('酒精灯')
      .apparatus('铁架台')
      .model(EsterificationModel.new)
      .step(StepBuilder('设定等物质的量', '把乙酸和乙醇都调到 1 mol，理论上恰好完全反应。')
          .whenAll([('acid', 1.0), ('alcohol', 1.0)]))
      .step(StepBuilder('加热反应', '点击「加热并加浓硫酸」，开始酯化反应。')
          .atLeast('ester', 0.3))
      .step(StepBuilder('观察分层', '生成的乙酸乙酯密度比水小，会浮在上层形成油层。')
          .atLeast('rate', 30.0))
      .step(StepBuilder('记录转化率', '读取转化率读数，思考为什么不能达到 100%。')
          .atLeast('rate', 80.0))
      .question(QuestionBuilder('酯化反应方程式是', QuestionType.singleChoice)
          .choice(['CH3COOH + C2H5OH ⇌ CH3COOC2H5 + H₂O',
            'CH3COOH + C2H5OH → CH3COOC2H5',
            'CH₃CHO + H₂ → CH₃CH₂OH',
            'C2H5OH + O₂ → CO₂ + H₂O'], [0],
              why: '酯化反应生成酯和水，属于可逆反应，方程式要用可逆号。')
          .knowledge('酯化反应'))
      .question(QuestionBuilder('酯化反应中浓硫酸的作用是', QuestionType.singleChoice)
          .choice(['只作催化剂', '作催化剂和吸水剂', '只作吸水剂', '作溶剂'], [1],
              why: '浓硫酸既催化酯化反应，又能吸水推动平衡向生成酯的方向移动。')
          .knowledge('酯化反应'))
      .question(QuestionBuilder('乙酸乙酯属于', QuestionType.singleChoice)
          .choice(['醇', '酯', '醛', '酮'], [1],
              why: '乙酸乙酯由羧酸和醇酯化得到，属于酯类化合物。')
          .knowledge('酯的性质'))
      .build(),

  ExperimentBuilder(
    id: 'org-fuel-combustion',
    title: '燃料的热值与充分燃烧',
    subtitle: '比较不同燃料燃烧放热与产物之间的关系',
    subject: Subject.chemistry,
    stage: GradeStage.senior,
    moduleId: 'chem-organic',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9, 10])
      .duration(30)
      .goal('理解热值的定义与单位')
      .goal('比较完全燃烧与不充分燃烧的放热差别')
      .goal('建立质量与放热量的关系')
      .apparatus('量筒')
      .apparatus('酒精灯')
      .apparatus('温度计')
      .model(() => ParamCalcModel(
            params: [
              (key: 'mass', label: '燃料质量', value: 10, min: 1, max: 50, unit: 'g'),
              (key: 'heat', label: '热值', value: 30, min: 10, max: 50, unit: 'MJ/kg'),
              (key: 'rate', label: '燃烧充分程度', value: 100, min: 50, max: 100, unit: '%'),
            ],
            template: (p) {
              final m = p['mass']! / 1000; // kg
              final q = p['heat']!;
              final r = p['rate']! / 100;
              final full = m * q * 1000; // kJ
              return {
                '燃料质量': m * 1000,
                '热值': q,
                '完全燃烧放热': full,
                '实际放热': full * r,
                '效率损失': 100 - r * 100,
              };
            },
            formula: 'Q = mq，实际放热 = Q × 燃烧充分程度',
            conclusion: '燃烧 {燃料质量} g 燃料，完全燃烧可放热 {完全燃烧放热} kJ，'
                '实际放热 {实际放热} kJ',
          ))
      .step(StepBuilder('设定燃料质量', '把燃料质量调到 10 g，观察放热量随质量的变化。')
          .when('燃料质量', 10.0))
      .step(StepBuilder('读取热值', '把热值调到 30 MJ/kg，读出完全燃烧的放热量。')
          .when('热值', 30.0))
      .step(StepBuilder('模拟不充分燃烧', '把燃烧充分程度调到 80%，比较两次放热量。')
          .when('效率损失', 20.0))
      .question(QuestionBuilder('热值的单位是', QuestionType.singleChoice)
          .choice(['J/g', 'MJ/kg', 'kJ/mol', 'cal/cm³'], [1],
              why: '热值是某种燃料完全燃烧放出的热量与其质量之比，单位是 J/kg，常用 MJ/kg。')
          .knowledge('热值'))
      .question(QuestionBuilder('完全燃烧 100 g 某燃料，热值为 30 MJ/kg，放出的热量是', QuestionType.numeric)
          .numeric('3000', tol: 0.01,
              why: 'Q = mq = 0.1 kg × 30 MJ/kg = 3 MJ = 3000 kJ。')
          .knowledge('热值'))
      .question(QuestionBuilder('关于燃料充分燃烧，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['放出的热量更多', '排放的污染物更少', '燃料利用率更高', '需要更多空气'], [0, 1, 2],
              why: '充分燃烧放热多、污染少、利用率高；不充分燃烧会产生一氧化碳等污染物。')
          .knowledge('燃料燃烧'))
      .build(),

  // ───────────────────── 小学科学 ─────────────────────
  ExperimentBuilder(
    id: 'pri-light-shadow',
    title: '光和影子',
    subtitle: '改变光源位置，观察影子大小怎么变',
    subject: Subject.science,
    stage: GradeStage.primary,
    moduleId: 'sci-primary',
    kind: ExperimentKind.explore,
  )
      .forGrades([3, 4, 5, 6])
      .duration(20)
      .goal('知道光在同种均匀介质中沿直线传播')
      .goal('会解释影子为什么会被拉长或缩短')
      .apparatus('手电筒')
      .apparatus('小木棍')
      .apparatus('白纸')
      .model(ShadowModel.new)
      .step(StepBuilder('摆好装置', '把光源高度调到 3 m、木棍高度 1 m，观察地面上的影子。')
          .when('lightHeight', 3.0))
      .step(StepBuilder('抬高光源', '把光源升到 8 m，观察影子是不是变短了。')
          .when('lightHeight', 8.0))
      .step(StepBuilder('拉远物体', '把木棍挪远到 20 m，比较影长变化。')
          .when('distance', 20.0))
      .question(QuestionBuilder('影子是怎样形成的', QuestionType.singleChoice)
          .choice(['光被物体挡住', '物体自己变黑了', '空气不透明', '地面太黑'], [0],
              why: '光沿直线传播，遇到不透明物体被挡住，物体后面得不到光照就形成影子。')
          .knowledge('光的直线传播'))
      .question(QuestionBuilder('早晨的影子比傍晚短，这是因为', QuestionType.singleChoice)
          .choice(['太阳更高', '太阳更冷', '风更大', '地面更热'], [0],
              why: '太阳位置越高，光线越接近竖直，影子就越短。')
          .knowledge('影子的变化'))
      .build(),

  ExperimentBuilder(
    id: 'pri-sound',
    title: '声音的高与响',
    subtitle: '分清音调和响度，感受声音怎样传播',
    subject: Subject.science,
    stage: GradeStage.primary,
    moduleId: 'sci-primary',
    kind: ExperimentKind.explore,
  )
      .forGrades([3, 4, 5, 6])
      .duration(20)
      .goal('知道声音由物体振动产生')
      .goal('分清音调与响度的区别')
      .goal('了解声音在传播中会减弱')
      .apparatus('音叉')
      .apparatus('鼓')
      .apparatus('米尺')
      .model(SoundLabModel.new)
      .step(StepBuilder('调低频率', '把频率调到 200 Hz，听起来声音低沉。')
          .when('freq', 200.0))
      .step(StepBuilder('调高频率', '把频率调到 1000 Hz，感受音调变高。')
          .when('freq', 1000.0))
      .step(StepBuilder('拉开距离', '把听者距离调到 30 m，观察响度读数变小。')
          .when('distance', 30.0))
      .question(QuestionBuilder('声音是由物体什么产生的', QuestionType.singleChoice)
          .choice(['受热', '振动', '发光', '摩擦'], [1],
              why: '一切发声的物体都在振动，振动停止发声也停止。')
          .knowledge('声音的产生'))
      .question(QuestionBuilder('女高音比男低音', QuestionType.singleChoice)
          .choice(['频率更高', '振幅更大', '声音更快', '波长更短'], [0],
              why: '音调由频率决定，频率越高音调越高。')
          .knowledge('音调与响度'))
      .build(),

  ExperimentBuilder(
    id: 'pri-buoyancy',
    title: '浮起来还是沉下去',
    subtitle: '比较浮力和重力，判断物体的浮沉',
    subject: Subject.science,
    stage: GradeStage.primary,
    moduleId: 'sci-primary',
    kind: ExperimentKind.explore,
  )
      .forGrades([4, 5, 6])
      .duration(20)
      .goal('知道浮力的方向总是竖直向上')
      .goal('会判断物体在水中上浮、下沉还是悬浮')
      .apparatus('水槽')
      .apparatus('砝码')
      .apparatus('量筒')
      .model(BuoyancyModel.new)
      .step(StepBuilder('选一个小物体', '把体积调到 50 cm³、质量调到 30 g，比水的密度小。')
          .whenAll([('v', 50.0), ('m', 30.0)]))
      .step(StepBuilder('放入水中', '点击「放入水中」，观察物体上浮。')
          .atLeast('ratio', 1.0))
      .step(StepBuilder('换成大物体', '把质量调到 200 g，它就会下沉。')
          .when('m', 200.0))
      .question(QuestionBuilder('浮力的方向总是', QuestionType.singleChoice)
          .choice(['向上', '向下', '向左', '水平'], [0],
              why: '浮力是液体对物体向上托的力，方向竖直向上。')
          .knowledge('浮力'))
      .question(QuestionBuilder('同样体积的铁块和木块，铁块下沉是因为', QuestionType.singleChoice)
          .choice(['铁块质量更大', '铁块体积更大', '水更冷', '铁块更热'], [0],
              why: '体积相同时密度大的质量大，重力大于浮力就下沉。')
          .knowledge('物体的浮沉'))
      .build(),

  ExperimentBuilder(
    id: 'pri-simple-circuit',
    title: '小灯泡为什么会亮',
    subtitle: '连接简单电路，看电流怎样走一圈',
    subject: Subject.science,
    stage: GradeStage.primary,
    moduleId: 'sci-primary',
    kind: ExperimentKind.explore,
  )
      .forGrades([4, 5, 6])
      .duration(25)
      .goal('认识电路的电源、用电器、开关和导线')
      .goal('知道电流从电源正极流出、负极流回')
      .apparatus('电池')
      .apparatus('小灯泡')
      .apparatus('开关')
      .apparatus('导线')
      .model(SeriesCircuitModel.new)
      .step(StepBuilder('设定电源', '把电源电压调到 6 V，观察电路里的读数。')
          .when('v', 6.0))
      .step(StepBuilder('减小电阻', '把第一个电阻调到 5 Ω，灯泡会更亮。')
          .when('r1', 5.0))
      .step(StepBuilder('串联两个电阻', '保持电压不变，读出总电阻和电流。')
          .whenNear('total', 30.0, 0.5))
      .question(QuestionBuilder('串联电路中电流的关系是', QuestionType.singleChoice)
          .choice(['处处不相等', '处处相等', '由电阻决定', '只有灯泡处有电流'], [1],
              why: '串联电路只有一条路径，电流处处相等。')
          .knowledge('串联电路'))
      .question(QuestionBuilder('电路中电源的作用是', QuestionType.singleChoice)
          .choice(['提供电能', '消耗电能', '测量电流', '保护电路'], [0],
              why: '电源把其他形式的能转化为电能，为电路提供动力。')
          .knowledge('电路组成'))
      .build(),

  // ───────────────────── 近代科学史 ─────────────────────
  ExperimentBuilder(
    id: 'mod-periodic-table',
    title: '元素周期表的诞生',
    subtitle: '沿着历史节点，看门捷列夫如何排列元素',
    subject: Subject.science,
    stage: GradeStage.senior,
    moduleId: 'sci-modern',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9, 10])
      .duration(25)
      .goal('知道元素周期表按原子序数排列')
      .goal('理解门捷列夫预言未知元素的意义')
      .goal('了解科学发现是集体协作与争论的结果')
      .apparatus('元素卡片')
      .model(() => TimelineModel(const [
          ('1808 年，道尔顿提出原子论', '道尔顿认为物质由不可再分的原子构成，并用相对原子质量描述元素。'),
          ('1829 年，多项尔提出元素律', '多项尔发现某些元素的性质按原子量周期重复，但当时元素太多，规律难以验证。'),
          ('1869 年，门捷列夫排出周期表', '门捷列夫按原子量排列元素，并大胆预言了尚未发现的元素及其性质。'),
          ('1913 年，玻尔提出原子序数', '原子序数取代原子量成为排列依据，周期表结构最终被解释清楚。'),
        ]))
      .step(StepBuilder('认识原子论', '推进到第一个节点，了解道尔顿的原子学说。')
          .when('index', 1.0))
      .step(StepBuilder('了解元素律', '推进到第二个节点，看周期性重复规律是怎么被发现的。')
          .when('index', 2.0))
      .step(StepBuilder('读门捷列夫', '推进到第三个节点，看门捷列夫如何大胆预言未知元素。')
          .when('index', 3.0))
      .step(StepBuilder('看到最终的解释', '推进到最后一个节点，理解原子序数让周期表彻底说通。')
          .when('index', 4.0))
      .question(QuestionBuilder('现代元素周期表是按什么顺序排列的', QuestionType.singleChoice)
          .choice(['相对原子质量', '原子序数', '密度', '熔点'], [1],
              why: '1913 年玻尔提出用原子序数排列，周期表结构才得到统一解释。')
          .knowledge('元素周期律'))
      .question(QuestionBuilder('门捷列夫工作的最大价值在于', QuestionType.singleChoice)
          .choice(['发现了所有元素', '大胆预言了未知元素及其性质',
            '发明了元素名称', '测出了原子质量'], [1],
              why: '他留下空位并预言其性质，后来的发现完全证实了他的推断。')
          .knowledge('科学史'))
      .build(),

  ExperimentBuilder(
    id: 'mod-nobel-prize',
    title: '诺贝尔与诺贝尔奖',
    subtitle: '从炸药到奖项，理解科学评价的制度演进',
    subject: Subject.science,
    stage: GradeStage.senior,
    moduleId: 'sci-modern',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9, 10])
      .duration(20)
      .goal('了解诺贝尔发明炸药的背景')
      .goal('知道诺贝尔奖设立的目的与奖项类别')
      .goal('理解科学荣誉与经济支持的结合')
      .apparatus('历史文献')
      .model(() => TimelineModel(const [
          ('1843 年，诺贝尔家族经营炸药生意', '诺贝尔在父亲的工厂中长大，早年接触硝化甘油的生意。'),
          ('1867 年，诺贝尔发明炸药', '诺贝尔用硝酸处理硝化甘油，得到撞击敏感的炸药，安全性大大提升。'),
          ('1895 年，诺贝尔写下遗嘱', '他用个人财产设立奖项，表彰在物理、化学、生理与医学、文学与和平领域作出杰出贡献的人。'),
          ('1901 年，首届诺贝尔奖颁发', '诺贝尔奖成为世界科学文化界最高荣誉之一，颁奖仪式每年 12 月 10 日举行。'),
        ]))
      .step(StepBuilder('了解炸药生意', '推进到第一个节点。')
          .when('index', 1.0))
      .step(StepBuilder('读发明', '推进到第二个节点，看诺贝尔怎样改良硝化甘油。')
          .when('index', 2.0))
      .step(StepBuilder('读遗嘱', '推进到第三个节点，看奖项制度是怎么设计的。')
          .when('index', 3.0))
      .step(StepBuilder('了解首届颁奖', '推进到最后一个节点。')
          .when('index', 4.0))
      .question(QuestionBuilder('诺贝尔设立奖项的资金来源是', QuestionType.singleChoice)
          .choice(['政府拨款', '专利收入', '个人财产', '企业捐赠'], [2],
              why: '诺贝尔在遗嘱中把自己的财产作为基金，用收益设立奖项。')
          .knowledge('诺贝尔奖'))
      .question(QuestionBuilder('诺贝尔奖的颁发日期是每年的', QuestionType.singleChoice)
          .choice(['12 月 10 日', '1 月 1 日', '5 月 4 日', '10 月 1 日'], [0],
              why: '诺贝尔逝世纪念日 12 月 10 日定为颁奖日。')
          .knowledge('诺贝尔奖'))
      .build(),

  ExperimentBuilder(
    id: 'mod-electromagnetic-induction',
    title: '法拉第与电磁感应',
    subtitle: '穿过磁环的磁通量变化如何产生电流',
    subject: Subject.science,
    stage: GradeStage.senior,
    moduleId: 'sci-modern',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9, 10, 11])
      .duration(25)
      .goal('理解磁通量变化产生感应电流')
      .goal('知道感应电流的方向遵循楞次定律')
      .goal('了解发电机与电磁感应现象的关系')
      .apparatus('线圈')
      .apparatus('条形磁铁')
      .apparatus('灵敏电流计')
      .model(() => TimelineModel(const [
          ('1831 年，法拉第发现电磁感应', '法拉第把磁铁插入线圈，灵敏电流计指针发生偏转，电流由此被发现。'),
          ('1832 年，亨利发现电磁感应', '亨利的实验与法拉第几乎同时完成，亨利定律由此得名。'),
          ('1831 年，雅可比与韦伯制成发电机', '利用电磁感应把机械能转化为电能，人类进入电气时代。'),
          ('1845 年，楞次提出感应定律', '楞次指出感应电流的磁场总是阻碍引起它的磁通量变化，感应电动势得以定量描述。'),
        ]))
      .step(StepBuilder('读法拉第的发现', '推进到第一个节点。')
          .when('index', 1.0))
      .step(StepBuilder('读亨利的发现', '推进到第二个节点，看同一现象被独立发现。')
          .when('index', 2.0))
      .step(StepBuilder('联系发电机', '推进到第三个节点，把实验和工业应用连起来。')
          .when('index', 3.0))
      .step(StepBuilder('理解楞次定律', '推进到最后一个节点。')
          .when('index', 4.0))
      .question(QuestionBuilder('产生感应电流的条件是', QuestionType.singleChoice)
          .choice(['线圈中有电流', '穿过线圈的磁通量发生变化',
            '磁铁必须靠近', '电路必须闭合'], [1],
              why: '只有磁通量变化才会在闭合回路中产生感应电流。')
          .knowledge('电磁感应'))
      .question(QuestionBuilder('楞次定律描述的是', QuestionType.singleChoice)
          .choice(['感应电流的方向', '感应电流的大小', '电阻的大小', '磁铁的吸力'], [0],
              why: '楞次定律指出感应电流的磁场总是阻碍引起它的磁通量变化，因而决定了方向。')
          .knowledge('楞次定律'))
      .build(),

  // ───────────────────── 综合科学 ─────────────────────
  ExperimentBuilder(
    id: 'gen-energy-conversion',
    title: '能量的转化与损失',
    subtitle: '算一算能量在传递中有多少变成了内能',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-general',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解能量既不会凭空产生也不会凭空消失')
      .goal('会按效率计算有用能量')
      .goal('认识提高能源利用率的意义')
      .apparatus('能量流程图')
      .model(() => ParamCalcModel(
            params: [
              (key: 'input', label: '输入能量', value: 100, min: 10, max: 500, unit: 'J'),
              (key: 'eff', label: '转换效率', value: 60, min: 10, max: 100, unit: '%'),
            ],
            template: (p) {
              final i = p['input']!;
              final e = p['eff']! / 100;
              return {
                '输入能量': i,
                '有用能量': i * e,
                '转为内能': i * (1 - e),
                '效率': e * 100,
              };
            },
            formula: '有用能量 = 输入能量 × 效率',
            conclusion: '输入 {输入能量} J 能量，真正被利用的是 {有用能量} J，'
                '其余 {转为内能} J 转化为内能散失掉',
          ))
      .step(StepBuilder('设定基准', '把输入能量调到 100 J、效率 60%。')
          .whenAll([('输入能量', 100.0), ('效率', 60.0)]))
      .step(StepBuilder('提高效率', '把效率调到 90%，观察有用能量的变化。')
          .when('效率', 90.0))
      .step(StepBuilder('对比损失', '读取转为内能的数值，思考它去了哪里。')
          .atLeast('转为内能', 9.0))
      .question(QuestionBuilder('能量守恒定律指出', QuestionType.singleChoice)
          .choice(['能量会越用越多', '能量可以凭空消失', '能量既不能凭空产生也不能凭空消失',
            '能量只存在于电能'], [2],
              why: '能量总量不变，只是在转化过程中有一部分转化为内能散失到环境中。')
          .knowledge('能量守恒'))
      .question(QuestionBuilder('某装置输入 200 J 能量，效率为 40%，有用能量是', QuestionType.numeric)
          .numeric('80', tol: 0.01,
              why: '有用能量 = 200 J × 40% = 80 J。')
          .knowledge('效率'))
      .build(),

  ExperimentBuilder(
    id: 'gen-simple-machines',
    title: '简单机械：省力还是费力',
    subtitle: '比较杠杆、滑轮与斜面的效果',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-general',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解省力机械省力但费距离')
      .goal('会计算动力与动力臂的关系')
      .goal('认识机械效率总是小于 100%')
      .apparatus('杠杆')
      .apparatus('定滑轮')
      .apparatus('斜面')
      .model(() => ParamCalcModel(
            params: [
              (key: 'load', label: '物重', value: 120, min: 20, max: 500, unit: 'N'),
              (key: 'arm', label: '动力臂', value: 2, min: 0.5, max: 6, unit: 'm'),
              (key: 'loadArm', label: '阻力臂', value: 1, min: 0.5, max: 6, unit: 'm'),
            ],
            template: (p) {
              final l = p['load']!;
              final a = p['arm']!;
              final b = p['loadArm']!;
              final f = l * b / a;
              return {
                '物重': l,
                '动力臂': a,
                '阻力臂': b,
                '所需动力': f,
                '省力倍数': a / b,
                '机械效率': 85,
              };
            },
            formula: 'F · L₁ = F₂ · L₂',
            conclusion: '物重 {物重} N、阻力臂 {阻力臂} m 时，需要动力约 {所需动力} N',
          ))
      .step(StepBuilder('设定条件', '把物重调到 120 N、动力臂 2 m、阻力臂 1 m。')
          .whenAll([('物重', 120.0), ('动力臂', 2.0)]))
      .step(StepBuilder('减小动力臂', '把动力臂调到 1 m，体会费力。')
          .when('动力臂', 1.0))
      .step(StepBuilder('放大动力臂', '把动力臂调到 4 m，体会省力。')
          .when('动力臂', 4.0))
      .question(QuestionBuilder('使用省力机械时', QuestionType.singleChoice)
          .choice(['既省力又省距离', '省力但费距离', '费力但省距离', '既费力又费距离'], [1],
              why: '任何机械都不能省功，省力必然要多移动距离。')
          .knowledge('简单机械'))
      .question(QuestionBuilder('杠杆平衡条件是', QuestionType.singleChoice)
          .choice(['动力 = 阻力', '动力 × 动力臂 = 阻力 × 阻力臂',
            '动力臂 = 阻力臂', '动力臂 + 阻力臂 = 杠杆长'], [1],
              why: '杠杆平衡条件是动力与动力臂的乘积等于阻力与阻力臂的乘积。')
          .knowledge('杠杆'))
      .build(),

  ExperimentBuilder(
    id: 'gen-density-layers',
    title: '密度与分层',
    subtitle: '把不同液体倒在一起，观察谁在上层',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-general',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('会测量液体密度')
      .goal('理解密度是物质的特性')
      .goal('会用密度判断分层顺序')
      .apparatus('量筒')
      .apparatus('天平')
      .apparatus('细长玻璃管')
      .model(DensityModel.new)
      .step(StepBuilder('测量体积', '把液体体积调到 50 mL。')
          .when('v', 50.0))
      .step(StepBuilder('测量质量', '把质量调到 45 g，算出密度。')
          .when('m', 45.0))
      .step(StepBuilder('加大质量', '把质量调到 80 g，观察密度是否改变。')
          .when('m', 80.0))
      .question(QuestionBuilder('密度是物质的什么特性', QuestionType.singleChoice)
          .choice(['物理属性', '化学性质', '状态', '颜色'], [0],
              why: '密度是物质的一种物理属性，同种物质在同一状态下密度不变。')
          .knowledge('密度'))
      .question(QuestionBuilder('质量 54 g、体积 20 mL 的液体密度是', QuestionType.numeric)
          .numeric('2.7', tol: 0.05,
              why: 'ρ = m/V = 54 g ÷ 20 mL = 2.7 g/cm³。')
          .knowledge('密度计算'))
      .build(),

  // ───────────────────── 家庭与生活科学 ─────────────────────
  ExperimentBuilder(
    id: 'life-fiber-identify',
    title: '怎样分辨衣料纤维',
    subtitle: '看燃烧现象，鉴别棉、麻、毛与化纤',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-life',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('认识天然纤维与合成纤维的差别')
      .goal('会用燃烧现象初步鉴别材料')
      .goal('建立材料安全意识')
      .apparatus('坩埚钳')
      .apparatus('火柴')
      .apparatus('棉线与化纤线')
      .model(MaterialBurnModel.new)
      .step(StepBuilder('鉴别棉', '把材料切换到棉，观察火焰颜色与灰烬。')
          .when('material', 0.0))
      .step(StepBuilder('鉴别涤纶', '把材料切换到涤纶，观察熔缩成珠的现象。')
          .when('material', 3.0))
      .step(StepBuilder('对比塑料', '把材料切换到塑料，比较它与涤纶的异同。')
          .when('material', 4.0))
      .question(QuestionBuilder('涤纶燃烧时的典型现象是', QuestionType.singleChoice)
          .choice(['灰烬细灰无熔珠', '熔缩成光亮小球并有甜腻气味',
            '燃烧时有烧毛发味道', '完全不能燃烧'], [1],
              why: '涤纶是合成纤维，燃烧时熔融并迅速收缩成珠，同时释放特殊气味。')
          .knowledge('纤维鉴别'))
      .question(QuestionBuilder('羊毛燃烧时的气味是', QuestionType.singleChoice)
          .choice(['烧纸的味道', '烧毛发的味道', '甜腻的味道', '刺鼻的味道'], [1],
              why: '羊毛的主要成分是蛋白质，燃烧有烧毛发的气味，灰烬黑色结块。')
          .knowledge('纤维鉴别'))
      .build(),

  ExperimentBuilder(
    id: 'life-kitchen-chemistry',
    title: '厨房里的化学',
    subtitle: '小苏打和醋相遇会发生什么',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-life',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('认识碳酸氢钠受热或与酸反应的变化')
      .goal('会用指示剂检验酸碱性')
      .goal('理解化学变化有新物质生成')
      .apparatus('小苏打')
      .apparatus('白醋')
      .apparatus('紫色石蕊试液')
      .model(() => ParamCalcModel(
            params: [
              (key: 'baking', label: '小苏打质量', value: 5, min: 1, max: 20, unit: 'g'),
              (key: 'vinegar', label: '白醋体积', value: 20, min: 5, max: 100, unit: 'mL'),
            ],
            template: (p) {
              final n = p['baking']! / 84; // mol NaHCO₃
              final a = p['vinegar']! / 1000 * 1.0; // 近似醋酸 mol
              final react = n < a ? n : a;
              return {
                '小苏打质量': p['baking']!,
                '白醋体积': p['vinegar']!,
                '二氧化碳质量': react * 44,
                '剩余醋酸': a - react,
                '总质量': p['baking']! + p['vinegar']!,
              };
            },
            formula: 'NaHCO₃ + CH3COOH → CH₃COONa + H₂O + CO₂↑',
            conclusion: '小苏打 {小苏打质量} g 与 {白醋体积} mL 白醋反应，'
                '生成二氧化碳约 {二氧化碳质量} g',
          ))
      .step(StepBuilder('取少量小苏打', '把小苏打质量调到 5 g。')
          .when('小苏打质量', 5.0))
      .step(StepBuilder('加入白醋', '把白醋体积调到 20 mL，观察气泡。')
          .when('白醋体积', 20.0))
      .step(StepBuilder('加大白醋', '把白醋加到 60 mL，观察二氧化碳产量是否继续增加。')
          .when('白醋体积', 60.0))
      .question(QuestionBuilder('小苏打与白醋反应生成的气体是', QuestionType.singleChoice)
          .choice(['氧气', '二氧化碳', '氢气', '氮气'], [1],
              why: '碳酸氢钠与醋酸反应生成乙酸钠、水和二氧化碳。')
          .knowledge('家庭化学'))
      .question(QuestionBuilder('小苏打属于', QuestionType.singleChoice)
          .choice(['碱', '盐', '酸', '氧化物'], [1],
              why: '碳酸氢钠由钠离子和碳酸氢根离子构成，属于盐。')
          .knowledge('物质的分类'))
      .build(),

  ExperimentBuilder(
    id: 'life-heat-balance',
    title: '保温与散热',
    subtitle: '比较不同材质的保温效果',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-life',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('理解热传递的三种方式')
      .goal('会比较不同材料的导热性能')
      .goal('能解释保温杯的设计原理')
      .apparatus('保温杯')
      .apparatus('温度计')
      .apparatus('三种材质杯')
      .model(() => ParamCalcModel(
            params: [
              (key: 'start', label: '初始温度', value: 90, min: 30, max: 100, unit: '℃'),
              (key: 'minutes', label: '放置时间', value: 20, min: 5, max: 120, unit: 'min'),
              (key: 'k', label: '散热系数', value: 0.8, min: 0.1, max: 3, unit: ''),
            ],
            template: (p) {
              final t0 = p['start']!;
              final t = p['minutes']!;
              final k = p['k']!;
              final t1 = t0 - (t0 - 20) * (1 - math.exp(-k * t / 60));
              return {
                '初始温度': t0,
                '放置时间': t,
                '散热系数': k,
                '当前温度': t1,
                '温降': t0 - t1,
              };
            },
            formula: '牛顿冷却定律：温降速率与温差成正比',
            conclusion: '放置 {放置时间} 分钟后温度降到约 {当前温度} ℃，共温降 {温降} ℃',
          ))
      .step(StepBuilder('设定初始温度', '把初始温度调到 90 ℃。')
          .when('初始温度', 90.0))
      .step(StepBuilder('模拟保温良好', '把散热系数调到 0.2，温度降得慢。')
          .when('散热系数', 0.2))
      .step(StepBuilder('模拟散热快', '把散热系数调到 2，观察温度迅速下降。')
          .when('散热系数', 2.0))
      .question(QuestionBuilder('保温杯能保温的主要原因是', QuestionType.singleChoice)
          .choice(['杯壁很厚', '减少热传递', '杯子是黑色的', '水本身不散热'], [1],
              why: '保温杯通过真空隔层和反射层，减少了传导、对流和辐射三种热传递。')
          .knowledge('热传递'))
      .question(QuestionBuilder('热的传递方式有', QuestionType.multipleChoice)
          .multi(['传导', '对流', '辐射', '蒸发'], [0, 1, 2],
              why: '热传递的三种方式是传导、对流和辐射，蒸发是汽化过程。')
          .knowledge('热传递方式'))
      .build(),

  // ───────────────────── 体育运动科学 ─────────────────────
  ExperimentBuilder(
    id: 'sport-energy',
    title: '运动时身体消耗了多少能量',
    subtitle: '从体重、速度和时长估算消耗的热量',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-sport',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('理解功率是做功快慢的量度')
      .goal('会估算运动中的能量消耗')
      .goal('养成规律运动的习惯')
      .apparatus('跑步机')
      .apparatus('心率带')
      .model(SportEnergyModel.new)
      .step(StepBuilder('设定体重', '把体重调到 60 kg。')
          .when('mass', 60.0))
      .step(StepBuilder('提高速度', '把速度调到 8 m/s，观察功率读数。')
          .when('speed', 8.0))
      .step(StepBuilder('延长时长', '把时长调到 60 分钟，计算总消耗。')
          .when('minutes', 60.0))
      .question(QuestionBuilder('运动功率越大，说明', QuestionType.singleChoice)
          .choice(['做功越多', '做功越快', '消耗的能量越少', '体重越大'], [1],
              why: '功率表示做功的快慢，功率大表示相同时间内做功多。')
          .knowledge('功率'))
      .question(QuestionBuilder('在其他条件相同时，把跑步速度提高到原来的 2 倍，功率约变为', QuestionType.singleChoice)
          .choice(['2 倍', '3 倍', '4 倍', '不变'], [2],
              why: 'P ∝ mv²，速度翻倍则功率约变为 4 倍，这也是运动损伤风险上升的原因。')
          .knowledge('运动能量'))
      .build(),

  ExperimentBuilder(
    id: 'sport-jump',
    title: '跳远：动量与腾空时间',
    subtitle: '起跳速度与腾空时间怎样决定成绩',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-sport',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('用自由落体规律估算腾空时间')
      .goal('理解起跳速度与成绩的关系')
      .goal('认识起跳角度对成绩的影响')
      .apparatus('跳远沙坑')
      .apparatus('卷尺')
      .model(() => ParamCalcModel(
            params: [
              (key: 'v', label: '起跳水平速度', value: 5, min: 2, max: 10, unit: 'm/s'),
              (key: 'angle', label: '起跳角度', value: 45, min: 20, max: 70, unit: '°'),
              (key: 'height', label: '起跳高度', value: 0.4, min: 0, max: 1.2, unit: 'm'),
            ],
            template: (p) {
              final v = p['v']!;
              final a = p['angle']! * math.pi / 180;
              final h = p['height']!;
              final vy = v * math.sin(a);
              final t = (vy + math.sqrt(vy * vy + 2 * 9.8 * h)) / 9.8;
              final range = v * math.cos(a) * t;
              return {
                '起跳速度': v,
                '起跳角度': p['angle']!,
                '腾空时间': t,
                '跳远距离': range,
                '重心高度': h,
              };
            },
            formula: '竖直方向自由落体，水平方向匀速运动',
            conclusion: '起跳速度 {起跳速度} m/s、角度 {起跳角度}° 时，'
                '腾空 {腾空时间} s，跳远距离约 {跳远距离} m',
          ))
      .step(StepBuilder('设定起跳速度', '把起跳速度调到 5 m/s。')
          .when('起跳速度', 5.0))
      .step(StepBuilder('调整角度', '把角度调到 45°，观察距离变化。')
          .when('起跳角度', 45.0))
      .step(StepBuilder('提高速度', '把速度调到 8 m/s，比较距离提升幅度。')
          .when('起跳速度', 8.0))
      .question(QuestionBuilder('在其他条件不变时，起跳速度提高一倍，跳远距离约变为', QuestionType.singleChoice)
          .choice(['一倍', '两倍', '四倍', '不变'], [0],
              why: '在角度与高度不变时腾空时间不变，距离与水平速度成正比。')
          .knowledge('平抛运动'))
      .question(QuestionBuilder('跳远中人在空中水平方向', QuestionType.singleChoice)
          .choice(['做匀加速运动', '做匀速运动', '保持静止', '先加速后减速'], [1],
              why: '忽略空气阻力时，水平方向不受力，做匀速直线运动。')
          .knowledge('平抛运动'))
      .build(),

  ExperimentBuilder(
    id: 'sport-friction',
    title: '运动鞋与地面之间的摩擦',
    subtitle: '摩擦力如何影响起跑和刹车',
    subject: Subject.science,
    stage: GradeStage.junior,
    moduleId: 'sci-sport',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('理解滑动摩擦力与压力、正压力的关系')
      .goal('知道动摩擦因数越大越防滑')
      .goal('能解释鞋底花纹的作用')
      .apparatus('磅秤')
      .apparatus('测力计')
      .apparatus('不同鞋底')
      .model(() => ParamCalcModel(
            params: [
              (key: 'mass', label: '压力', value: 600, min: 100, max: 1200, unit: 'N'),
              (key: 'mu', label: '动摩擦因数', value: 0.4, min: 0.05, max: 1.2, unit: ''),
            ],
            template: (p) {
              final n = p['mass']!;
              final mu = p['mu']!;
              return {
                '压力': n,
                '动摩擦因数': mu,
                '滑动摩擦力': mu * n,
                '最大静摩擦力': mu * n * 1.2,
              };
            },
            formula: 'f = μN',
            conclusion: '压力 {压力} N、动摩擦因数 {动摩擦因数} 时，'
                '滑动摩擦力约 {滑动摩擦力} N',
          ))
      .step(StepBuilder('设定压力', '把压力调到 600 N。')
          .when('压力', 600.0))
      .step(StepBuilder('选择鞋底', '把动摩擦因数调到 0.8，模拟防滑鞋底。')
          .when('动摩擦因数', 0.8))
      .step(StepBuilder('增大压力', '把压力调到 1000 N，观察摩擦力如何变化。')
          .when('压力', 1000.0))
      .question(QuestionBuilder('滑动摩擦力的大小与压力', QuestionType.singleChoice)
          .choice(['无关', '成正比', '成反比', '成平方关系'], [1],
              why: '在接触面粗糙程度相同时，滑动摩擦力与压力成正比。')
          .knowledge('滑动摩擦'))
      .question(QuestionBuilder('鞋底做花纹是为了', QuestionType.singleChoice)
          .choice(['更美观', '增大接触面的粗糙程度', '减小质量', '增大弹性'], [1],
              why: '花纹增大了接触面的粗糙程度，增大摩擦力，防止打滑。')
          .knowledge('摩擦力的应用'))
      .build(),
];
