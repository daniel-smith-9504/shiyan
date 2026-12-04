import '../domain/models.dart';
import '../domain/textbook.dart';

/// 教材章节树。
///
/// 每个版本按自己的册次与章节编排实验；没有对应实验的章节保留为空章节，
/// 页面上会显示「该章节实验正在制作」，方便看出覆盖进度。
///
/// 章节标题以各版教材实际目录为准；实验 id 必须存在于 [Catalog] 中，
/// 由 `textbook_test.dart` 校验。
class Textbooks {
  const Textbooks._();

  /// 全部章节
  static List<TextbookChapter> get all => [
        ..._renjiaoJuniorPhysics,
        ..._renjiaoSeniorPhysics,
        ..._renjiaoJuniorChemistry,
        ..._renjiaoSeniorChemistry,
        ..._renjiaoJuniorBiology,
        ..._renjiaoSeniorBiology,
        ..._renjiaoJuniorMath,
        ..._renjiaoSeniorMath,
        ..._hukeJuniorPhysics,
        ..._sujiaoJuniorBiology,
        ..._sujiaoSeniorBiology,
        ..._beishidaJuniorMath,
        ..._beishidaSeniorMath,
      ];

  /// 某版本 + 学科 + 学段的全部章节（按册次与章节顺序）
  static List<TextbookChapter> chaptersOf(
    Textbook textbook,
    Subject subject,
    GradeStage stage,
  ) =>
      all
          .where((c) =>
              c.textbook == textbook &&
              c.subject == subject &&
              c.stage == stage)
          .toList();

  /// 某版本涉及的册次列表（保持首次出现顺序）
  static List<String> volumesOf(
    Textbook textbook,
    Subject subject,
    GradeStage stage,
  ) {
    final result = <String>[];
    for (final c in chaptersOf(textbook, subject, stage)) {
      if (!result.contains(c.volume)) result.add(c.volume);
    }
    return result;
  }

  /// 某版本 + 学科 + 学段是否有章节数据
  static bool hasChapters(
          Textbook textbook, Subject subject, GradeStage stage) =>
      all.any((c) =>
          c.textbook == textbook &&
          c.subject == subject &&
          c.stage == stage);

  /// 一个实验出现在哪些章节里
  static List<TextbookChapter> chaptersForExperiment(String experimentId) =>
      all.where((c) => c.experimentIds.contains(experimentId)).toList();

  /// 尚未被任何教材章节收录的实验 id
  static List<String> unmappedExperimentIds(List<String> allExperimentIds) {
    final mapped = <String>{};
    for (final c in all) {
      mapped.addAll(c.experimentIds);
    }
    return allExperimentIds.where((id) => !mapped.contains(id)).toList();
  }
}

TextbookChapter _c(
  Textbook textbook,
  Subject subject,
  GradeStage stage,
  String volume,
  String title,
  List<String> ids, {
  String section = '',
}) =>
    TextbookChapter(
      id: '${textbook.name}-${subject.name}-${stage.name}-$title',
      textbook: textbook,
      subject: subject,
      stage: stage,
      volume: volume,
      title: title,
      section: section,
      experimentIds: ids,
    );

const _phy = Subject.physics;
const _chem = Subject.chemistry;
const _bio = Subject.biology;
const _math = Subject.mathematics;
const _jr = GradeStage.junior;
const _sr = GradeStage.senior;

// ═════════════════════════════ 人教版 · 初中物理 ═════════════════════════════
final List<TextbookChapter> _renjiaoJuniorPhysics = [
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第一章 机械运动', const [
    'phy-average-speed',
  ], section: '第1节 长度和时间的测量 / 第3节 运动的快慢'),
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第二章 声现象', const [
    'phy-sound-property',
  ], section: '第2节 声音的特性'),
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第三章 物态变化', const [
    'phy-melting',
    'phy-boiling',
  ], section: '第2节 熔化和凝固 / 第3节 汽化和液化'),
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第四章 光现象', const [
    'phy-shadow',
    'phy-reflection',
    'phy-mirror',
    'phy-refraction',
    'phy-dispersion',
  ], section: '光的直线传播 / 反射 / 平面镜成像 / 折射 / 色散'),
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第五章 透镜及其应用', const [
    'phy-focal-length',
    'phy-lens',
    'phy-eye',
  ], section: '透镜 / 凸透镜成像的规律 / 眼睛和眼镜'),
  _c(Textbook.renjiao, _phy, _jr, '八年级上册', '第六章 质量与密度', const [
    'phy-density',
  ], section: '第3节 测量物质的密度'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第七章 力', const [
    'phy-force-element',
    'phy-spring-scale',
    'phy-gravity',
  ], section: '力 / 弹力 / 重力'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第八章 运动和力', const [
    'phy-inertia',
    'phy-friction',
    'phy-friction-factor',
    'phy-force-vector',
  ], section: '牛顿第一定律 / 摩擦力'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第九章 压强', const [
    'phy-pressure',
  ], section: '第2节 液体的压强'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第十章 浮力', const [
    'phy-buoyancy',
    'phy-float-sink',
  ], section: '阿基米德原理 / 物体的浮沉条件及应用'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第十一章 功和机械能', const [
    'phy-work-power',
    'phy-energy',
    'phy-ke-pe',
  ], section: '功 / 动能和势能 / 机械能及其转化'),
  _c(Textbook.renjiao, _phy, _jr, '八年级下册', '第十二章 简单机械', const [
    'phy-lever',
    'phy-pulley',
    'phy-incline',
    'phy-wheel-axle',
  ], section: '杠杆 / 滑轮 / 机械效率'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十三章 内能', const [
    'phy-specific-heat',
    'phy-heat-transfer',
    'phy-heat-way',
    'phy-heat-balance',
  ], section: '分子热运动 / 内能 / 比热容'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十四章 内能的利用', const [
    'phy-fuel-heat',
  ], section: '热机 / 热机的效率 / 能量的转化和守恒'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十五章 电流和电路', const [
    'phy-circuit',
    'phy-series',
    'phy-parallel',
  ], section: '串联和并联 / 串并联电路中电流的规律'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十六章 电压 电阻', const [
    'phy-rheostat',
  ], section: '电压 / 电阻 / 变阻器'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十七章 欧姆定律', const [
    'phy-ohm',
  ], section: '电流与电压和电阻的关系 / 欧姆定律'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十八章 电功率', const [
    'phy-meter',
    'phy-power',
    'phy-joule',
  ], section: '电能 电功 / 测量小灯泡的电功率 / 焦耳定律'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第十九章 生活用电', const [
    'phy-household',
  ], section: '家庭电路 / 安全用电'),
  _c(Textbook.renjiao, _phy, _jr, '九年级全一册', '第二十章 电与磁', const [
    'phy-electromagnet',
    'phy-induction-coil',
  ], section: '电磁铁 电磁继电器 / 磁生电'),
  _c(Textbook.renjiao, _phy, _jr, '拓展探究', '课本之外的经典实验', const [
    'phy-pendulum',
    'phy-spring',
    'phy-projectile',
    'phy-fall',
  ], section: '单摆 / 弹簧振子 / 平抛 / 自由落体'),
];

