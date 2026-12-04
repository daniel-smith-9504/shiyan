import 'dart:math' as m;

import '../domain/models.dart';
import '../engine/models/math_curve.dart';
import '../engine/models/math_sim.dart';
import '../engine/models/misc.dart';
import 'builders.dart';

/// 数学实验室（第二批）：函数、方程、几何、统计与概率
final List<Experiment> mathExperiments2 = [
  // ───────────── 二次函数 ─────────────
  ExperimentBuilder(
    id: 'math-quadratic-function',
    title: '二次函数的图象与性质',
    subtitle: '改变 a、b、c，观察抛物线的开口、顶点与对称轴',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(30)
      .goal('理解 a 决定开口方向与宽窄')
      .goal('会用公式求抛物线的顶点坐标')
      .goal('会由判别式判断图象与 x 轴的交点个数')
      .apparatus('直角坐标系')
      .apparatus('直尺')
      .model(() => CurveLabModel(kind: 0))
      .step(StepBuilder('让抛物线开口向上', '把二次项系数 a 调成正数，观察开口方向。')
          .when('a', 1.0))
      .step(StepBuilder('找到顶点', '把 a、b、c 调成 1、−2、−3，观察顶点落在 x = 1 处。')
          .whenNear('vertexX', 1.0, 0.1))
      .step(StepBuilder('让图象与 x 轴有两个交点', '保持刚才的参数，判别式 Δ = b² − 4ac > 0。')
          .atLeast('delta', 1.0))
      .question(QuestionBuilder('抛物线 y = 2x² 的开口方向是', QuestionType.singleChoice)
          .choice(['向下', '向上', '向左', '向右'], [1],
              why: 'a = 2 > 0，抛物线开口向上。')
          .knowledge('二次函数'))
      .question(QuestionBuilder('抛物线 y = x² − 2x − 3 的顶点横坐标是', QuestionType.numeric)
          .numeric('1', tol: 0.01,
              why: '顶点横坐标 x = −b/(2a) = 2/2 = 1。')
          .knowledge('二次函数'))
      .question(QuestionBuilder('抛物线 y = x² − 2x − 3 与 x 轴的交点个数是', QuestionType.numeric)
          .numeric('2', tol: 0.01,
              why: 'Δ = b² − 4ac = 4 + 12 = 16 > 0，所以有两个交点。')
          .knowledge('二次函数'))
      .question(QuestionBuilder('关于抛物线 y = ax² + bx + c，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['a > 0 时开口向上', 'a 的绝对值越大，开口越窄', '顶点横坐标为 −b/(2a)', 'Δ < 0 时图象与 x 轴有两个交点'], [0, 1, 2],
              why: 'Δ < 0 表示方程没有实根，图象与 x 轴没有交点。')
          .knowledge('二次函数'))
      .build(),

  // ───────────── 一元二次方程 ─────────────
  ExperimentBuilder(
    id: 'math-quadratic-equation',
    title: '一元二次方程的根与图象',
    subtitle: '用抛物线与 x 轴的交点理解方程的根',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-function',
    kind: ExperimentKind.analyze,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解方程的根就是图象与 x 轴交点的横坐标')
      .goal('会用判别式判断根的个数')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 0))
      .step(StepBuilder('让 x = 1 成为方程的一个根', '把 b 调成 0、c 调成 −1，观察图象经过 (1, 0)。')
          .whenNear('f1', 0.0, 0.05))
      .step(StepBuilder('得到两个不相等的实根', '此时 Δ = 4 > 0，图象与 x 轴有两个交点。')
          .atLeast('delta', 0.5))
      .step(StepBuilder('让方程没有实根', '把 c 调成 1，观察图象完全在 x 轴上方。')
          .atMost('delta', -0.5))
      .question(QuestionBuilder('方程 x² − 1 = 0 的根是', QuestionType.singleChoice)
          .choice(['x = 1', 'x = −1', 'x = ±1', '没有实根'], [2],
              why: 'x² = 1，所以 x = 1 或 x = −1。')
          .knowledge('一元二次方程'))
      .question(QuestionBuilder('方程 x² + 1 = 0 在实数范围内', QuestionType.singleChoice)
          .choice(['有两个不等实根', '有两个相等实根', '没有实根', '有无数个根'], [2],
              why: 'Δ = 0 − 4 = −4 < 0，方程没有实数根。')
          .knowledge('一元二次方程'))
      .question(QuestionBuilder('若抛物线 y = x² + bx + c 与 x 轴有两个交点，则', QuestionType.singleChoice)
          .choice(['b² − 4c > 0', 'b² − 4c = 0', 'b² − 4c < 0', 'b² + 4c > 0'], [0],
              why: '交点个数由判别式 Δ = b² − 4c 的符号决定，两个交点对应 Δ > 0。')
          .knowledge('一元二次方程'))
      .question(QuestionBuilder('方程 x² − 2x + 1 = 0 的根的情况是', QuestionType.singleChoice)
          .choice(['两个不相等实根', '两个相等实根', '没有实根', '无法判断'], [1],
              why: 'Δ = 4 − 4 = 0，方程有两个相等的实数根 x = 1。')
          .knowledge('一元二次方程'))
      .build(),

  // ───────────── 反比例函数 ─────────────
  ExperimentBuilder(
    id: 'math-inverse-proportion',
    title: '反比例函数的图象与性质',
    subtitle: '改变 k，观察双曲线所在象限与增减性',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解反比例函数 y = k/x 的图象是双曲线')
      .goal('会由 k 的符号判断图象所在象限')
      .apparatus('直角坐标系')
      .model(LinearFunctionModel.new)
      .step(StepBuilder('切换成反比例函数', '把函数类型切到「反比例函数 y = k/x」。')
          .when('func', 1.0))
      .step(StepBuilder('让 k = 2', '观察图象位于第一、三象限，且关于原点对称。')
          .when('c', 2.0))
      .step(StepBuilder('增大 k 到 4', '观察双曲线离坐标轴更远。')
          .when('c', 4.0))
      .question(QuestionBuilder('反比例函数 y = 6/x 的图象位于', QuestionType.singleChoice)
          .choice(['第一、二象限', '第一、三象限', '第二、四象限', '第三、四象限'], [1],
              why: 'k = 6 > 0，图象两支分别在第一、第三象限。')
          .knowledge('反比例函数'))
      .question(QuestionBuilder('反比例函数 y = −3/x 中，y 随 x 增大而', QuestionType.singleChoice)
          .choice(['增大', '减小', '在每一象限内增大', '在每一象限内减小'], [2],
              why: 'k < 0 时，在每一个象限内 y 随 x 增大而增大。')
          .knowledge('反比例函数'))
      .question(QuestionBuilder('点 (2, 3) 在反比例函数 y = k/x 的图象上，则 k 等于', QuestionType.numeric)
          .numeric('6', tol: 0.01,
              why: '代入得 3 = k/2，所以 k = 6。')
          .knowledge('反比例函数'))
      .build(),

  // ───────────── 锐角三角函数 ─────────────
  ExperimentBuilder(
    id: 'math-trig-ratio',
    title: '锐角三角函数的定义',
    subtitle: '改变角与邻边，观察正弦、余弦、正切的变化',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.measure,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解 sin A、cos A、tan A 的定义')
      .goal('知道特殊角 30°、45°、60° 的三角函数值')
      .apparatus('三角尺')
      .apparatus('量角器')
      .model(() => ParamCalcModel(
            params: [
              (key: 'angle', label: '锐角 A', value: 40, min: 5, max: 85, unit: '°'),
              (key: 'adjacent', label: '邻边 b', value: 4, min: 1, max: 10, unit: 'cm'),
            ],
            template: (p) {
              final deg = p['angle']!;
              final b = p['adjacent']!;
              final rad = deg * 3.141592653589793 / 180;
              final tan = _tan(rad);
              final opp = b * tan;
              final hyp = b / _cos(rad);
              return {
                '角度': deg,
                '邻边': b,
                '对边': opp,
                '斜边': hyp,
                'sin A': _sin(rad),
                'cos A': _cos(rad),
                'tan A': tan,
              };
            },
            formula: 'sin A = 对边/斜边，cos A = 邻边/斜边，tan A = 对边/邻边',
            conclusion: '角 A = {角度}° 时，sin A = {sin A}，tan A = {tan A}。',
          ))
      .step(StepBuilder('设定 30° 的角', '把锐角 A 调到 30°，观察各三角函数值。')
          .when('角度', 30.0))
      .step(StepBuilder('验证 sin 30°', 'sin 30° 应当等于 0.5。')
          .whenNear('sin A', 0.5, 0.02))
      .step(StepBuilder('增大角度', '把角调到 60°，观察对边与正切都明显变大。')
          .when('角度', 60.0))
      .question(QuestionBuilder('sin 30° 的值是', QuestionType.numeric)
          .numeric('0.5', tol: 0.01, why: '在直角三角形中，30° 角所对的直角边等于斜边的一半。')
          .knowledge('锐角三角函数'))
      .question(QuestionBuilder('tan 45° 的值是', QuestionType.numeric)
          .numeric('1', tol: 0.01, why: '45° 时对边与邻边相等，所以 tan 45° = 1。')
          .knowledge('锐角三角函数'))
      .question(QuestionBuilder('在 Rt△ABC 中，∠C = 90°，若 sin A = 3/5，则 cos A 等于', QuestionType.singleChoice)
          .choice(['3/5', '4/5', '3/4', '5/4'], [1],
              why: '由 sin²A + cos²A = 1，得 cos A = 4/5。')
          .knowledge('锐角三角函数'))
      .question(QuestionBuilder('关于锐角三角函数，下列说法正确的是', QuestionType.multipleChoice)
          .multi(['锐角的正弦值都小于 1', '锐角的正切值都大于 0', 'sin A 随 A 增大而增大', 'cos A 随 A 增大而增大'], [0, 1, 2],
              why: '在锐角范围内，sin A 与 tan A 递增，cos A 递减。')
          .knowledge('锐角三角函数'))
      .build(),

  // ───────────── 相似三角形 ─────────────
  ExperimentBuilder(
    id: 'math-similar-triangle',
    title: '相似三角形的周长与面积比',
    subtitle: '改变相似比，验证周长比与面积比的规律',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解相似三角形周长比等于相似比')
      .goal('理解面积比等于相似比的平方')
      .apparatus('直尺')
      .apparatus('几何画板')
      .model(() => ParamCalcModel(
            params: [
              (key: 'k', label: '相似比 k', value: 2, min: 0.5, max: 3, unit: ''),
              (key: 'base', label: '原三角形底', value: 6, min: 2, max: 10, unit: 'cm'),
              (key: 'height', label: '原三角形高', value: 4, min: 2, max: 10, unit: 'cm'),
            ],
            template: (p) {
              final k = p['k']!;
              final b = p['base']!;
              final h = p['height']!;
              final area = b * h / 2;
              return {
                '相似比 k': k,
                '原面积': area,
                '新面积': area * k * k,
                '面积比': k * k,
                '周长比': k,
              };
            },
            formula: '周长比 = k，面积比 = k²',
            conclusion: '相似比为 {相似比 k} 时，面积比是 {面积比}。',
          ))
      .step(StepBuilder('把相似比调成 2', '观察新三角形的底和高都是原来的 2 倍。')
          .when('相似比 k', 2.0))
      .step(StepBuilder('读出面积比', '面积比应为 2² = 4。')
          .whenNear('面积比', 4.0, 0.1))
      .step(StepBuilder('把相似比调成 3', '面积比变为 9，而周长比只变为 3。')
          .atLeast('面积比', 9.0))
      .question(QuestionBuilder('两个相似三角形的相似比是 2 : 3，它们的周长比是', QuestionType.singleChoice)
          .choice(['2 : 3', '4 : 9', '3 : 2', '9 : 4'], [0],
              why: '相似三角形的周长比等于相似比。')
          .knowledge('相似三角形'))
      .question(QuestionBuilder('两个相似三角形的相似比是 1 : 2，它们的面积比是', QuestionType.singleChoice)
          .choice(['1 : 2', '1 : 4', '2 : 1', '1 : 1'], [1],
              why: '面积比等于相似比的平方，即 1 : 4。')
          .knowledge('相似三角形'))
      .question(QuestionBuilder('相似比为 3 的两个三角形，面积比是', QuestionType.numeric)
          .numeric('9', tol: 0.01, why: '面积比 = 3² = 9。')
          .knowledge('相似三角形'))
      .build(),

  // ───────────── 概率初步 ─────────────
  ExperimentBuilder(
    id: 'math-probability',
    title: '用频率估计概率',
    subtitle: '改变袋中红球与白球数量，计算并验证概率',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-stat',
    kind: ExperimentKind.explore,
  )
      .forGrades([9])
      .duration(25)
      .goal('理解概率是随机事件发生可能性大小的度量')
      .goal('会用列举法求简单事件的概率')
      .apparatus('不透明袋')
      .apparatus('红球与白球')
      .model(() => ParamCalcModel(
            params: [
              (key: 'red', label: '红球个数', value: 3, min: 1, max: 10, unit: '个'),
              (key: 'white', label: '白球个数', value: 2, min: 0, max: 10, unit: '个'),
            ],
            template: (p) {
              final red = p['red']!;
              final white = p['white']!;
              final total = red + white;
              return {
                '红球': red,
                '白球': white,
                '总数': total,
                'P(红)': total == 0 ? 0 : red / total,
                'P(白)': total == 0 ? 0 : white / total,
              };
            },
            formula: 'P(红球) = 红球数 / 球的总数',
            conclusion: '袋中共 {总数} 个球，摸到红球的概率约为 {P(红)}。',
          ))
      .step(StepBuilder('放入 3 红 2 白', '观察球的总数变为 5 个。')
          .when('白球', 2.0))
      .step(StepBuilder('计算摸到红球的概率', 'P(红) = 3/5 = 0.6。')
          .whenNear('P(红)', 0.6, 0.02))
      .step(StepBuilder('增加白球降低概率', '把白球加到 7 个，红球概率降到 0.3。')
          .atMost('P(红)', 0.35))
      .question(QuestionBuilder('袋中有 3 个红球和 2 个白球，随机摸一个是红球的概率是', QuestionType.numeric)
          .numeric('0.6', tol: 0.02, why: 'P = 3/(3+2) = 3/5 = 0.6。')
          .knowledge('概率'))
      .question(QuestionBuilder('必然事件的概率是', QuestionType.numeric)
          .numeric('1', tol: 0.01, why: '必然事件一定会发生，概率为 1。')
          .knowledge('概率'))
      .question(QuestionBuilder('掷一枚均匀的骰子，出现偶数点的概率是', QuestionType.singleChoice)
          .choice(['1/6', '1/3', '1/2', '2/3'], [2],
              why: '偶数点有 2、4、6 三种，共 6 种结果，概率为 3/6 = 1/2。')
          .knowledge('概率'))
      .build(),

  // ───────────── 数据的分析 ─────────────
  ExperimentBuilder(
    id: 'math-data-analysis',
    title: '平均数、中位数与方差',
    subtitle: '改变三个数据，观察集中趋势与波动程度',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-stat',
    kind: ExperimentKind.analyze,
  )
      .forGrades([8, 9])
      .duration(25)
      .goal('会计算平均数与中位数')
      .goal('理解方差刻画数据的波动大小')
      .apparatus('统计表')
      .model(() => ParamCalcModel(
            params: [
              (key: 'x1', label: '数据 1', value: 3, min: 1, max: 10, unit: ''),
              (key: 'x2', label: '数据 2', value: 5, min: 1, max: 10, unit: ''),
              (key: 'x3', label: '数据 3', value: 7, min: 1, max: 10, unit: ''),
            ],
            template: (p) {
              final xs = [p['x1']!, p['x2']!, p['x3']!];
              final mean = xs.reduce((a, b) => a + b) / xs.length;
              final sorted = [...xs]..sort();
              final median = sorted[1];
              final variance =
                  xs.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) /
                      xs.length;
              return {
                '数据1': xs[0],
                '数据2': xs[1],
                '数据3': xs[2],
                '平均数': mean,
                '中位数': median,
                '方差': variance,
                '极差': sorted[2] - sorted[0],
              };
            },
            formula: '平均数 = 总和 / 个数，方差 = 各数据与平均数差的平方的平均值',
            conclusion: '这组数据的平均数是 {平均数}，中位数是 {中位数}，方差是 {方差}。',
          ))
      .step(StepBuilder('设定 3、5、7', '把三个数据分别调到 3、5、7。')
          .when('数据3', 7.0))
      .step(StepBuilder('读出平均数', '平均数应为 (3 + 5 + 7) ÷ 3 = 5。')
          .whenNear('平均数', 5.0, 0.05))
      .step(StepBuilder('观察方差', '这组数据很整齐，方差较小。')
          .atMost('方差', 4.0))
      .question(QuestionBuilder('数据 3、5、7 的平均数是', QuestionType.numeric)
          .numeric('5', tol: 0.01, why: '(3 + 5 + 7) ÷ 3 = 15 ÷ 3 = 5。')
          .knowledge('平均数'))
      .question(QuestionBuilder('数据 1、5、9 的中位数是', QuestionType.numeric)
          .numeric('5', tol: 0.01, why: '从小到大排列后中间那个数是 5。')
          .knowledge('中位数'))
      .question(QuestionBuilder('方差越大，说明', QuestionType.singleChoice)
          .choice(['数据越集中', '数据波动越大', '平均数越大', '数据个数越多'], [1],
              why: '方差衡量数据偏离平均数的程度，方差越大波动越大。')
          .knowledge('方差'))
      .build(),

  // ───────────── 立体图形的体积 ─────────────
  ExperimentBuilder(
    id: 'math-solid-volume',
    title: '长方体的体积与表面积',
    subtitle: '改变长、宽、高，观察体积与表面积如何变化',
    subject: Subject.mathematics,
    stage: GradeStage.junior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.measure,
  )
      .forGrades([7, 8])
      .duration(20)
      .goal('掌握长方体体积公式 V = abc')
      .goal('掌握长方体表面积公式')
      .apparatus('长方体模型')
      .apparatus('直尺')
      .model(() => ParamCalcModel(
            params: [
              (key: 'a', label: '长 a', value: 3, min: 1, max: 10, unit: 'cm'),
              (key: 'b', label: '宽 b', value: 4, min: 1, max: 10, unit: 'cm'),
              (key: 'c', label: '高 c', value: 5, min: 1, max: 10, unit: 'cm'),
            ],
            template: (p) {
              final a = p['a']!;
              final b = p['b']!;
              final c = p['c']!;
              return {
                '长': a,
                '宽': b,
                '高': c,
                '体积': a * b * c,
                '表面积': 2 * (a * b + b * c + a * c),
                '棱长和': 4 * (a + b + c),
              };
            },
            formula: 'V = abc，S = 2(ab + bc + ac)',
            conclusion: '长 {长}、宽 {宽}、高 {高} 的长方体，体积为 {体积} cm³。',
          ))
      .step(StepBuilder('设定长 3 cm', '把长调到 3 cm。')
          .when('长', 3.0))
      .step(StepBuilder('计算体积', '3 × 4 × 5 = 60 cm³。')
          .whenNear('体积', 60.0, 0.5))
      .step(StepBuilder('计算表面积', '2 × (12 + 20 + 15) = 94 cm²。')
          .whenNear('表面积', 94.0, 1.0))
      .question(QuestionBuilder('长、宽、高分别为 2、3、4 的长方体，体积是', QuestionType.numeric)
          .numeric('24', tol: 0.01, why: 'V = 2 × 3 × 4 = 24。')
          .knowledge('立体图形'))
      .question(QuestionBuilder('长、宽、高分别为 1、2、3 的长方体，表面积是', QuestionType.numeric)
          .numeric('22', tol: 0.01, why: 'S = 2 × (2 + 6 + 3) = 22。')
          .knowledge('立体图形'))
      .question(QuestionBuilder('长方体的体积公式是', QuestionType.singleChoice)
          .choice(['V = a + b + c', 'V = abc', 'V = 2(ab + bc)', 'V = a²b'], [1],
              why: '长方体体积等于长、宽、高三者之积。')
          .knowledge('立体图形'))
      .build(),

  // ───────────── 指数函数 ─────────────
  ExperimentBuilder(
    id: 'math-exponential',
    title: '指数函数的图象与性质',
    subtitle: '改变底数，观察指数函数的增长快慢',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10])
      .duration(30)
      .goal('理解指数函数 y = a^x（a > 0 且 a ≠ 1）的定义')
      .goal('会由底数判断函数的单调性')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 1))
      .step(StepBuilder('把底数改成 2', '观察图象过点 (0, 1)，且在 R 上单调递增。')
          .when('a', 2.0))
      .step(StepBuilder('读出 f(1)', 'f(1) = 2¹ = 2。')
          .whenNear('f1', 2.0, 0.05))
      .step(StepBuilder('读出 f(2)', 'f(2) = 2² = 4，增长速度明显加快。')
          .whenNear('f2', 4.0, 0.1))
      .question(QuestionBuilder('指数函数 y = 2^x 的图象一定经过点', QuestionType.singleChoice)
          .choice(['(1, 0)', '(0, 1)', '(0, 0)', '(1, 1)'], [1],
              why: '任何指数函数在 x = 0 时都等于 1，所以都过点 (0, 1)。')
          .knowledge('指数函数'))
      .question(QuestionBuilder('函数 y = (1/2)^x 在 R 上', QuestionType.singleChoice)
          .choice(['单调递增', '单调递减', '先增后减', '不具单调性'], [1],
              why: '底数 0 < 1/2 < 1，函数单调递减。')
          .knowledge('指数函数'))
      .question(QuestionBuilder('2³ 的值是', QuestionType.numeric)
          .numeric('8', tol: 0.01, why: '2³ = 2 × 2 × 2 = 8。')
          .knowledge('指数函数'))
      .build(),

  // ───────────── 对数函数 ─────────────
  ExperimentBuilder(
    id: 'math-logarithm',
    title: '对数函数的图象与性质',
    subtitle: '改变底数，观察对数函数在定义域上的变化',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10])
      .duration(30)
      .goal('理解对数函数与指数函数互为反函数')
      .goal('会求简单对数值')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 2))
      .step(StepBuilder('把底数改成 2', '观察图象只出现在 y 轴右侧。')
          .when('a', 2.0))
      .step(StepBuilder('读出 log₂2', 'f(2) = log₂2 = 1。')
          .whenNear('f2', 1.0, 0.05))
      .step(StepBuilder('读出 log₂4', '把 x0 调到 4，f(4) = 2。')
          .atLeast('y0', 1.95))
      .question(QuestionBuilder('log₂8 的值是', QuestionType.numeric)
          .numeric('3', tol: 0.01, why: '因为 2³ = 8，所以 log₂8 = 3。')
          .knowledge('对数函数'))
      .question(QuestionBuilder('对数函数 y = log₂x 的定义域是', QuestionType.singleChoice)
          .choice(['R', '(0, +∞)', '[0, +∞)', '(−∞, 0)'], [1],
              why: '真数必须大于 0，所以定义域为 (0, +∞)。')
          .knowledge('对数函数'))
      .question(QuestionBuilder('log₃1 的值是', QuestionType.numeric)
          .numeric('0', tol: 0.01, why: '任何底数的 1 的对数都是 0。')
          .knowledge('对数函数'))
      .build(),

  // ───────────── 三角函数的图象 ─────────────
  ExperimentBuilder(
    id: 'math-trig-function',
    title: '正弦型函数的图象',
    subtitle: '改变振幅、角频率与初相，观察图象变换',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([10])
      .duration(30)
      .goal('理解 A、ω、φ 对正弦曲线的影响')
      .goal('会用公式求周期 T = 2π/ω')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 3))
      .step(StepBuilder('把振幅调到 2', '观察波峰与波谷到 x 轴的距离都变成 2。')
          .when('a', 2.0))
      .step(StepBuilder('把角频率调到 2', '周期变为 T = 2π/2 = π。')
          .when('b', 2.0))
      .step(StepBuilder('加入初相', '把初相 φ 调到 1.6，观察图象整体左移。')
          .atLeast('c', 1.5))
      .question(QuestionBuilder('函数 y = 2sin x 的振幅是', QuestionType.numeric)
          .numeric('2', tol: 0.01, why: '振幅等于 A = 2。')
          .knowledge('三角函数'))
      .question(QuestionBuilder('函数 y = sin 2x 的最小正周期是', QuestionType.singleChoice)
          .choice(['π/2', 'π', '2π', '4π'], [1],
              why: 'T = 2π/ω = 2π/2 = π。')
          .knowledge('三角函数'))
      .question(QuestionBuilder('正弦函数 y = sin x 的最大值是', QuestionType.numeric)
          .numeric('1', tol: 0.01, why: '正弦函数的值域是 [−1, 1]，最大值为 1。')
          .knowledge('三角函数'))
      .build(),

  // ───────────── 导数与切线 ─────────────
  ExperimentBuilder(
    id: 'math-derivative',
    title: '导数的几何意义',
    subtitle: '观察切线斜率随切点位置的变化',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(30)
      .goal('理解导数就是曲线在一点处切线的斜率')
      .goal('会求多项式函数的导数')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 4))
      .step(StepBuilder('把切点移到 x = 1', '观察 y = x² 在 x = 1 处的切线斜率。')
          .whenNear('x0', 1.0, 0.05))
      .step(StepBuilder('读出切线斜率', 'y = x² 的导数是 2x，x = 1 时斜率为 2。')
          .whenNear('slope', 2.0, 0.08))
      .step(StepBuilder('把切点移到 x = 2', '斜率为 4，切线更陡。')
          .whenNear('y0', 4.0, 0.1))
      .question(QuestionBuilder('函数 y = x² 在 x = 3 处的导数是', QuestionType.numeric)
          .numeric('6', tol: 0.01, why: "y' = 2x，代入 x = 3 得 6。")
          .knowledge('导数'))
      .question(QuestionBuilder('导数 f′(x0) 的几何意义是', QuestionType.singleChoice)
          .choice(['曲线在该点的函数值', '曲线在该点切线的斜率', '曲线与 x 轴的交点', '曲线的面积'], [1],
              why: '导数是切线斜率，反映函数在该点的瞬时变化率。')
          .knowledge('导数'))
      .question(QuestionBuilder('函数 y = x³ 的导数是', QuestionType.singleChoice)
          .choice(['3x', 'x²', '3x²', 'x³/3'], [2],
              why: '幂函数求导公式 (x^n)′ = n·x^(n-1)，所以 (x³)′ = 3x²。')
          .knowledge('导数'))
      .build(),

  // ───────────── 等差数列 ─────────────
  ExperimentBuilder(
    id: 'math-sequence',
    title: '等差数列的通项与前 n 项和',
    subtitle: '改变首项与公差，观察数列与求和的变化',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.explore,
  )
      .forGrades([11])
      .duration(25)
      .goal('掌握等差数列通项公式 an = a1 + (n−1)d')
      .goal('掌握前 n 项和公式')
      .apparatus('数列点列图')
      .model(() => CurveLabModel(kind: 5))
      .step(StepBuilder('设定公差为 2', '把公差 d 调到 2，观察点列均匀上升。')
          .when('b', 2.0))
      .step(StepBuilder('求第 5 项', 'a5 = 1 + 4 × 2 = 9。')
          .when('n', 5.0))
      .step(StepBuilder('求前 10 项和', 'S10 = 10 × 1 + 45 × 2 = 100。')
          .atLeast('sn', 99.0))
      .question(QuestionBuilder('等差数列首项为 2、公差为 3，第 4 项是', QuestionType.numeric)
          .numeric('11', tol: 0.01, why: 'a₄ = 2 + 3 × 3 = 11。')
          .knowledge('等差数列'))
      .question(QuestionBuilder('等差数列 1、3、5、7… 的第 10 项是', QuestionType.numeric)
          .numeric('19', tol: 0.01, why: 'a10 = 1 + 9 × 2 = 19。')
          .knowledge('等差数列'))
      .question(QuestionBuilder('等差数列前 n 项和公式是', QuestionType.singleChoice)
          .choice(['Sn = na₁', 'Sn = n(a₁ + an)/2', 'Sn = a₁ + nd', 'Sn = n²d'], [1],
              why: '等差数列前 n 项和等于首末两项平均数的 n 倍。')
          .knowledge('等差数列'))
      .build(),

  // ───────────── 椭圆 ─────────────
  ExperimentBuilder(
    id: 'math-conic',
    title: '椭圆的几何性质',
    subtitle: '改变长短半轴，观察离心率与形状的关系',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.explore,
  )
      .forGrades([11, 12])
      .duration(30)
      .goal('掌握椭圆的标准方程与几何性质')
      .goal('理解离心率刻画椭圆的扁平程度')
      .apparatus('直角坐标系')
      .model(() => CurveLabModel(kind: 6))
      .step(StepBuilder('设定长半轴为 4', '观察椭圆在 x 轴方向更长。')
          .when('a', 4.0))
      .step(StepBuilder('把长短半轴调成 5 和 3', '此时焦距 c = 4。')
          .whenNear('focus', 4.0, 0.1))
      .step(StepBuilder('读出离心率', 'e = c/a = 4/5 = 0.8。')
          .whenNear('ecc', 0.8, 0.02))
      .question(QuestionBuilder('椭圆 x²/25 + y²/9 = 1 的焦距是', QuestionType.numeric)
          .numeric('8', tol: 0.05, why: 'c = √(25 − 9) = 4，焦距 2c = 8。')
          .knowledge('椭圆'))
      .question(QuestionBuilder('椭圆的离心率 e 的取值范围是', QuestionType.singleChoice)
          .choice(['e > 1', 'e = 1', '0 < e < 1', 'e ≥ 0'], [2],
              why: '椭圆中 0 < c < a，所以 0 < e < 1。')
          .knowledge('椭圆'))
      .question(QuestionBuilder('椭圆 x²/16 + y²/9 = 1 的离心率是', QuestionType.numeric)
          .numeric('0.66', tol: 0.02, why: 'c = √(16 − 9) = √7 ≈ 2.65，e = c/a ≈ 0.66。')
          .knowledge('椭圆'))
      .build(),

  // ───────────── 平面向量 ─────────────
  ExperimentBuilder(
    id: 'math-vector',
    title: '平面向量的数量积',
    subtitle: '改变两个向量的分量，计算模、夹角与数量积',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-geometry',
    kind: ExperimentKind.measure,
  )
      .forGrades([10])
      .duration(25)
      .goal('会计算向量的模与数量积')
      .goal('会用数量积求两向量的夹角')
      .apparatus('坐标纸')
      .model(() => ParamCalcModel(
            params: [
              (key: 'ax', label: '向量 a 的 x 分量', value: 3, min: -5, max: 5, unit: ''),
              (key: 'ay', label: '向量 a 的 y 分量', value: 4, min: -5, max: 5, unit: ''),
              (key: 'bx', label: '向量 b 的 x 分量', value: 1, min: -5, max: 5, unit: ''),
              (key: 'by', label: '向量 b 的 y 分量', value: 2, min: -5, max: 5, unit: ''),
            ],
            template: (p) {
              final ax = p['ax']!, ay = p['ay']!, bx = p['bx']!, by = p['by']!;
              final ma = _sqrt(ax * ax + ay * ay);
              final mb = _sqrt(bx * bx + by * by);
              final dot = ax * bx + ay * by;
              final cos = (ma * mb) == 0 ? 0.0 : dot / (ma * mb);
              final angle = _acos(cos.clamp(-1.0, 1.0)) * 180 / 3.141592653589793;
              return {
                'a的模': ma,
                'b的模': mb,
                '数量积': dot,
                '夹角(°)': angle,
                'ax': ax,
                'ay': ay,
              };
            },
            formula: 'a·b = axbx + ayby，cos θ = a·b / (|a||b|)',
            conclusion: 'a·b = {数量积}，两向量夹角约 {夹角(°)}°。',
          ))
      .step(StepBuilder('设定向量 a = (3, 4)', '观察 a 的模为 5。')
          .when('ay', 4.0))
      .step(StepBuilder('读出 a 的模', '|a| = √(3² + 4²) = 5。')
          .whenNear('a的模', 5.0, 0.05))
      .step(StepBuilder('计算数量积', 'a·b = 3 × 1 + 4 × 2 = 11。')
          .whenNear('数量积', 11.0, 0.2))
      .question(QuestionBuilder('向量 (3, 4) 的模是', QuestionType.numeric)
          .numeric('5', tol: 0.01, why: '|a| = √(3² + 4²) = 5。')
          .knowledge('平面向量'))
      .question(QuestionBuilder('向量 (1, 2) 与 (2, 1) 的数量积是', QuestionType.numeric)
          .numeric('4', tol: 0.01, why: '1 × 2 + 2 × 1 = 4。')
          .knowledge('平面向量'))
      .question(QuestionBuilder('若两向量的数量积为 0，则它们', QuestionType.singleChoice)
          .choice(['平行', '垂直', '相等', '反向'], [1],
              why: 'a·b = 0 且两向量非零时，cos θ = 0，两向量垂直。')
          .knowledge('平面向量'))
      .build(),

  // ───────────── 一元二次不等式 ─────────────
  ExperimentBuilder(
    id: 'math-inequality',
    title: '一元二次不等式的解集',
    subtitle: '借助抛物线图象写出不等式的解集',
    subject: Subject.mathematics,
    stage: GradeStage.senior,
    moduleId: 'math-function',
    kind: ExperimentKind.analyze,
  )
      .forGrades([10])
      .duration(25)
      .goal('理解二次函数图象与不等式解集的关系')
      .goal('会借助判别式判断解集')
      .apparatus('直角坐标系')
      .model(() => ParamCalcModel(
            params: [
              (key: 'a', label: '二次项系数 a', value: 1, min: 1, max: 5, unit: ''),
              (key: 'b', label: '一次项系数 b', value: -2, min: -5, max: 5, unit: ''),
              (key: 'c', label: '常数项 c', value: -3, min: -6, max: 6, unit: ''),
            ],
            template: (p) {
              final a = p['a']!, b = p['b']!, c = p['c']!;
              final delta = b * b - 4 * a * c;
              final hasRoots = delta >= 0;
              final r1 = hasRoots ? (-b - _sqrt(delta)) / (2 * a) : 0.0;
              final r2 = hasRoots ? (-b + _sqrt(delta)) / (2 * a) : 0.0;
              return {
                'a': a,
                'b': b,
                'c': c,
                '判别式': delta,
                '小根': r1,
                '大根': r2,
                '解集长度': hasRoots ? (r2 - r1).abs() : 0.0,
              };
            },
            formula: 'ax² + bx + c < 0 的解集由开口方向与判别式共同决定',
            conclusion: '判别式 Δ = {判别式}，两根之差为 {解集长度}。',
          ))
      .step(StepBuilder('让开口向上', '把二次项系数 a 保持为正数。')
          .when('a', 1.0))
      .step(StepBuilder('让判别式大于 0', '把 b 调成 −2、c 调成 −3，Δ = 16。')
          .atLeast('判别式', 1.0))
      .step(StepBuilder('观察解集长度', '两根为 −1 与 3，区间长度为 4。')
          .whenNear('解集长度', 4.0, 0.1))
      .question(QuestionBuilder('不等式 x² − 4 < 0 的解集是', QuestionType.singleChoice)
          .choice(['x < −2', '−2 < x < 2', 'x > 2', 'R'], [1],
              why: 'x² < 4，所以 −2 < x < 2。')
          .knowledge('一元二次不等式'))
      .question(QuestionBuilder('不等式 x² + 1 > 0 的解集是', QuestionType.singleChoice)
          .choice(['R', '空集', 'x > 1', 'x < −1'], [0],
              why: 'x² + 1 恒大于 0，所以解集是全体实数 R。')
          .knowledge('一元二次不等式'))
      .question(QuestionBuilder('不等式 x² − 2x + 1 ≤ 0 的解集是', QuestionType.singleChoice)
          .choice(['x = 1', '空集', 'R', 'x ≠ 1'], [0],
              why: '左边是完全平方 (x − 1)² ≤ 0，只能等于 0，所以 x = 1。')
          .knowledge('一元二次不等式'))
      .build(),
];

double _sin(double rad) => m.sin(rad);
double _cos(double rad) => m.cos(rad);
double _tan(double rad) => m.tan(rad);
double _sqrt(double v) => v <= 0 ? 0 : m.sqrt(v);
double _acos(double v) => m.acos(v);
