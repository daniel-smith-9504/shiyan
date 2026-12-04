import 'models.dart';

/// 教材版本。
///
/// 不同地区使用不同出版社的教材，章节编排差异较大。用户可以选自己学校的
/// 版本，实验目录就会按对应教材的章节组织；也可以选「通用」按知识点浏览。
enum Textbook {
  renjiao('人教版', '人民教育出版社', '全国使用最广'),
  huke('沪科版', '上海科学技术出版社', '上海、安徽等地'),
  sujiao('苏教版', '江苏凤凰教育出版社', '江苏等地'),
  beishida('北师大版', '北京师范大学出版社', '数学常用'),
  general('通用', '按知识点组织', '不绑定教材版本');

  const Textbook(this.label, this.publisher, this.region);

  final String label;
  final String publisher;
  final String region;
}

/// 教材中的一章（或一个单元）。
///
/// 每一章挂着一组实验 id；实验页与目录都以它为骨架，
/// 学生就能按课本进度找到对应实验。
class TextbookChapter {
  const TextbookChapter({
    required this.id,
    required this.textbook,
    required this.subject,
    required this.stage,
    required this.volume,
    required this.title,
    required this.experimentIds,
    this.section = '',
  });

  final String id;
  final Textbook textbook;
  final Subject subject;
  final GradeStage stage;

  /// 册次，如「八年级上册」「必修第一册」
  final String volume;

  /// 章节标题，如「第一章 机械运动」
  final String title;

  /// 对应的小节 / 知识点提示
  final String section;

  final List<String> experimentIds;
}