// ═════════════════════════════ 人教版 · 高中物理 ═════════════════════════════
final List<TextbookChapter> _renjiaoSeniorPhysics = [
  _c(Textbook.renjiao, _phy, _sr, '必修第一册', '第一章 运动的描述', const [
    'phy-senior-motion',
  ], section: '位置变化 / 速度 / 加速度'),
  _c(Textbook.renjiao, _phy, _sr, '必修第一册', '第二章 匀变速直线运动的研究', const [
    'phy-senior-uniform',
    'phy-senior-chase',
  ], section: '匀变速直线运动 / 追及相遇'),
  _c(Textbook.renjiao, _phy, _sr, '必修第一册', '第三章 相互作用——力', const [
    'phy-force-vector',
  ], section: '重力与弹力 / 摩擦力 / 力的合成与分解'),
  _c(Textbook.renjiao, _phy, _sr, '必修第一册', '第四章 运动和力的关系', const [
    'phy-senior-newton',
    'phy-senior-newton3',
  ], section: '牛顿第二定律 / 牛顿第三定律'),
  _c(Textbook.renjiao, _phy, _sr, '必修第二册', '第五章 抛体运动', const [
    'phy-projectile',
  ], section: '曲线运动 / 平抛运动'),
  _c(Textbook.renjiao, _phy, _sr, '必修第二册', '第六章 圆周运动', const [
    'phy-senior-circular',
  ], section: '向心力 / 向心加速度'),
  _c(Textbook.renjiao, _phy, _sr, '必修第二册', '第七章 万有引力与宇宙航行', const [
    'phy-senior-gravity',
  ], section: '万有引力定律 / 宇宙速度'),
  _c(Textbook.renjiao, _phy, _sr, '必修第二册', '第八章 机械能守恒定律', const [
    'phy-senior-work-energy',
    'phy-energy',
    'phy-work-power',
  ], section: '功与功率 / 动能定理 / 机械能守恒'),
  _c(Textbook.renjiao, _phy, _sr, '必修第三册', '第九章 静电场及其应用', const [
    'phy-senior-coulomb',
    'phy-senior-field',
    'phy-senior-charge',
  ], section: '库仑定律 / 电场强度 / 带电粒子在电场中的运动'),
  _c(Textbook.renjiao, _phy, _sr, '必修第三册', '第十章 静电场中的能量', const [
    'phy-senior-capacitor',
  ], section: '电势差 / 电容器的电容'),
  _c(Textbook.renjiao, _phy, _sr, '必修第三册', '第十一章 电路及其应用', const [
    'phy-senior-resist-law',
    'phy-senior-equivalent',
    'phy-senior-source',
    'phy-senior-electro',
  ], section: '电阻定律 / 串联并联 / 闭合电路欧姆定律'),
  _c(Textbook.renjiao, _phy, _sr, '必修第三册', '第十二章 电能 能量守恒定律', const [
    'phy-senior-motor',
    'phy-joule',
  ], section: '电路中的能量转化 / 焦耳定律'),
  _c(Textbook.renjiao, _phy, _sr, '选择性必修第一册', '第一章 动量守恒定律', const [
    'phy-senior-collision',
  ], section: '动量 / 动量守恒定律'),
  _c(Textbook.renjiao, _phy, _sr, '选择性必修第一册', '第二章 机械振动', const [
    'phy-pendulum',
    'phy-spring',
  ], section: '简谐运动 / 单摆'),
  _c(Textbook.renjiao, _phy, _sr, '选择性必修第一册', '第三章 机械波', const [
    'phy-senior-wave',
  ], section: '波的形成 / 波长 频率和波速'),
  _c(Textbook.renjiao, _phy, _sr, '选择性必修第一册', '第四章 光', const [
    'phy-senior-interference',
    'phy-senior-total-reflection',
    'phy-polarization',
  ], section: '光的干涉 / 全反射 / 光的偏振'),
  _c(Textbook.renjiao, _phy, _sr, '选择性必修第二册', '第二章 电磁感应', const [
    'phy-induction',
    'phy-induction-coil',
  ], section: '楞次定律 / 法拉第电磁感应定律'),
];

