import '../domain/models.dart';
import '../engine/models/bio_more.dart';
import '../engine/models/bio_sim.dart';
import '../engine/models/bio_tech_batch3.dart';
import 'builders.dart';

/// 生物实验室（初中补充）：补齐人教版七上～八下的空缺章节
final List<Experiment> biologyJuniorExperiments = [
  // ───────────── 光合作用 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-photosynthesis',
    title: '光合作用的条件',
    subtitle: '改变光照与二氧化碳浓度，观察氧气积累的快慢',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(30)
      .goal('知道光是光合作用的必要条件')
      .goal('理解二氧化碳浓度对光合作用的影响')
      .apparatus('天竺葵')
      .apparatus('黑纸片')
      .apparatus('碘液')
      .model(PhotosynthesisModel.new)
      .step(StepBuilder('给足光照', '把光照强度调到 80%，观察植物开始积累氧气。')
          .when('light', 0.8))
      .step(StepBuilder('观察净光合速率', '光合作用强度大于呼吸作用，净光合速率为正。')
          .atLeast('net', 3.0))
      .step(StepBuilder('移到暗处', '把光照降到 20%，净光合速率变成负值，说明植物在消耗氧气。')
          .atMost('net', 0.0))
      .question(QuestionBuilder('光合作用的原料是', QuestionType.singleChoice)
          .choice(['二氧化碳和水', '氧气和水', '有机物和氧气', '二氧化碳和氧气'], [0],
              why: '光合作用以二氧化碳和水为原料，生成有机物和氧气。')
          .knowledge('光合作用'))
      .question(QuestionBuilder('光合作用的场所是', QuestionType.singleChoice)
          .choice(['线粒体', '叶绿体', '细胞核', '液泡'], [1],
              why: '光合作用在叶绿体中进行，叶绿体是光合作用的场所。')
          .knowledge('光合作用'))
      .question(QuestionBuilder('“绿叶在光下制造有机物”实验中，遮光部分的叶片滴加碘液后', QuestionType.singleChoice)
          .choice(['变蓝', '不变蓝', '变红', '变黑'], [1],
              why: '遮光部分没有进行光合作用，不产生淀粉，滴碘液后不变蓝。')
          .knowledge('光合作用'))
      .build(),

  // ───────────── 呼吸作用 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-respiration',
    title: '植物的呼吸作用',
    subtitle: '改变氧气供应，比较有氧呼吸与无氧呼吸',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(25)
      .goal('理解呼吸作用消耗氧气、释放能量')
      .goal('知道有氧呼吸比无氧呼吸释放的能量多')
      .apparatus('萌发的种子')
      .apparatus('保温瓶')
      .apparatus('温度计')
      .model(RespirationModel.new)
      .step(StepBuilder('提供充足氧气', '把氧气调到 12 g，让种子进行有氧呼吸。')
          .when('oxygen', 12.0))
      .step(StepBuilder('读出释放的能量', '2 g 葡萄糖有氧呼吸约释放 31.8 kJ 能量。')
          .atLeast('energy', 25.0))
      .step(StepBuilder('减少氧气', '把氧气降到 3 g，转为无氧呼吸，能量释放明显减少。')
          .atMost('energy', 10.0))
      .question(QuestionBuilder('呼吸作用的主要场所是', QuestionType.singleChoice)
          .choice(['叶绿体', '线粒体', '细胞核', '细胞壁'], [1],
              why: '线粒体是呼吸作用的主要场所，被称为细胞的“动力车间”。')
          .knowledge('呼吸作用'))
      .question(QuestionBuilder('呼吸作用消耗的气体是', QuestionType.singleChoice)
          .choice(['二氧化碳', '氧气', '氮气', '水蒸气'], [1],
              why: '呼吸作用消耗氧气，将有机物分解并释放能量。')
          .knowledge('呼吸作用'))
      .question(QuestionBuilder('关于呼吸作用，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['所有活细胞都能进行呼吸作用', '呼吸作用释放能量', '呼吸作用只在夜间进行', '呼吸作用产生二氧化碳'], [0, 1, 3],
              why: '呼吸作用昼夜不停，并不是只在夜间进行。')
          .knowledge('呼吸作用'))
      .build(),

  // ───────────── 蒸腾作用 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-transpiration',
    title: '植物的蒸腾作用',
    subtitle: '改变光照与湿度，观察蒸腾速率的变化',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(20)
      .goal('知道蒸腾作用的主要器官是叶片')
      .goal('理解光照与空气湿度对蒸腾作用的影响')
      .apparatus('盆栽植物')
      .apparatus('透明塑料袋')
      .model(TranspirationModel.new)
      .step(StepBuilder('给足光照', '把光照调到 80%，观察蒸腾速率升高。')
          .when('light', 0.8))
      .step(StepBuilder('读出蒸腾速率', '光照 80%、湿度 50% 时蒸腾速率约为 40%。')
          .atLeast('rate', 30.0))
      .step(StepBuilder('提高空气湿度', '湿度升到 90% 后，蒸腾速率明显下降。')
          .atMost('rate', 15.0))
      .question(QuestionBuilder('植物蒸腾作用的主要器官是', QuestionType.singleChoice)
          .choice(['根', '茎', '叶', '花'], [2],
              why: '叶片上的气孔是水分散失的“门户”，所以叶是蒸腾作用的主要器官。')
          .knowledge('蒸腾作用'))
      .question(QuestionBuilder('蒸腾作用对植物的意义不包括', QuestionType.singleChoice)
          .choice(['拉动水分和无机盐向上运输', '降低叶片温度', '促进根对水分的吸收', '直接为植物制造有机物'], [3],
              why: '制造有机物是光合作用的功能，不是蒸腾作用。')
          .knowledge('蒸腾作用'))
      .question(QuestionBuilder('下列情况中蒸腾作用最弱的是', QuestionType.singleChoice)
          .choice(['晴天中午', '阴天早晨', '潮湿的夜晚', '干燥的午后'], [2],
              why: '夜间气孔关闭，湿度大，蒸腾作用最弱。')
          .knowledge('蒸腾作用'))
      .build(),

  // ───────────── 消化吸收 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-digestion',
    title: '食物中的营养物质',
    subtitle: '比较不同食物提供的能量与主要营养成分',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.measure,
  )
      .forGrades([7])
      .duration(20)
      .goal('知道糖类、脂肪、蛋白质是供能物质')
      .goal('会比较不同食物的能量高低')
      .apparatus('食物营养成分表')
      .model(DigestionModel.new)
      .step(StepBuilder('查看米饭的营养', '选择第一类食物，观察糖类的含量。')
          .when('food', 0.0))
      .step(StepBuilder('查看肉类的营养', '选择第二类食物，观察蛋白质明显增多。')
          .when('food', 1.0))
      .step(StepBuilder('查看油脂类', '选择第三类食物，观察脂肪含量最高。')
          .when('food', 2.0))
      .question(QuestionBuilder('人体最主要的供能物质是', QuestionType.singleChoice)
          .choice(['蛋白质', '糖类', '脂肪', '维生素'], [1],
              why: '糖类是人体最主要的供能物质。')
          .knowledge('食物中的营养物质'))
      .question(QuestionBuilder('儿童、青少年生长发育需要较多的', QuestionType.singleChoice)
          .choice(['糖类', '脂肪', '蛋白质', '无机盐'], [2],
              why: '蛋白质是建造和修复身体的重要原料，青少年需要量较大。')
          .knowledge('食物中的营养物质'))
      .question(QuestionBuilder('消化和吸收的主要场所是', QuestionType.singleChoice)
          .choice(['口腔', '胃', '小肠', '大肠'], [2],
              why: '小肠很长且内有多种消化液，是消化和吸收的主要场所。')
          .knowledge('消化吸收'))
      .build(),

  // ───────────── 反射 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-reflex',
    title: '非条件反射与条件反射',
    subtitle: '改变刺激，比较两种反射的反应快慢',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(20)
      .goal('理解反射是神经调节的基本方式')
      .goal('会区分非条件反射与条件反射')
      .apparatus('反射弧模型')
      .model(ReflexModel.new)
      .step(StepBuilder('膝跳反射', '选择最简单的刺激，观察这是非条件反射。')
          .when('stimulus', 0.0))
      .step(StepBuilder('观察反应时间', '非条件反射的反应时间很短，约 0.05 s。')
          .atMost('time', 0.1))
      .step(StepBuilder('建立条件反射', '换用需要学习的刺激，反应时间变长为 0.5 s。')
          .atLeast('time', 0.4))
      .question(QuestionBuilder('反射的结构基础是', QuestionType.singleChoice)
          .choice(['神经元', '反射弧', '大脑皮层', '脊髓'], [1],
              why: '反射弧是完成反射的结构基础，包括感受器、传入神经、神经中枢、传出神经和效应器。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('下列属于条件反射的是', QuestionType.singleChoice)
          .choice(['膝跳反射', '眨眼反射', '望梅止渴', '缩手反射'], [2],
              why: '望梅止渴需要大脑皮层参与，是在生活过程中逐渐形成的条件反射。')
          .knowledge('神经调节'))
      .question(QuestionBuilder('神经调节的基本方式是', QuestionType.singleChoice)
          .choice(['反射', '激素调节', '免疫', '运动'], [0],
              why: '神经调节的基本方式是反射。')
          .knowledge('神经调节'))
      .build(),

  // ───────────── 遗传 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-genetics',
    title: '基因的显性与隐性',
    subtitle: '观察杂合子自交后代的性状分离比',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-genetics',
    kind: ExperimentKind.analyze,
  )
      .forGrades([8])
      .duration(25)
      .goal('理解显性基因与隐性基因的关系')
      .goal('知道 Aa × Aa 后代性状分离比约为 3 : 1')
      .apparatus('遗传图解')
      .model(GeneticsModel.new)
      .step(StepBuilder('选择亲本组合', '先观察一对相对性状的杂交组合。')
          .when('gen', 0.0))
      .step(StepBuilder('读出显性性状比例', 'Aa × Aa 后代中显性性状约占 75%。')
          .atLeast('dominant', 70.0))
      .step(StepBuilder('更换杂交组合', '换一组亲本，观察显隐性比例的变化。')
          .when('gen', 1.0))
      .question(QuestionBuilder('基因组成是 Aa 的个体表现的性状是', QuestionType.singleChoice)
          .choice(['显性性状', '隐性性状', '中间性状', '无法确定'], [0],
              why: 'A 是显性基因，Aa 表现为显性性状。')
          .knowledge('遗传'))
      .question(QuestionBuilder('Aa × Aa 的后代中，隐性纯合子占', QuestionType.singleChoice)
          .choice(['1/4', '1/2', '3/4', '0'], [0],
              why: '后代基因型比为 AA : Aa : aa = 1 : 2 : 1，隐性纯合子 aa 占 1/4。')
          .knowledge('遗传'))
      .question(QuestionBuilder('下列属于相对性状的是', QuestionType.singleChoice)
          .choice(['豌豆的高茎与圆粒', '人的单眼皮与双眼皮', '兔的白毛与长毛', '狗的黑毛与猫的白毛'], [1],
              why: '相对性状是同种生物同一性状的不同表现形式。')
          .knowledge('遗传'))
      .build(),

  // ───────────── 生态系统 ─────────────
  ExperimentBuilder(
    id: 'bio-jr-ecosystem',
    title: '生态系统的能量流动',
    subtitle: '改变输入能量，观察各营养级获得的能量',
    subject: Subject.biology,
    stage: GradeStage.junior,
    moduleId: 'bio-ecology',
    kind: ExperimentKind.explore,
  )
      .forGrades([7])
      .duration(25)
      .goal('理解生态系统中能量流动逐级递减')
      .goal('知道食物链中营养级的关系')
      .apparatus('食物链模型')
      .model(EcosystemModel.new)
      .step(StepBuilder('设定输入能量', '把太阳能调到 100 kJ，观察能量沿食物链传递。')
          .when('sun', 100.0))
      .step(StepBuilder('比较生产者与消费者', '生产者获得的能量远多于消费者。')
          .atLeast('producer', 1.0))
      .step(StepBuilder('提高输入能量', '把太阳能提高到 200 kJ，各营养级能量同步增加。')
          .when('sun', 200.0))
      .question(QuestionBuilder('生态系统中能量的最终来源是', QuestionType.singleChoice)
          .choice(['植物', '太阳能', '动物', '分解者'], [1],
              why: '生态系统中的能量最终来自太阳能。')
          .knowledge('生态系统'))
      .question(QuestionBuilder('能量沿食物链流动的特点是', QuestionType.singleChoice)
          .choice(['循环流动', '逐级递减', '逐级递增', '保持不变'], [1],
              why: '能量流动是单向的、逐级递减的，传递效率一般只有 10%～20%。')
          .knowledge('生态系统'))
      .question(QuestionBuilder('一个生态系统中最基本、最关键的生物成分是', QuestionType.singleChoice)
          .choice(['生产者', '消费者', '分解者', '非生物部分'], [0],
              why: '生产者能制造有机物，是生态系统中最基本、最关键的成分。')
          .knowledge('生态系统'))
      .build(),
];
