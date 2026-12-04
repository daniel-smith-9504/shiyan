import '../domain/models.dart';
import '../engine/models/core_lab.dart';
import '../engine/models/misc.dart';
import 'builders.dart';

/// 初高中核心学科补充实验：物理（声现象）、生物（结构与生理）、化学（反应类型）
final List<Experiment> coreSubjectExperiments = [
  // ───────────────────── 初中物理：声现象 ─────────────────────
  ExperimentBuilder(
    id: 'phy-sound-produce',
    title: '声音是怎样产生的',
    subtitle: '振动产生声音，真空不能传声',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-sound',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('知道声音由物体振动产生')
      .goal('理解声音传播需要介质，真空不能传声')
      .goal('比较声音在不同介质中的传播速度')
      .apparatus('音叉')
      .apparatus('橡胶锤')
      .apparatus('真空罩')
      .apparatus('水槽')
      .model(SoundGenerateModel.new)
      .step(StepBuilder('敲击音叉', '把振动频率调到 200 Hz，观察音叉的振动与声音。')
          .when('freq', 200.0))
      .step(StepBuilder('提高频率', '把频率调到 1000 Hz，感受音调变高。')
          .when('freq', 1000.0))
      .step(StepBuilder('换介质', '把传播介质切换到固体，观察声速读数的变化。')
          .when('medium', 2.0))
      .step(StepBuilder('抽成真空', '把介质切换到真空，观察声音是否还能传到听者。')
          .when('medium', 3.0))
      .question(QuestionBuilder('声音是由物体的什么产生的', QuestionType.singleChoice)
          .choice(['受热', '振动', '发光', '摩擦'], [1],
              why: '一切发声的物体都在振动，振动停止发声也停止。')
          .knowledge('声音的产生'))
      .question(QuestionBuilder('下列关于声音传播的说法正确的是', QuestionType.multipleChoice)
          .multi(['真空可以传声', '固体比气体传声快', '声音传播需要介质', '声音在真空中传播最快'], [1, 2],
              why: '真空不能传声；一般来说固体传声最快、气体最慢。')
          .knowledge('声音的传播'))
      .question(QuestionBuilder('把音叉放入真空罩中，音叉仍在振动但听不到声音，原因是', QuestionType.singleChoice)
          .choice(['真空隔音效果好', '真空不能传声', '音叉停止振动', '声音被水吸走'], [1],
              why: '声音的传播需要介质，真空中没有介质可以传递声波。')
          .knowledge('声音的传播'))
      .build(),

  ExperimentBuilder(
    id: 'phy-sound-echo',
    title: '回声测距',
    subtitle: '利用回声测量障碍物的距离',
    subject: Subject.physics,
    stage: GradeStage.junior,
    moduleId: 'phy-sound',
    kind: ExperimentKind.measure,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解回声是声音被反射形成的')
      .goal('会用 s = vt / 2 计算距离')
      .goal('知道人耳分辨回声的最短时间约为 0.1 s')
      .apparatus('声源')
      .apparatus('高墙或山壁')
      .apparatus('秒表')
      .apparatus('温度计')
      .model(EchoRangingModel.new)
      .step(StepBuilder('设定距离', '把障碍物距离调到 34 m，读出往返时间。')
          .when('distance', 34.0))
      .step(StepBuilder('提高温度', '把温度调到 30 ℃，观察声速与往返时间的变化。')
          .when('temp', 30.0))
      .step(StepBuilder('拉远障碍物', '把距离调到 100 m，比较往返时间。')
          .when('distance', 100.0))
      .question(QuestionBuilder('声波从声源到障碍物再返回，走过的路程是', QuestionType.singleChoice)
          .choice(['s', '2s', 's/2', '4s'], [1],
              why: '回声是声音沿原路返回的，所以总路程是 2s。')
          .knowledge('回声测距'))
      .question(QuestionBuilder('人耳能把回声与原声分辨开的最短时间是 0.1 s，此时障碍物至少距离声源', QuestionType.numeric)
          .numeric('17', tol: 0.05,
              why: '20 ℃ 时声速约 340 m/s，s = vt / 2 = 340 × 0.1 ÷ 2 = 17 m。')
          .knowledge('回声测距'))
      .question(QuestionBuilder('气温升高时，空气中声速变大。', QuestionType.trueFalse)
          .judge(true, why: '空气温度越高，分子运动越快，传声越快。')
          .knowledge('声音的传播'))
      .build(),

  // ───────────────────── 初中生物 ─────────────────────
  ExperimentBuilder(
    id: 'bio-jr-seed',
    title: '种子的结构与萌发',
    subtitle: '拆开种子看看里面有什么',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-cell',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('认识种子的种皮和胚')
      .goal('知道胚是种子发育成幼苗的主要部分')
      .goal('掌握种子萌发的三个外界条件')
      .apparatus('放大镜')
      .apparatus('菜豆种子')
      .apparatus('解剖刀')
      .apparatus('培养皿')
      .model(SeedGerminationModel.new)
      .step(StepBuilder('解剖种子', '剥开种皮，观察里面的胚。')
          .when('water', 60.0))
      .step(StepBuilder('降低温度', '把温度调到 5 ℃，观察萌发速率的变化。')
          .when('temp', 5.0))
      .step(StepBuilder('恢复正常温度', '把温度调回 25 ℃。')
          .when('temp', 25.0))
      .step(StepBuilder('缺少空气', '把空气供应降到 0，观察种子是否还能萌发。')
          .when('air', 0.0))
      .question(QuestionBuilder('种子萌发的外界条件是', QuestionType.multipleChoice)
          .multi(['适量的水分', '充足的光照', '充足的空气', '适宜的温度'], [0, 2, 3],
              why: '种子萌发不需要光，需要适量的水分、充足的空气和适宜的温度。')
          .knowledge('种子萌发'))
      .question(QuestionBuilder('种子里发育成幼苗的主要部分是', QuestionType.singleChoice)
          .choice(['种皮', '胚', '果皮', '胚乳'], [1],
              why: '胚包括胚芽、胚轴、胚根和子叶，是种子的主要部分。')
          .knowledge('种子的结构'))
      .question(QuestionBuilder('种子萌发时，子叶的作用是', QuestionType.singleChoice)
          .choice(['提供营养', '进行光合作用', '保护胚', '运输水分'], [0],
              why: '双子叶植物的子叶在幼苗形成前储存并提供营养物质。')
          .knowledge('种子的结构'))
      .build(),

  ExperimentBuilder(
    id: 'bio-jr-blood',
    title: '血液与血液循环',
    subtitle: '算一算心脏一分钟泵出多少血',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道血液由血浆、红细胞、白细胞和血小板组成')
      .goal('会用心率和每搏输出量计算血流量')
      .goal('理解红细胞运输氧的功能')
      .apparatus('显微镜')
      .apparatus('血涂片')
      .apparatus('压脉计')
      .apparatus('听诊器')
      .model(BloodCirculationModel.new)
      .step(StepBuilder('记录心率', '把心率调到 72 次/分。')
          .when('heartRate', 72.0))
      .step(StepBuilder('读每搏输出量', '把每搏输出量调到 70 mL，算出每分钟泵血量。')
          .when('stroke', 70.0))
      .step(StepBuilder('运动后心率', '把心率调到 120 次/分，比较每分钟泵血量。')
          .when('heartRate', 120.0))
      .question(QuestionBuilder('血液的组成不包括', QuestionType.singleChoice)
          .choice(['血浆', '红细胞', '白细胞', '血小板和淋巴'], [3],
              why: '血液由血浆、红细胞、白细胞和血小板四种成分组成。')
          .knowledge('血液的组成'))
      .question(QuestionBuilder('心率 75 次/分、每搏输出量 80 mL，一分钟泵血', QuestionType.numeric)
          .numeric('6', tol: 0.05,
              why: '75 × 80 = 6000 mL = 6 L。')
          .knowledge('血流量'))
      .question(QuestionBuilder('红细胞的主要作用是', QuestionType.singleChoice)
          .choice(['运输氧和部分二氧化碳', '吞噬病菌', '加速凝血', '运送养料'], [0],
              why: '红细胞富含血红蛋白，是运输氧的主要载体；白细胞吞噬病菌，血小板止血凝血。')
          .knowledge('血液的组成'))
      .question(QuestionBuilder('运动时心率加快、心输出量增大，是为了给身体各器官运送更多氧气和营养物质。', QuestionType.trueFalse)
          .judge(true, why: '运动时耗氧量增加，心脏通过加快跳动和增大每搏输出量来满足需要。')
          .knowledge('血液循环'))
      .build(),

  ExperimentBuilder(
    id: 'bio-jr-food-chain',
    title: '食物链与能量流动',
    subtitle: '一条食物链上的能量是怎么递减的',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.analyze,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('会画出简单的食物链')
      .goal('知道食物链的起点必须是生产者')
      .goal('理解能量沿食物链逐级递减')
      .apparatus('生态瓶')
      .apparatus('标签卡')
      .apparatus('能量测算表')
      .model(FoodChainModel.new)
      .step(StepBuilder('设定输入', '把太阳能输入设为 100 kJ。')
          .when('sun', 100.0))
      .step(StepBuilder('拉长食物链', '把食物链长度调到 4 级，看链顶能量如何变化。')
          .when('length', 4.0))
      .step(StepBuilder('施加扰动', '把环境扰动调到 50%，观察各级能量如何下降。')
          .when('disturb', 50.0))
      .question(QuestionBuilder('食物链的起点必须是', QuestionType.singleChoice)
          .choice(['消费者', '生产者', '分解者', '病毒'], [1],
              why: '食物链必须从生产者开始，因为只有绿色植物等生产者能制造有机物。')
          .knowledge('食物链'))
      .question(QuestionBuilder('能量在食物链中的传递效率一般为', QuestionType.singleChoice)
          .choice(['10% ~ 20%', '50% ~ 60%', '80% 以上', '100%'], [0],
              why: '能量沿食物链逐级递减，相邻两个营养级之间的传递效率一般为 10%~20%。')
          .knowledge('能量流动'))
      .question(QuestionBuilder('在「草→兔→狼」这条食物链中，兔属于', QuestionType.singleChoice)
          .choice(['生产者', '初级消费者', '次级消费者', '分解者'], [1],
              why: '兔直接以草为食，是初级消费者；狼以兔为食，是次级消费者。')
          .knowledge('食物链'))
      .build(),

  ExperimentBuilder(
    id: 'bio-jr-immunity',
    title: '人体的三道防线',
    subtitle: '病原体入侵后，身体如何层层抵抗',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(30)
      .goal('知道人体有三道防线')
      .goal('区分第一、二道防线与第三道防线')
      .goal('理解接种疫苗能预防特定传染病')
      .apparatus('病原体培养皿')
      .apparatus('注射器')
      .apparatus('疫苗')
      .model(ImmunityModel.new)
      .step(StepBuilder('模拟病原体侵入', '把病原体数量调到 40。')
          .when('pathogen', 40.0))
      .step(StepBuilder('接种疫苗', '把抗体水平调到 80%，观察清除率的变化。')
          .when('vaccine', 80.0))
      .step(StepBuilder('增加病原体', '把病原体数量调到 100，比较两种情况下的残留量。')
          .when('pathogen', 100.0))
      .question(QuestionBuilder('人体第三道防线的特点是', QuestionType.singleChoice)
          .choice(['生来就有，只对特定病原体起作用', '生来就有，对所有病原体都起作用',
            '后天产生的，只对特定病原体起作用', '与免疫无关'], [2],
              why: '第三道防线由免疫细胞和抗体组成，产生较慢但具有特异性。')
          .knowledge('免疫与防线'))
      .question(QuestionBuilder('皮肤和黏膜属于人体的第几道防线', QuestionType.singleChoice)
          .choice(['第一道', '第二道', '第三道', '不属于防线'], [0],
              why: '皮肤和黏膜分隔外界与人体内部，是第一道防线。')
          .knowledge('免疫与防线'))
      .question(QuestionBuilder('接种疫苗后，人体内产生了相应的抗体。', QuestionType.trueFalse)
          .judge(true, why: '疫苗刺激机体产生抗体和记忆细胞，从而预防相应的传染病。')
          .knowledge('免疫与防线'))
      .build(),

  // ───────────────────── 初中化学 ─────────────────────
  ExperimentBuilder(
    id: 'chem-jr-reaction-type',
    title: '化学反应的基本类型',
    subtitle: '化合、分解、置换、复分解四种类型',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-reaction',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9])
      .duration(25)
      .goal('记住四种基本反应类型的定义')
      .goal('会判断一个反应属于哪种类型')
      .goal('理解氧化还原反应不属于基本反应类型')
      .apparatus('反应方程式卡片')
      .apparatus('元素样品模型')
      .model(ReactionTypeModel.new)
      .step(StepBuilder('判断化合反应', '把类型切换到化合反应，读出它的特点。')
          .when('type', 0.0))
      .step(StepBuilder('判断分解反应', '把类型切换到分解反应。')
          .when('type', 1.0))
      .step(StepBuilder('判断置换反应', '把类型切换到置换反应，注意产物有两种。')
          .when('type', 2.0))
      .step(StepBuilder('判断复分解反应', '把类型切换到复分解反应。')
          .when('type', 3.0))
      .question(QuestionBuilder('「CaO + H₂O → Ca(OH)₂」属于', QuestionType.singleChoice)
          .choice(['化合反应', '分解反应', '置换反应', '复分解反应'], [0],
              why: '两种物质反应生成一种物质，属于化合反应。')
          .knowledge('基本反应类型'))
      .question(QuestionBuilder('「2H₂O → 2H₂↑ + O₂↑」属于', QuestionType.singleChoice)
          .choice(['化合反应', '分解反应', '置换反应', '复分解反应'], [1],
              why: '一种反应物生成两种或两种以上其他物质，属于分解反应。')
          .knowledge('基本反应类型'))
      .question(QuestionBuilder('「Fe + CuSO₄ → FeSO₄ + Cu」属于', QuestionType.singleChoice)
          .choice(['化合反应', '分解反应', '置换反应', '复分解反应'], [2],
              why: '一种单质与一种化合物反应生成另一种单质和另一种化合物，属于置换反应。')
          .knowledge('基本反应类型'))
      .question(QuestionBuilder('下列反应属于复分解反应的是', QuestionType.singleChoice)
          .choice(['2H₂ + O₂ → 2H₂O', 'CaCO₃ → CaO + CO₂↑',
            'HCl + NaOH → NaCl + H₂O', 'C + O₂ → CO₂'], [2],
              why: '两种化合物互相交换成分生成另外两种化合物，是复分解反应。')
          .knowledge('基本反应类型'))
      .question(QuestionBuilder('有单质参加的反应一定是置换反应。', QuestionType.trueFalse)
          .judge(false,
              why: '如 2H₂ + O₂ → 2H₂O 有单质参加但属于化合反应。'
                  '是否属于置换反应要看产物是不是「单质 + 化合物」。')
          .knowledge('基本反应类型'))
      .build(),

  ExperimentBuilder(
    id: 'chem-jr-solution-mass',
    title: '溶质质量分数的计算',
    subtitle: '配制一定质量分数的溶液',
    subject: Subject.chemistry,
    stage: GradeStage.junior,
    moduleId: 'chem-matter',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(30)
      .goal('掌握溶质质量分数的计算公式')
      .goal('会算配制一定质量分数溶液所需的溶质质量')
      .goal('会算稀释前后溶质的质量不变')
      .apparatus('托盘天平')
      .apparatus('量筒')
      .apparatus('烧杯')
      .apparatus('玻璃棒')
      .model(() => ParamCalcModel(
            params: [
              (key: 'solute', label: '溶质质量', value: 50, min: 5, max: 300, unit: 'g'),
              (key: 'water', label: '水的质量', value: 200, min: 20, max: 600, unit: 'g'),
            ],
            template: (p) {
              final s = p['solute']!;
              final w = p['water']!;
              final total = s + w;
              final fraction = total == 0 ? 0.0 : s / total * 100;
              // 稀释到 20% 需要多少水
              final needWater = fraction >= 20 ? 0.0 : s / 0.2 - total;
              return {
                '溶质质量': s,
                '水的质量': w,
                '溶液质量': total,
                '溶质质量分数': fraction,
                '稀释到百分之二十需加水': needWater,
              };
            },
            formula: '溶质质量分数 = 溶质质量 ÷ 溶液质量 × 100%',
            conclusion: '溶液质量 {溶液质量} g，其中溶质 {溶质质量} g，'
                '质量分数为 {溶质质量分数}%',
          ))
      .step(StepBuilder('称取溶质', '把溶质质量调到 50 g。')
          .when('溶质质量', 50.0))
      .step(StepBuilder('量取水', '把水的质量调到 200 g，算出质量分数。')
          .when('水的质量', 200.0))
      .step(StepBuilder('减小溶质', '把溶质质量降到 10 g，比较质量分数变化。')
          .when('溶质质量', 10.0))
      .question(QuestionBuilder('用 50 g 氯化钠和 200 g 水配成的溶液中，溶质质量分数是', QuestionType.numeric)
          .numeric('20', tol: 0.02,
              why: '溶液质量 = 50 + 200 = 250 g，质量分数 = 50 ÷ 250 = 20%。')
          .knowledge('质量分数'))
      .question(QuestionBuilder('把 50 g 溶质和 200 g 水配成的溶液稀释到 10%，需要加水', QuestionType.numeric)
          .numeric('300', tol: 0.05,
              why: '溶液质量 = 50 ÷ 10% = 500 g，需加水 500 − 250 = 300 g。')
          .knowledge('质量分数'))
      .question(QuestionBuilder('加水稀释前后，溶液中溶质的质量不变。', QuestionType.trueFalse)
          .judge(true, why: '稀释只是增加溶剂，溶质的质量并没有改变，只是质量分数变小。')
          .knowledge('质量分数'))
      .build(),
];