// ═════════════════════════════ 人教版 · 初中化学 ═════════════════════════════
final List<TextbookChapter> _renjiaoJuniorChemistry = [
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第一单元 走进化学世界', const [
    'chem-balance',
  ], section: '物质的变化和性质 / 走进化学实验室'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第二单元 我们周围的空气', const [
    'chem-air',
    'chem-air-component',
  ], section: '空气 / 氧气 / 制取氧气'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第三单元 物质构成的奥秘', const [
    'chem-atom',
  ], section: '分子和原子 / 原子的结构 / 元素'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第四单元 自然界的水', const [
    'chem-water',
    'chem-formula',
  ], section: '水的净化 / 水的组成 / 化学式与化合价'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第五单元 化学方程式', const [
    'chem-mass-conservation',
    'chem-mass-conservation-detail',
    'chem-equation-balance',
  ], section: '质量守恒定律 / 如何正确书写化学方程式'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第六单元 碳和碳的氧化物', const [
    'chem-carbon',
  ], section: '金刚石 石墨和C60 / 二氧化碳制取 / 一氧化碳'),
  _c(Textbook.renjiao, _chem, _jr, '九年级上册', '第七单元 燃料及其利用', const [
    'chem-combustion',
  ], section: '燃烧和灭火 / 燃料的合理利用与开发'),
  _c(Textbook.renjiao, _chem, _jr, '九年级下册', '第八单元 金属和金属材料', const [
    'chem-metal-activity',
    'chem-metal',
  ], section: '金属材料 / 金属的化学性质'),
  _c(Textbook.renjiao, _chem, _jr, '九年级下册', '第九单元 溶液', const [
    'chem-solution',
    'chem-solubility',
  ], section: '溶液的形成 / 溶解度 / 溶质的质量分数'),
  _c(Textbook.renjiao, _chem, _jr, '九年级下册', '第十单元 酸和碱', const [
    'chem-acid',
    'chem-neutralization',
    'chem-indicator',
  ], section: '常见的酸和碱 / 中和反应 / pH'),
  _c(Textbook.renjiao, _chem, _jr, '九年级下册', '第十一单元 盐 化肥', const [
    'chem-salt',
  ], section: '生活中常见的盐 / 化学肥料'),
  _c(Textbook.renjiao, _chem, _jr, '九年级下册', '第十二单元 化学与生活', const [
    'chem-life',
  ], section: '人类重要的营养物质 / 化学元素与人体健康 / 有机合成材料'),
];

// ═════════════════════════════ 人教版 · 高中化学 ═════════════════════════════
final List<TextbookChapter> _renjiaoSeniorChemistry = [
  _c(Textbook.renjiao, _chem, _sr, '必修第一册', '第一章 物质及其变化', const [
    'chem-redox',
    'chem-electrolyte',
  ], section: '离子反应 / 氧化还原反应'),
  _c(Textbook.renjiao, _chem, _sr, '必修第一册', '第二章 海水中的重要元素——钠和氯', const [
    'chem-gas',
  ], section: '钠及其化合物 / 氯及其化合物 / 物质的量'),
  _c(Textbook.renjiao, _chem, _sr, '必修第一册', '第三章 铁 金属材料', const [
    'chem-metal-acid',
  ], section: '铁及其化合物 / 金属材料'),
  _c(Textbook.renjiao, _chem, _sr, '必修第一册', '第四章 物质结构 元素周期律', const [
    'chem-periodic',
  ], section: '原子结构与元素周期表 / 元素周期律'),
  _c(Textbook.renjiao, _chem, _sr, '必修第二册', '第五章 化工生产中的重要非金属元素', const [
    'chem-nonmetal',
  ], section: '硫及其化合物 / 氮及其化合物 / 无机非金属材料'),
  _c(Textbook.renjiao, _chem, _sr, '必修第二册', '第六章 化学反应与能量', const [
    'chem-enthalpy',
    'chem-galvanic',
  ], section: '化学反应与能量变化 / 化学反应的速率与限度'),
  _c(Textbook.renjiao, _chem, _sr, '必修第二册', '第七章 有机化合物', const [
    'chem-organic',
  ], section: '乙烯 / 乙醇 / 乙酸 / 基本营养物质'),
  _c(Textbook.renjiao, _chem, _sr, '必修第二册', '第八章 化学与可持续发展', const [],
      section: '自然资源的开发利用 / 环境保护'),
  _c(Textbook.renjiao, _chem, _sr, '选择性必修1', '第一章 化学反应的热效应', const [
    'chem-enthalpy',
  ], section: '反应热 / 盖斯定律'),
  _c(Textbook.renjiao, _chem, _sr, '选择性必修1', '第二章 化学反应速率与化学平衡', const [
    'chem-rate',
    'chem-equilibrium',
  ], section: '化学反应速率 / 化学平衡'),
  _c(Textbook.renjiao, _chem, _sr, '选择性必修1', '第三章 水溶液中的离子反应与平衡', const [
    'chem-concentration',
    'chem-dilution',
    'chem-solution-prep',
    'chem-solubility',
  ], section: '电离平衡 / 水的电离 / 盐类水解 / 沉淀溶解平衡'),
  _c(Textbook.renjiao, _chem, _sr, '选择性必修1', '第四章 化学反应与电能', const [
    'chem-galvanic',
    'chem-electrolytic',
  ], section: '原电池 / 电解池'),
  _c(Textbook.renjiao, _chem, _sr, '物质结构与性质', '原子结构与性质', const [
    'chem-mole',
    'chem-mole-particles',
  ], section: '原子结构 / 元素性质'),
];

