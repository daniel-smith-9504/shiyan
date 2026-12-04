import 'dart:convert';

import '../domain/diy.dart';
import '../domain/homework.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/textbook.dart';

/// 学习记录备份。
///
/// 开物实验室完全本地运行、不连服务器，因此「备份」就是把全部学习数据
/// 序列化成一份 JSON 文件，由用户自己保管；「恢复」再从这份文件读回来。
///
/// 文件格式带 [app] 标识与 [version] 版本号，导入时会校验来源，
/// 避免把别的文件误当成备份导入。
class Backup {
  const Backup({
    required this.profile,
    required this.progress,
    required this.attempts,
    required this.bookmarks,
    required this.papers,
    required this.diyExperiments,
    required this.plans,
    required this.soundEnabled,
    required this.exportedAt,
    this.homeworks = const [],
    this.textbook = Textbook.renjiao,
  });

  static const String appId = 'kaiwu_lab';
  static const int version = 1;

  final Profile profile;
  final Map<String, ExperimentProgress> progress;
  final List<Attempt> attempts;
  final List<Bookmark> bookmarks;
  final List<ExamPaper> papers;
  final List<DiyExperiment> diyExperiments;
  final List<StudyPlan> plans;
  final List<Homework> homeworks;
  final bool soundEnabled;
  final DateTime exportedAt;
  final Textbook textbook;

  /// 序列化为 JSON 文本（带缩进，方便用户肉眼核对）。
  String encode() {
    final map = <String, dynamic>{
      'app': appId,
      'version': version,
      'exportedAt': exportedAt.millisecondsSinceEpoch,
      'data': {
        'profile': profile.toJson(),
        'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
        'attempts': attempts.map((e) => e.toJson()).toList(),
        'bookmarks': bookmarks.map((e) => e.toJson()).toList(),
        'papers': papers.map((e) => e.toJson()).toList(),
        'diyExperiments': diyExperiments.map((e) => e.toJson()).toList(),
        'plans': plans.map((e) => e.toJson()).toList(),
        'homeworks': homeworks.map((e) => e.toJson()).toList(),
        'soundEnabled': soundEnabled,
        'textbook': textbook.name,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// 从 JSON 文本解析。格式不对或不是本应用的备份时抛出 [FormatException]。
  static Backup decode(String raw) {
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('备份文件格式不正确');
    }
    if (decoded['app'] != appId) {
      throw const FormatException('这不是开物实验室的备份文件');
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('备份文件缺少数据段');
    }

    return Backup(
      profile: data['profile'] is Map<String, dynamic>
          ? Profile.fromJson(data['profile'] as Map<String, dynamic>)
          : Profile(),
      progress: _decodeProgress(data['progress']),
      attempts: _decodeList<Attempt>(
          data['attempts'], (m) => Attempt.fromJson(m)),
      bookmarks: _decodeList<Bookmark>(
          data['bookmarks'], (m) => Bookmark.fromJson(m)),
      papers:
          _decodeList<ExamPaper>(data['papers'], (m) => ExamPaper.fromJson(m)),
      diyExperiments: _decodeList<DiyExperiment>(
          data['diyExperiments'], (m) => DiyExperiment.fromJson(m)),
      plans:
          _decodeList<StudyPlan>(data['plans'], (m) => StudyPlan.fromJson(m)),
      homeworks:
          _decodeList<Homework>(data['homeworks'], (m) => Homework.fromJson(m)),
      soundEnabled: data['soundEnabled'] as bool? ?? true,
      textbook: Textbook.values.firstWhere(
        (t) => t.name == data['textbook'],
        orElse: () => Textbook.renjiao,
      ),
      exportedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['exportedAt'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch),
    );
  }

  static Map<String, ExperimentProgress> _decodeProgress(dynamic raw) {
    if (raw is! Map<String, dynamic>) return {};
    final result = <String, ExperimentProgress>{};
    raw.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        result[k] = ExperimentProgress.fromJson(v);
      }
    });
    return result;
  }

  static List<T> _decodeList<T>(
      dynamic raw, T Function(Map<String, dynamic>) build) {
    if (raw is! List) return [];
    final result = <T>[];
    for (final e in raw) {
      if (e is Map<String, dynamic>) {
        try {
          result.add(build(e));
        } catch (_) {
          // 单条记录损坏时跳过，不影响整体导入。
        }
      }
    }
    return result;
  }

  /// 建议的备份文件名，含日期便于区分多次备份。
  static String suggestFilename() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${now.year}${two(now.month)}${two(now.day)}'
        '_${two(now.hour)}${two(now.minute)}';
    return 'kaiwu_lab_backup_$stamp.json';
  }
}
