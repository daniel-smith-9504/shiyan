import '../domain/models.dart';

/// 知识模块树
class ContentModules {
  const ContentModules._();

  static const List<ModuleNode> all = [
    // 物理 · 初中
    ModuleNode(
      id: 'phy-mech',
      title: '运动和力',
      subject: Subject.physics,
      stage: GradeStage.junior,
      description: '机械运动、力的作用、压强与浮力',
    ),
    ModuleNode(
      id: 'phy-heat',
      title: '热与能量',
      subject: Subject.physics,
      stage: GradeStage.junior,
      description: '物态变化、比热容、内能',
    ),
    ModuleNode(
      id: 'phy-light',
      title: '光',
      subject: Subject.physics,
      stage: GradeStage.junior,
      description: '光的反射、折射、透镜成像',
    ),
    ModuleNode(
      id: 'phy-elec',
      title: '电与电路',
      subject: Subject.physics,
      stage: GradeStage.junior,
      description: '电流、电压、电阻、电功率',
    ),
    ModuleNode(
      id: 'phy-sound',
      title: '声',
      subject: Subject.physics,
      stage: GradeStage.junior,
      description: '声的产生与传播、音调与响度、噪声',
    ),
    // 物理 · 高中
    ModuleNode(
      id: 'phy-junior-mech',
      title: '运动的描述',
      subject: Subject.physics,
      stage: GradeStage.senior,
      description: '匀变速直线运动、追及相遇问题',
    ),
    ModuleNode(
      id: 'phy-senior-mech',
      title: '相互作用',
      subject: Subject.physics,
      stage: GradeStage.senior,
      description: '力与平衡、牛顿定律',
    ),
    ModuleNode(
      id: 'phy-senior-elec',
      title: '静电场与恒定电流',
      subject: Subject.physics,
      stage: GradeStage.senior,
      description: '库仑定律、欧姆定律、闭合电路',
    ),
    ModuleNode(
      id: 'phy-senior-optics',
      title: '光学与电磁',
      subject: Subject.physics,
      stage: GradeStage.senior,
      description: '几何光学、法拉第电磁感应定律',
    ),
    // 化学
    ModuleNode(
      id: 'chem-matter',
      title: '物质的变化与性质',
      subject: Subject.chemistry,
      stage: GradeStage.junior,
      description: '物理变化与化学变化、酸碱盐',
    ),
    ModuleNode(
      id: 'chem-quant',
      title: '物质的量',
      subject: Subject.chemistry,
      stage: GradeStage.senior,
      description: '摩尔质量、气体摩尔体积、溶液浓度',
    ),
    ModuleNode(
      id: 'chem-reaction',
      title: '化学反应原理',
      subject: Subject.chemistry,
      stage: GradeStage.senior,
      description: '氧化还原、反应速率与限度',
    ),
    // 生物
    ModuleNode(
      id: 'bio-cell',
      title: '细胞与显微镜',
      subject: Subject.biology,
      stage: GradeStage.junior,
      description: '显微镜的使用、细胞结构',
    ),
    ModuleNode(
      id: 'bio-function',
      title: '生物的新陈代谢',
      subject: Subject.biology,
      stage: GradeStage.senior,
      description: '光合作用、呼吸作用、酶',
    ),
    ModuleNode(
      id: 'bio-genetics',
      title: '遗传与变异',
      subject: Subject.biology,
      stage: GradeStage.senior,
      description: '基因的分离与自由组合定律',
    ),
    ModuleNode(
      id: 'bio-ecology',
      title: '生态与能量流动',
      subject: Subject.biology,
      stage: GradeStage.senior,
      description: '生态系统结构、能量流动与碳循环',
    ),
    // 数学
    ModuleNode(
      id: 'math-function',
      title: '函数与图像',
      subject: Subject.mathematics,
      stage: GradeStage.junior,
      description: '一次函数、反比例函数、图象变换',
    ),
    ModuleNode(
      id: 'math-geometry',
      title: '几何图形',
      subject: Subject.mathematics,
      stage: GradeStage.junior,
      description: '三角形、勾股定理、圆与面积',
    ),
    ModuleNode(
      id: 'math-stat',
      title: '统计与概率',
      subject: Subject.mathematics,
      stage: GradeStage.senior,
      description: '频数分布、平均数与中位数',
    ),
    // 科技
    ModuleNode(
      id: 'tech-sensor',
      title: '传感器与控制',
      subject: Subject.technology,
      stage: GradeStage.senior,
      description: '超声波测距、红外避障、闭环控制',
    ),
    ModuleNode(
      id: 'tech-structure',
      title: '结构与机械设计',
      subject: Subject.technology,
      stage: GradeStage.junior,
      description: '杠杆、斜面、稳定结构',
    ),
    // 有机化学
    ModuleNode(
      id: 'chem-organic',
      title: '有机化学',
      subject: Subject.chemistry,
      stage: GradeStage.senior,
      description: '烷烃结构、燃烧与检验、酯化反应',
    ),
    // 科学 · 小学
    ModuleNode(
      id: 'sci-primary',
      title: '小学科学',
      subject: Subject.science,
      stage: GradeStage.primary,
      description: '光影、声音、浮沉、电路启蒙',
    ),
    // 科学 · 近代科学史
    ModuleNode(
      id: 'sci-modern',
      title: '近代科学史',
      subject: Subject.science,
      stage: GradeStage.senior,
      description: '元素周期表、电磁学、诺贝尔与青霉素',
    ),
    // 科学 · 综合科学
    ModuleNode(
      id: 'sci-general',
      title: '综合科学',
      subject: Subject.science,
      stage: GradeStage.junior,
      description: '能量转化、简单机器、生活中的科学',
    ),
    // 科学 · 家庭与生活
    ModuleNode(
      id: 'sci-life',
      title: '家庭与生活科学',
      subject: Subject.science,
      stage: GradeStage.junior,
      description: '厨房里的化学、衣料与材料、健康生活',
    ),
    // 科学 · 体育运动
    ModuleNode(
      id: 'sci-sport',
      title: '体育运动科学',
      subject: Subject.science,
      stage: GradeStage.junior,
      description: '运动中的力学、生理与能量消耗',
    ),
  ];

  static ModuleNode? byId(String id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }
}