// ═════════════════════════════ 人教版 · 初中生物 ═════════════════════════════
final List<TextbookChapter> _renjiaoJuniorBiology = [
  _c(Textbook.renjiao, _bio, _jr, '七年级上册', '第一单元 生物和生物圈', const [
    'bio-jr-ecosystem',
  ], section: '认识生物 / 了解生物圈 / 生态系统'),
  _c(Textbook.renjiao, _bio, _jr, '七年级上册', '第二单元 生物体的结构层次', const [
    'bio-microscope',
    'bio-cell-structure',
  ], section: '细胞是生命活动的基本单位 / 细胞怎样构成生物体'),
  _c(Textbook.renjiao, _bio, _jr, '七年级上册', '第三单元 生物圈中的绿色植物', const [
    'bio-jr-photosynthesis',
    'bio-jr-respiration',
    'bio-jr-transpiration',
  ], section: '绿色植物的光合作用 / 呼吸作用 / 蒸腾作用'),
  _c(Textbook.renjiao, _bio, _jr, '七年级下册', '第四单元 生物圈中的人', const [
    'bio-jr-digestion',
    'bio-blood-gas',
    'bio-jr-reflex',
  ], section: '人体的营养 / 呼吸 / 物质运输 / 生命活动的调节'),
  _c(Textbook.renjiao, _bio, _jr, '八年级上册', '第五单元 生物圈中的其他生物', const [
    'bio-virus',
  ], section: '动物的主要类群 / 细菌和真菌 / 病毒'),
  _c(Textbook.renjiao, _bio, _jr, '八年级上册', '第六单元 生物的多样性及其保护', const [
    'bio-biodiversity',
  ], section: '认识生物的多样性 / 保护生物的多样性'),
  _c(Textbook.renjiao, _bio, _jr, '八年级下册', '第七单元 生物圈中生命的延续和发展', const [
    'bio-jr-genetics',
    'bio-sex-linked',
  ], section: '生物的遗传和变异 / 生物的进化'),
  _c(Textbook.renjiao, _bio, _jr, '八年级下册', '第八单元 健康地生活', const [],
      section: '传染病和免疫 / 用药与急救 / 了解自己增进健康'),
];

// ═════════════════════════════ 人教版 · 高中生物 ═════════════════════════════
final List<TextbookChapter> _renjiaoSeniorBiology = [
  _c(Textbook.renjiao, _bio, _sr, '必修1 分子与细胞', '第5章 细胞的能量供应和利用', const [
    'bio-enzyme',
    'bio-respiration',
    'bio-respiration-detail',
  ], section: '降低化学反应活化能的酶 / 细胞的能量“货币”ATP / 细胞呼吸'),
  _c(Textbook.renjiao, _bio, _sr, '必修1 分子与细胞', '第6章 细胞的生命历程', const [
    'bio-cell-division',
  ], section: '细胞的增殖 / 细胞的分化'),
  _c(Textbook.renjiao, _bio, _sr, '必修2 遗传与进化', '第2章 基因和染色体的关系', const [
    'bio-meiosis',
    'bio-sex-linked',
  ], section: '减数分裂和受精作用 / 伴性遗传'),
  _c(Textbook.renjiao, _bio, _sr, '必修2 遗传与进化', '第3章 基因的本质', const [
    'bio-protein',
  ], section: 'DNA的复制 / 基因指导蛋白质的合成'),
  _c(Textbook.renjiao, _bio, _sr, '必修2 遗传与进化', '第5章 基因突变及其他变异', const [
    'bio-mutation',
    'bio-inheritance-probability',
  ], section: '基因突变和基因重组 / 遗传病的患病概率'),
  _c(Textbook.renjiao, _bio, _sr, '选择性必修1 稳态与调节', '第2章 神经调节', const [
    'bio-reflex',
    'bio-nerve-impulse',
  ], section: '神经调节的结构基础 / 神经冲动的产生和传导'),
  _c(Textbook.renjiao, _bio, _sr, '选择性必修2 生物与环境', '第1章 种群及其动态', const [
    'bio-population',
  ], section: '种群的数量特征 / 种群数量的变化'),
  _c(Textbook.renjiao, _bio, _sr, '选择性必修2 生物与环境', '第2章 群落及其演替', const [
    'bio-succession',
  ], section: '群落的结构 / 群落的演替'),
  _c(Textbook.renjiao, _bio, _sr, '选择性必修2 生物与环境', '第3章 生态系统及其稳定性', const [
    'bio-energy-flow',
    'bio-energy-flow-detail',
    'bio-carbon-cycle',
    'bio-carbon-cycle-detail',
    'bio-ecosystem',
  ], section: '生态系统的结构 / 能量流动 / 物质循环'),
];

