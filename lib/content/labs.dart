import '../domain/models.dart';

/// 实验室入口
///
/// 对应原版首页的 15 个实验室入口：每个实验室聚合若干知识点模块，
/// 点进去看到该实验室下的全部实验。
class LabNode {
  const LabNode({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.subject = Subject.science,
    this.moduleIds = const [],
  });

  final String id;
  final String title;
  final String description;

  /// 图标名，由 UI 层映射
  final String icon;

  /// 主色调所属学科
  final Subject subject;

  /// 该实验室包含的知识点模块
  final List<String> moduleIds;
}

/// 全部实验室
class ContentLabs {
  const ContentLabs._();

  static const List<LabNode> all = [
    LabNode(
      id: 'lab-mech',
      title: '受力实验室',
      description: '杠杆、滑轮、摩擦、运动中的力与声音的产生',
      icon: 'push',
      subject: Subject.physics,
      moduleIds: ['phy-mech', 'phy-senior-mech', 'phy-sound', 'tech-structure'],
    ),
    LabNode(
      id: 'lab-em',
      title: '电与磁实验室',
      description: '电路、欧姆定律、电磁感应与电动机',
      icon: 'bolt',
      subject: Subject.physics,
      moduleIds: ['phy-elec', 'phy-senior-elec'],
    ),
    LabNode(
      id: 'lab-electro',
      title: '电化实验室',
      description: '氧化还原、电解、原电池与反应速率',
      icon: 'chemistry',
      subject: Subject.chemistry,
      moduleIds: ['chem-reaction', 'chem-quant'],
    ),
    LabNode(
      id: 'lab-optics',
      title: '光学实验室',
      description: '反射、折射、成像与光的电磁本质',
      icon: 'light',
      subject: Subject.physics,
      moduleIds: ['phy-light', 'phy-senior-optics'],
    ),
    LabNode(
      id: 'lab-thermal',
      title: '热学实验室',
      description: '物态变化、比热容与内能',
      icon: 'thermal',
      subject: Subject.physics,
      moduleIds: ['phy-heat'],
    ),
    LabNode(
      id: 'lab-inorganic',
      title: '无机实验室',
      description: '物质的变化与性质、酸碱盐与金属',
      icon: 'flask',
      subject: Subject.chemistry,
      moduleIds: ['chem-matter'],
    ),
    LabNode(
      id: 'lab-organic',
      title: '有机实验室',
      description: '烷烃结构、燃烧检验与酯化反应',
      icon: 'organic',
      subject: Subject.chemistry,
      moduleIds: ['chem-organic'],
    ),
    LabNode(
      id: 'lab-modern',
      title: '近代实验室',
      description: '元素周期表、电磁学与诺贝尔奖的故事',
      icon: 'history',
      subject: Subject.science,
      moduleIds: ['sci-modern'],
    ),
    LabNode(
      id: 'lab-theory',
      title: '理学实验室',
      description: '运动的描述、相互作用与牛顿定律',
      icon: 'math',
      subject: Subject.physics,
      moduleIds: ['phy-junior-mech'],
    ),
    LabNode(
      id: 'lab-general',
      title: '科学实验室',
      description: '小学启蒙与生活中的综合科学',
      icon: 'science',
      subject: Subject.science,
      moduleIds: ['sci-primary', 'sci-general'],
    ),
    LabNode(
      id: 'lab-biology',
      title: '生学实验室',
      description: '细胞、代谢、遗传与生态',
      icon: 'biology',
      subject: Subject.biology,
      moduleIds: ['bio-cell', 'bio-function', 'bio-genetics', 'bio-ecology'],
    ),
    LabNode(
      id: 'lab-family',
      title: '家庭实验室',
      description: '厨房里的化学、衣料材料与健康生活',
      icon: 'home',
      subject: Subject.science,
      moduleIds: ['sci-life'],
    ),
    LabNode(
      id: 'lab-sport',
      title: '体育运动实验室',
      description: '运动中的力学、生理与能量消耗',
      icon: 'run',
      subject: Subject.science,
      moduleIds: ['sci-sport'],
    ),
    LabNode(
      id: 'lab-math',
      title: '数学实验室',
      description: '函数与图像、几何图形与统计概率',
      icon: 'function',
      subject: Subject.mathematics,
      moduleIds: ['math-function', 'math-geometry', 'math-stat'],
    ),
    LabNode(
      id: 'lab-tech',
      title: '信息技术实验室',
      description: '传感器、控制系统与信息技术',
      icon: 'chip',
      subject: Subject.technology,
      moduleIds: ['tech-sensor'],
    ),
  ];

  static LabNode? byId(String id) {
    for (final l in all) {
      if (l.id == id) return l;
    }
    return null;
  }
}
