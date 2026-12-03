import '../engine/models/math_sim.dart';
import '../domain/models.dart';
import 'builders.dart';

/// 数学实验室：函数与图像、几何图形、统计与概率
final List<Experiment> mathExperiments = [
  // ───────────── 一次函数与反比例函数 ─────────────
  ExperimentBuilder(
    id: 'math-linear-function',
    title: '一次函数的图象与性质',
    subtitle: '改变 k 与 b，观察直线如何平移与倾斜',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('理解一次函数 y = kx + b 中 k 与 b 的几何意义')
      .goal('会由 k、b 判断函数的增减性')
      .goal('会求一次函数与坐标轴的交点')
      .apparatus('直角坐标系')
      .apparatus('直尺')
      .model(LinearFunctionModel.new)
      .step(StepBuilder('设定斜率', '把系数 k 调到 2，观察图像的倾斜程度。')
          .when('k', 2.0))
      .step(StepBuilder('上下平移', '把常数项 b 调到 1，观察图像整体向上平移。')
          .when('b', 1.0))
      .step(StepBuilder('切换反比例函数', '切换函数类型，对比双曲线与直线的不同。')
          .when('func', 1.0))
      .question(QuestionBuilder('一次函数 y = -2x + 3 的图象不经过', QuestionType.singleChoice)
          .choice(['第一象限', '第二象限', '第三象限', '第四象限'], [1],
              why: 'k = -2 < 0，y 随 x 增大而减小；截距为 (0,3) 与 (1.5,0)，图像经过第二、四象限，不过第三象限。')
          .knowledge('一次函数'))
      .question(QuestionBuilder('在一次函数 y = kx + b 中，b 决定的是', QuestionType.singleChoice)
          .choice(['图像的倾斜程度', '图像的上下平移', '图像经过的象限', '图像的长短'], [1],
              why: 'b 是纵截距，b 增大图像整体向上平移；k 决定倾斜程度。')
          .knowledge('一次函数'))
      .question(QuestionBuilder('反比例函数 y = 3/x 的图象位于', QuestionType.singleChoice)
          .choice(['第一、二象限', '第二、四象限', '第一、三象限', '第三、四象限'], [2],
              why: 'k = 3 > 0，两支分别在第一、第三象限，且不经过原点。')
          .knowledge('反比例函数'))
      .question(QuestionBuilder('若一次函数 y = kx + 2 的图象经过点 (1, 5)，则 k 等于', QuestionType.numeric)
          .numeric('3', tol: 0.01,
              why: '代入得 5 = k × 1 + 2，解得 k = 3。')
          .knowledge('一次函数'))
      .build(),

  // ───────────── 三角形与勾股定理 ─────────────
  ExperimentBuilder(
    id: 'math-triangle-pythagoras',
    title: '勾股定理的验证',
    subtitle: '构造直角三角形，验证 a² + b² = c²',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('验证勾股定理 a² + b² = c²')
      .goal('理解三角形三边关系与内角和 180°')
      .goal('会应用勾股定理求边长')
      .apparatus('几何画板')
      .apparatus('三角尺')
      .apparatus('直尺')
      .model(TriangleModel.new)
      .step(StepBuilder('搭建直角三角形', '选择「直角三角形」，观察三边长与各角。')
          .when('shape', 1.0))
      .step(StepBuilder('读取三边长', '记录三边的长度，观察 a²、b² 与 c² 的关系。')
          .atLeast('c', 1.0))
      .step(StepBuilder('切换等边三角形', '选择「等边三角形」，比较此时 a² + b² 与 c² 的关系。')
          .when('shape', 3.0))
      .question(QuestionBuilder('勾股定理的表达式是', QuestionType.singleChoice)
          .choice(['a + b = c', 'a² + b² = c²', 'a² + b² = 2c²', 'a³ + b³ = c³'], [1],
              why: '在直角三角形中，两直角边的平方和等于斜边的平方。')
          .knowledge('勾股定理'))
      .question(QuestionBuilder('直角三角形两直角边为 3 cm 和 4 cm，斜边长为', QuestionType.numeric)
          .numeric('5', tol: 0.01,
              why: 'c = √(3² + 4²) = √25 = 5 cm。')
          .knowledge('勾股定理'))
      .question(QuestionBuilder('下列说法正确的是', QuestionType.multipleChoice)
          .multi(['任意三角形都满足 a² + b² = c²', '直角三角形满足 a² + b² = c²', '三角形任意两边之和大于第三边', '三角形内角和等于 180°'], [1, 2, 3],
              why: '勾股定理只对直角三角形成立；任意两边之和大于第三边、内角和 180° 是所有三角形的性质。')
          .knowledge('三角形的性质'))
      .question(QuestionBuilder('等边三角形的每个内角是', QuestionType.numeric)
          .numeric('60', tol: 0.5,
              why: '三角形内角和 180°，等边三角形三个角相等，故每个角为 180° ÷ 3 = 60°。')
          .knowledge('三角形的性质'))
      .build(),

  // ───────────── 圆的面积与周长 ─────────────
  ExperimentBuilder(
    id: 'math-circle-area',
    title: '圆的周长与面积',
    subtitle: '用方格估算圆的面积，探索半径与面积的关系',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.explore,
  )
      .forGrades([7, 8])
      .duration(25)
      .goal('理解圆的周长 C = 2πr 与面积 S = πr²')
      .goal('用方格法估算圆的面积')
      .goal('知道半径扩大为原来的几倍，面积扩大为原来的平方倍')
      .apparatus('方格纸')
      .apparatus('圆规')
      .apparatus('直尺')
      .model(CircleModel.new)
      .step(StepBuilder('设定半径', '把半径调到 2 cm，观察圆的周长与面积。')
          .when('r', 2.0))
      .step(StepBuilder('扩大半径', '把半径调到 4 cm，比较面积的变化倍数。')
          .when('r', 4.0))
      .step(StepBuilder('验证周长比', '观察 C/d 始终等于 π。')
          .atLeast('ratio', 3.14))
      .question(QuestionBuilder('圆的面积公式是', QuestionType.singleChoice)
          .choice(['S = 2πr', 'S = πd', 'S = πr²', 'S = π²r'], [2],
              why: '圆的面积等于半径平方乘以圆周率。')
          .knowledge('圆'))
      .question(QuestionBuilder('半径为 3 cm 的圆，面积是', QuestionType.numeric)
          .numeric('28.3', tol: 0.3,
              why: 'S = πr² = 3.14 × 9 ≈ 28.26 cm²，取 28.3 cm²。')
          .knowledge('圆'))
      .question(QuestionBuilder('一个圆的半径变为原来的 2 倍，它的面积变为原来的', QuestionType.singleChoice)
          .choice(['2 倍', '4 倍', '1/2 倍', '不变'], [1],
              why: 'S = πr²，半径变为 2 倍时面积变为 4 倍。')
          .knowledge('圆'))
      .question(QuestionBuilder('圆的周长与直径的比值是一个定值，这个定值叫做', QuestionType.singleChoice)
          .choice(['黄金分割比', '圆周率 π', '黄金比', '根号 2'], [1],
              why: 'C/d = π ≈ 3.14，称为圆周率。')
          .knowledge('圆'))
      .build(),

  // ───────────── 统计图表 ─────────────
  ExperimentBuilder(
    id: 'math-statistics-chart',
    title: '频数分布与统计图表',
    subtitle: '用柱状图和折线图展示数据的分布',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-stat',
    kind: ExperimentKind.explore,
  )
      .forGrades([8, 9])
      .duration(30)
      .goal('会画频数分布柱状图')
      .goal('理解平均数与中位数反映的数据特征')
      .goal('能根据统计图作出合理判断')
      .apparatus('统计图表')
      .apparatus('直尺')
      .model(StatisticsModel.new)
      .step(StepBuilder('设定分组', '把分组数调到 5，观察各组的频数。')
          .when('group', 5.0))
      .step(StepBuilder('读取平均数', '记录平均数与中位数，比较二者差异。')
          .atLeast('mean', 1.0))
      .step(StepBuilder('切换折线图', '把图表类型切换为折线图，感受不同统计图形的用途。')
          .when('chart', 1.0))
      .question(QuestionBuilder('某组数据 3, 5, 5, 7, 10 的中位数是', QuestionType.numeric)
          .numeric('5', tol: 0.01,
              why: '数据已按从小到大排列，共 5 个，中间第 3 个数是 5。')
          .knowledge('中位数'))
      .question(QuestionBuilder('下列统计图能清楚地显示各组数据数量多少的是', QuestionType.singleChoice)
          .choice(['条形统计图', '扇形统计图', '折线统计图', '散点图'], [0],
              why: '条形（柱状）统计图用条形长度表示数量，便于比较各组频数。')
          .knowledge('统计图表'))
      .question(QuestionBuilder('一组数据 2, 4, 4, 6, 9 的平均数是', QuestionType.numeric)
          .numeric('5', tol: 0.01,
              why: '(2 + 4 + 4 + 6 + 9) ÷ 5 = 25 ÷ 5 = 5。')
          .knowledge('平均数'))
      .question(QuestionBuilder('关于平均数和中位数，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['平均数受极端值影响较大', '中位数受极端值影响较小', '一组数据的中位数一定在平均数的左边', '两者都能反映数据的集中趋势'], [0, 1, 3],
              why: '平均数会因极端值而偏移，中位数较稳健；中位数与平均数谁大谁小没有定论。')
          .knowledge('平均数与中位数'))
      .build(),
];