// ═════════════════════════════ 人教版 · 初中数学 ═════════════════════════════
final List<TextbookChapter> _renjiaoJuniorMath = [
  _c(Textbook.renjiao, _math, _jr, '七年级上册', '第一章 有理数', const [],
      section: '正数和负数 / 有理数的运算'),
  _c(Textbook.renjiao, _math, _jr, '七年级上册', '第三章 一元一次方程', const [],
      section: '等式的性质 / 解一元一次方程'),
  _c(Textbook.renjiao, _math, _jr, '七年级上册', '第四章 几何图形初步', const [
    'math-solid-volume',
  ], section: '几何图形 / 直线 射线 线段 / 角'),
  _c(Textbook.renjiao, _math, _jr, '七年级下册', '第七章 平面直角坐标系', const [],
      section: '平面直角坐标系 / 坐标方法的简单应用'),
  _c(Textbook.renjiao, _math, _jr, '七年级下册', '第十章 数据的收集、整理与描述', const [],
      section: '统计调查 / 直方图'),
  _c(Textbook.renjiao, _math, _jr, '八年级上册', '第十一章 三角形', const [],
      section: '三角形的边角关系 / 多边形及其内角和'),
  _c(Textbook.renjiao, _math, _jr, '八年级上册', '第十三章 轴对称', const [],
      section: '轴对称 / 等腰三角形'),
  _c(Textbook.renjiao, _math, _jr, '八年级下册', '第十七章 勾股定理', const [
    'math-triangle-pythagoras',
  ], section: '勾股定理 / 勾股定理的逆定理'),
  _c(Textbook.renjiao, _math, _jr, '八年级下册', '第十九章 一次函数', const [
    'math-linear-function',
  ], section: '函数 / 一次函数 / 课题学习'),
  _c(Textbook.renjiao, _math, _jr, '八年级下册', '第二十章 数据的分析', const [
    'math-statistics-chart',
  ], section: '数据的集中趋势 / 数据的波动程度'),
  _c(Textbook.renjiao, _math, _jr, '九年级上册', '第二十一章 一元二次方程', const [
    'math-quadratic-equation',
  ], section: '一元二次方程的解法 / 根与系数的关系'),
  _c(Textbook.renjiao, _math, _jr, '九年级上册', '第二十二章 二次函数', const [
    'math-quadratic-function',
  ], section: '二次函数的图象和性质 / 实际问题与二次函数'),
  _c(Textbook.renjiao, _math, _jr, '九年级上册', '第二十四章 圆', const [
    'math-circle-area',
  ], section: '圆的有关性质 / 点和圆、直线和圆的位置关系 / 正多边形和圆'),
  _c(Textbook.renjiao, _math, _jr, '九年级上册', '第二十五章 概率初步', const [
    'math-probability',
  ], section: '随机事件与概率 / 用列举法求概率'),
  _c(Textbook.renjiao, _math, _jr, '九年级下册', '第二十六章 反比例函数', const [
    'math-inverse-proportion',
  ], section: '反比例函数 / 实际问题与反比例函数'),
  _c(Textbook.renjiao, _math, _jr, '九年级下册', '第二十七章 相似', const [
    'math-similar-triangle',
  ], section: '相似三角形 / 位似'),
  _c(Textbook.renjiao, _math, _jr, '九年级下册', '第二十八章 锐角三角函数', const [
    'math-trig-ratio',
  ], section: '锐角三角函数 / 解直角三角形'),
];

// ═════════════════════════════ 人教版 · 高中数学 ═════════════════════════════
final List<TextbookChapter> _renjiaoSeniorMath = [
  _c(Textbook.renjiao, _math, _sr, '必修第一册', '第一章 集合与常用逻辑用语', const [],
      section: '集合 / 充分条件与必要条件'),
  _c(Textbook.renjiao, _math, _sr, '必修第一册', '第二章 一元二次函数、方程和不等式', const [
    'math-inequality',
  ], section: '等式性质与不等式性质 / 基本不等式'),
  _c(Textbook.renjiao, _math, _sr, '必修第一册', '第三章 函数的概念与性质', const [],
      section: '函数的概念 / 函数的表示 / 幂函数'),
  _c(Textbook.renjiao, _math, _sr, '必修第一册', '第四章 指数函数与对数函数', const [
    'math-exponential',
    'math-logarithm',
  ], section: '指数函数 / 对数函数 / 函数的应用'),
  _c(Textbook.renjiao, _math, _sr, '必修第一册', '第五章 三角函数', const [
    'math-trig-function',
  ], section: '三角函数的概念 / 图象与性质 / 三角恒等变换'),
  _c(Textbook.renjiao, _math, _sr, '必修第二册', '第六章 平面向量及其应用', const [
    'math-vector',
  ], section: '平面向量的运算 / 正弦定理与余弦定理'),
  _c(Textbook.renjiao, _math, _sr, '必修第二册', '第八章 立体几何初步', const [],
      section: '空间几何体 / 点线面的位置关系'),
  _c(Textbook.renjiao, _math, _sr, '必修第二册', '第十章 概率', const [],
      section: '随机事件与概率 / 事件的相互独立性'),
  _c(Textbook.renjiao, _math, _sr, '选择性必修第一册', '第三章 圆锥曲线的方程', const [
    'math-conic',
  ], section: '椭圆 / 双曲线 / 抛物线'),
  _c(Textbook.renjiao, _math, _sr, '选择性必修第二册', '第四章 数列', const [
    'math-sequence',
  ], section: '等差数列 / 等比数列 / 数学归纳法'),
  _c(Textbook.renjiao, _math, _sr, '选择性必修第二册', '第五章 一元函数的导数及其应用', const [
    'math-derivative',
  ], section: '导数的概念及其意义 / 导数的运算 / 导数在研究函数中的应用'),
  _c(Textbook.renjiao, _math, _sr, '选择性必修第三册', '第七章 随机变量及其分布', const [],
      section: '条件概率 / 离散型随机变量 / 正态分布'),
];

// ═════════════════════════════ 沪科版 · 初中物理 ═════════════════════════════
final List<TextbookChapter> _hukeJuniorPhysics = [
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第二章 运动的世界', const [
    'phy-average-speed',
  ], section: '动与静 / 长度与时间的测量 / 快与慢'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第三章 声的世界', const [
    'phy-sound-property',
  ], section: '声音的产生与传播 / 声音的特性 / 超声与次声'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第四章 多彩的光', const [
    'phy-shadow',
    'phy-reflection',
    'phy-mirror',
    'phy-refraction',
    'phy-dispersion',
    'phy-lens',
    'phy-focal-length',
    'phy-eye',
  ], section: '光的传播 / 光的反射 / 光的折射 / 凸透镜成像'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第五章 质量与密度', const [
    'phy-density',
  ], section: '质量 / 学习使用天平和量筒 / 科学探究：物质的密度'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第六章 熟悉而陌生的力', const [
    'phy-force-element',
    'phy-spring-scale',
    'phy-gravity',
    'phy-friction',
  ], section: '力 / 弹力 / 重力 / 摩擦力'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第七章 力与运动', const [
    'phy-inertia',
    'phy-force-vector',
  ], section: '科学探究：牛顿第一定律 / 力的合成'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第八章 压强', const [
    'phy-pressure',
  ], section: '压强 / 液体压强 / 空气的“力量” / 流体压强与流速'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第九章 浮力', const [
    'phy-buoyancy',
    'phy-float-sink',
  ], section: '认识浮力 / 阿基米德原理 / 物体的浮与沉'),
  _c(Textbook.huke, _phy, _jr, '八年级全一册', '第十章 机械与人', const [
    'phy-lever',
    'phy-pulley',
    'phy-incline',
    'phy-wheel-axle',
    'phy-work-power',
    'phy-energy',
  ], section: '杠杆 / 滑轮 / 机械效率 / 功与功率 / 机械能'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十二章 温度与物态变化', const [
    'phy-melting',
    'phy-boiling',
  ], section: '温度与温度计 / 熔化和凝固 / 汽化和液化'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十三章 内能与热机', const [
    'phy-specific-heat',
    'phy-heat-transfer',
    'phy-fuel-heat',
  ], section: '物体的内能 / 科学探究：物质的比热容 / 内燃机'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十四章 了解电路', const [
    'phy-circuit',
    'phy-series',
    'phy-parallel',
  ], section: '电是什么 / 让电灯发光 / 连接串联和并联电路'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十五章 探究电路', const [
    'phy-rheostat',
    'phy-ohm',
  ], section: '电阻和变阻器 / 科学探究：欧姆定律'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十六章 电流做功与电功率', const [
    'phy-meter',
    'phy-power',
    'phy-joule',
  ], section: '电流做功 / 电功率 / 焦耳定律'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十七章 从指南针到磁浮列车', const [
    'phy-electromagnet',
  ], section: '磁是什么 / 电流的磁场 / 电磁铁'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十八章 电能从哪里来', const [
    'phy-induction-coil',
  ], section: '电能的产生 / 科学探究：怎样产生感应电流'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第十九章 走进信息时代', const [],
      section: '感受信息 / 让信息“飞”起来 / 踏上信息高速公路'),
  _c(Textbook.huke, _phy, _jr, '九年级全一册', '第二十章 能源、材料与社会', const [],
      section: '能量的转化与守恒 / 能源的开发与利用 / 材料的开发和利用'),
];

// ═════════════════════════════ 苏教版 · 初中生物 ═════════════════════════════
final List<TextbookChapter> _sujiaoJuniorBiology = [
  _c(Textbook.sujiao, _bio, _jr, '七年级上册', '第1章 生物学——研究生命的科学', const [],
      section: '生物与生物学 / 生物学的基本研究方法'),
  _c(Textbook.sujiao, _bio, _jr, '七年级上册', '第2章 生物体的结构层次', const [
    'bio-microscope',
    'bio-cell-structure',
  ], section: '生物学是探索生命的科学 / 细胞的结构与功能'),
  _c(Textbook.sujiao, _bio, _jr, '七年级上册', '第3章 生物圈中的绿色植物', const [
    'bio-jr-photosynthesis',
    'bio-jr-transpiration',
  ], section: '绿色植物的光合作用 / 蒸腾作用'),
  _c(Textbook.sujiao, _bio, _jr, '七年级下册', '第9章 人的食物来自环境', const [
    'bio-jr-digestion',
  ], section: '人体需要的主要营养物质 / 人体的消化与吸收'),
  _c(Textbook.sujiao, _bio, _jr, '七年级下册', '第10章 人体内的物质运输和能量供给', const [
    'bio-blood-gas',
    'bio-jr-respiration',
  ], section: '血液和血型 / 人体的呼吸 / 人体能量的供给'),
  _c(Textbook.sujiao, _bio, _jr, '七年级下册', '第12章 人体生命活动的调节', const [
    'bio-jr-reflex',
  ], section: '人体的神经调节 / 激素调节'),
  _c(Textbook.sujiao, _bio, _jr, '八年级上册', '第14章 丰富多彩的生物世界', const [
    'bio-virus',
  ], section: '五彩缤纷的植物世界 / 千姿百态的动物世界 / 神奇的微生物'),
  _c(Textbook.sujiao, _bio, _jr, '八年级上册', '第15章 生物多样性及其保护', const [
    'bio-biodiversity',
  ], section: '生物多样性 / 保护生物多样性的艰巨使命'),
  _c(Textbook.sujiao, _bio, _jr, '八年级上册', '第16章 动物的运动和行为', const [],
      section: '动物的运动 / 动物的行为'),
  _c(Textbook.sujiao, _bio, _jr, '八年级上册', '第20章 生物圈是最大的生态系统', const [
    'bio-jr-ecosystem',
    'bio-energy-flow',
  ], section: '生物圈 / 生态系统的结构和功能'),
  _c(Textbook.sujiao, _bio, _jr, '八年级下册', '第21章 生物的遗传和变异', const [
    'bio-jr-genetics',
    'bio-sex-linked',
    'bio-inheritance-probability',
  ], section: '遗传的物质基础 / 人的性状和遗传 / 生物的变异'),
  _c(Textbook.sujiao, _bio, _jr, '八年级下册', '第22章 生物的进化', const [
    'bio-mutation',
  ], section: '生物进化的证据 / 生物进化的原因'),
  _c(Textbook.sujiao, _bio, _jr, '八年级下册', '第24章 人类对生物圈的影响', const [],
      section: '人类影响环境 / 环境保护'),
  _c(Textbook.sujiao, _bio, _jr, '八年级下册', '第26章 健康地生活', const [],
      section: '珍爱生命 / 关注健康'),
];

// ═════════════════════════════ 苏教版 · 高中生物 ═════════════════════════════
final List<TextbookChapter> _sujiaoSeniorBiology = [
  _c(Textbook.sujiao, _bio, _sr, '必修1 分子与细胞', '第3章 细胞中能量的转换和利用', const [
    'bio-enzyme',
    'bio-respiration',
    'bio-respiration-detail',
  ], section: '生命活动需要酶和能源物质 / 细胞呼吸'),
  _c(Textbook.sujiao, _bio, _sr, '必修1 分子与细胞', '第4章 细胞增殖、分化、衰老和死亡', const [
    'bio-cell-division',
  ], section: '细胞增殖 / 细胞分化'),
  _c(Textbook.sujiao, _bio, _sr, '必修2 遗传与进化', '第2章 遗传的染色体学说', const [
    'bio-meiosis',
    'bio-sex-linked',
    'bio-genetics',
  ], section: '减数分裂 / 性染色体与伴性遗传'),
  _c(Textbook.sujiao, _bio, _sr, '必修2 遗传与进化', '第3章 遗传的分子基础', const [
    'bio-protein',
  ], section: 'DNA是主要的遗传物质 / 基因表达'),
  _c(Textbook.sujiao, _bio, _sr, '必修2 遗传与进化', '第5章 生物的进化', const [
    'bio-mutation',
  ], section: '生物进化理论 / 生物多样性'),
  _c(Textbook.sujiao, _bio, _sr, '选择性必修1 稳态与调节', '第2章 神经调节', const [
    'bio-reflex',
    'bio-nerve-impulse',
  ], section: '神经调节的基本方式 / 神经冲动的传导'),
  _c(Textbook.sujiao, _bio, _sr, '选择性必修2 生物与环境', '第1章 种群', const [
    'bio-population',
  ], section: '种群特征 / 种群数量变化'),
  _c(Textbook.sujiao, _bio, _sr, '选择性必修2 生物与环境', '第2章 群落', const [
    'bio-succession',
  ], section: '群落的结构 / 群落的演替'),
  _c(Textbook.sujiao, _bio, _sr, '选择性必修2 生物与环境', '第3章 生态系统', const [
    'bio-energy-flow',
    'bio-energy-flow-detail',
    'bio-carbon-cycle',
    'bio-carbon-cycle-detail',
    'bio-ecosystem',
  ], section: '生态系统的结构 / 能量流动 / 物质循环'),
];

// ═════════════════════════════ 北师大版 · 初中数学 ═════════════════════════════
final List<TextbookChapter> _beishidaJuniorMath = [
  _c(Textbook.beishida, _math, _jr, '七年级上册', '第一章 丰富的图形世界', const [
    'math-solid-volume',
  ], section: '生活中的立体图形 / 展开与折叠'),
  _c(Textbook.beishida, _math, _jr, '七年级上册', '第三章 整式及其加减', const [],
      section: '字母表示数 / 整式的加减'),
  _c(Textbook.beishida, _math, _jr, '七年级上册', '第五章 一元一次方程', const [],
      section: '认识一元一次方程 / 求解一元一次方程'),
  _c(Textbook.beishida, _math, _jr, '七年级上册', '第六章 数据的收集与整理', const [],
      section: '数据的收集 / 数据的表示'),
  _c(Textbook.beishida, _math, _jr, '七年级下册', '第三章 变量之间的关系', const [],
      section: '用表格表示的变量关系 / 用图象表示的变量关系'),
  _c(Textbook.beishida, _math, _jr, '七年级下册', '第四章 三角形', const [],
      section: '认识三角形 / 图形的全等 / 探索三角形全等的条件'),
  _c(Textbook.beishida, _math, _jr, '八年级上册', '第三章 位置与坐标', const [],
      section: '确定位置 / 平面直角坐标系'),
  _c(Textbook.beishida, _math, _jr, '八年级上册', '第四章 一次函数', const [
    'math-linear-function',
  ], section: '函数 / 一次函数的图象 / 一次函数的应用'),
  _c(Textbook.beishida, _math, _jr, '八年级上册', '第六章 数据的分析', const [
    'math-data-analysis',
  ], section: '平均数 / 中位数与众数 / 方差'),
  _c(Textbook.beishida, _math, _jr, '八年级上册', '第七章 平行线的证明', const [],
      section: '为什么要证明 / 平行线的判定与性质'),
  _c(Textbook.beishida, _math, _jr, '八年级下册', '第一章 三角形的证明', const [
    'math-triangle-pythagoras',
  ], section: '等腰三角形 / 直角三角形 / 勾股定理'),
  _c(Textbook.beishida, _math, _jr, '八年级下册', '第六章 平行四边形', const [],
      section: '平行四边形的性质与判定'),
  _c(Textbook.beishida, _math, _jr, '九年级上册', '第二章 一元二次方程', const [
    'math-quadratic-equation',
  ], section: '认识一元二次方程 / 用配方法求解 / 根与系数的关系'),
  _c(Textbook.beishida, _math, _jr, '九年级上册', '第四章 图形的相似', const [
    'math-similar-triangle',
  ], section: '成比例线段 / 相似三角形的性质 / 图形的位似'),
  _c(Textbook.beishida, _math, _jr, '九年级上册', '第六章 反比例函数', const [
    'math-inverse-proportion',
  ], section: '反比例函数的图象与性质 / 反比例函数的应用'),
  _c(Textbook.beishida, _math, _jr, '九年级下册', '第一章 直角三角形的边角关系', const [
    'math-trig-ratio',
  ], section: '锐角三角函数 / 解直角三角形'),
  _c(Textbook.beishida, _math, _jr, '九年级下册', '第二章 二次函数', const [
    'math-quadratic-function',
  ], section: '二次函数的图象与性质 / 二次函数与一元二次方程'),
  _c(Textbook.beishida, _math, _jr, '九年级下册', '第三章 圆', const [
    'math-circle-area',
  ], section: '圆 / 圆周角和圆心角 / 确定圆的条件'),
  _c(Textbook.beishida, _math, _jr, '九年级下册', '第四章 统计与概率', const [
    'math-statistics-chart',
    'math-probability',
  ], section: '数据的集中趋势 / 概率初步'),
];

// ═════════════════════════════ 北师大版 · 高中数学 ═════════════════════════════
final List<TextbookChapter> _beishidaSeniorMath = [
  _c(Textbook.beishida, _math, _sr, '必修第一册', '第一章 预备知识', const [
    'math-inequality',
  ], section: '集合 / 不等式'),
  _c(Textbook.beishida, _math, _sr, '必修第一册', '第二章 函数', const [],
      section: '函数的概念与表示 / 函数的单调性 / 函数的奇偶性'),
  _c(Textbook.beishida, _math, _sr, '必修第一册', '第三章 指数运算与指数函数', const [
    'math-exponential',
  ], section: '指数运算 / 指数函数'),
  _c(Textbook.beishida, _math, _sr, '必修第一册', '第四章 对数运算与对数函数', const [
    'math-logarithm',
  ], section: '对数运算 / 对数函数'),
  _c(Textbook.beishida, _math, _sr, '必修第一册', '第五章 函数应用', const [],
      section: '方程解的存在性 / 函数的零点'),
  _c(Textbook.beishida, _math, _sr, '必修第二册', '第一章 三角函数', const [
    'math-trig-function',
  ], section: '任意角与弧度制 / 三角函数图象与性质'),
  _c(Textbook.beishida, _math, _sr, '必修第二册', '第二章 平面向量及其应用', const [
    'math-vector',
  ], section: '平面向量 / 正弦定理与余弦定理'),
  _c(Textbook.beishida, _math, _sr, '必修第二册', '第六章 立体几何初步', const [],
      section: '基本立体图形 / 空间点线面关系'),
  _c(Textbook.beishida, _math, _sr, '选择性必修第一册', '第二章 圆锥曲线', const [
    'math-conic',
  ], section: '椭圆 / 双曲线 / 抛物线'),
  _c(Textbook.beishida, _math, _sr, '选择性必修第二册', '第一章 数列', const [
    'math-sequence',
  ], section: '等差数列 / 等比数列'),
  _c(Textbook.beishida, _math, _sr, '选择性必修第二册', '第二章 导数及其应用', const [
    'math-derivative',
  ], section: '导数概念 / 导数运算 / 导数的应用'),
  _c(Textbook.beishida, _math, _sr, '选择性必修第一册', '第六章 概率', const [],
      section: '随机事件 / 离散型随机变量'),
];
