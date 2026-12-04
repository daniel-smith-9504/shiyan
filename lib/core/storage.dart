import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/diy.dart';
import '../domain/homework.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/textbook.dart';

/// 本地存储
class Storage {
  Storage._();

  static const _kProfile = 'profile';
  static const _kProgress = 'progress';
  static const _kAttempts = 'attempts';
  static const _kBookmarks = 'bookmarks';
  static const _kEntitlements = 'entitlements';
  static const _kPapers = 'papers';
  static const _kSettings = 'settings';
  static const _kDiy = 'diyExperiments';
  static const _kPlans = 'studyPlans';
  static const _kHomeworks = 'homeworks';

  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get _p async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// 读取档案
  static Future<Profile> loadProfile() async {
    final p = await _p;
    final raw = p.getString(_kProfile);
    if (raw == null) return Profile();
    try {
      return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Profile();
    }
  }

  static Future<void> saveProfile(Profile profile) async {
    final p = await _p;
    await p.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  /// 读取全部实验进度
  static Future<Map<String, ExperimentProgress>> loadProgress() async {
    final p = await _p;
    final raw = p.getString(_kProgress);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(
          k, ExperimentProgress.fromJson(v as Map<String, dynamic>)));
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveProgress(
      Map<String, ExperimentProgress> progress) async {
    final p = await _p;
    await p.setString(
      _kProgress,
      jsonEncode(progress.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  /// 答题记录
  static Future<List<Attempt>> loadAttempts() async {
    final p = await _p;
    final raw = p.getString(_kAttempts);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Attempt.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAttempts(List<Attempt> attempts) async {
    final p = await _p;
    await p.setString(
      _kAttempts,
      jsonEncode(attempts.map((e) => e.toJson()).toList()),
    );
  }

  /// 收藏
  static Future<List<Bookmark>> loadBookmarks() async {
    final p = await _p;
    final raw = p.getString(_kBookmarks);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Bookmark.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveBookmarks(List<Bookmark> bookmarks) async {
    final p = await _p;
    await p.setString(
      _kBookmarks,
      jsonEncode(bookmarks.map((e) => e.toJson()).toList()),
    );
  }

  /// 学习计划
  static Future<List<StudyPlan>> loadStudyPlans() async {
    final p = await _p;
    final raw = p.getString(_kPlans);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => StudyPlan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveStudyPlans(List<StudyPlan> list) async {
    final p = await _p;
    await p.setString(
      _kPlans,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  /// DIY 实验室的自定义实验
  static Future<List<DiyExperiment>> loadDiyExperiments() async {
    final p = await _p;
    final raw = p.getString(_kDiy);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => DiyExperiment.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDiyExperiments(List<DiyExperiment> list) async {
    final p = await _p;
    await p.setString(
      _kDiy,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  /// 我的作业
  static Future<List<Homework>> loadHomeworks() async {
    final p = await _p;
    final raw = p.getString(_kHomeworks);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Homework.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveHomeworks(List<Homework> list) async {
    final p = await _p;
    await p.setString(
      _kHomeworks,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  /// 权益
  static Future<List<Entitlement>> loadEntitlements() async {
    final p = await _p;
    final raw = p.getString(_kEntitlements);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Entitlement.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> saveEntitlements(List<Entitlement> items) async {
    final p = await _p;
    await p.setString(
      _kEntitlements,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  /// 试卷
  static Future<List<ExamPaper>> loadPapers() async {
    final p = await _p;
    final raw = p.getString(_kPapers);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => ExamPaper.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> savePapers(List<ExamPaper> papers) async {
    final p = await _p;
    await p.setString(
      _kPapers,
      jsonEncode(papers.map((e) => e.toJson()).toList()),
    );
  }

  /// 设置
  static Future<bool> loadSound() async {
    final p = await _p;
    return p.getBool('$_kSettings.sound') ?? true;
  }

  static Future<void> saveSound(bool value) async {
    final p = await _p;
    await p.setBool('$_kSettings.sound', value);
  }

  /// 选用的教材版本
  static Future<Textbook> loadTextbook() async {
    final p = await _p;
    final name = p.getString('$_kSettings.textbook');
    if (name == null) return Textbook.renjiao;
    return Textbook.values.firstWhere(
      (t) => t.name == name,
      orElse: () => Textbook.renjiao,
    );
  }

  static Future<void> saveTextbook(Textbook textbook) async {
    final p = await _p;
    await p.setString('$_kSettings.textbook', textbook.name);
  }

  /// 是否已经看过首次引导页
  static Future<bool> loadGuideSeen() async {
    final p = await _p;
    return p.getBool('$_kSettings.guideSeen') ?? false;
  }

  static Future<void> saveGuideSeen(bool value) async {
    final p = await _p;
    await p.setBool('$_kSettings.guideSeen', value);
  }

  static Future<void> clearAll() async {
    final p = await _p;
    await p.remove(_kProfile);
    await p.remove(_kProgress);
    await p.remove(_kAttempts);
    await p.remove(_kBookmarks);
    await p.remove(_kEntitlements);
    await p.remove(_kPapers);
    await p.remove(_kDiy);
    await p.remove(_kPlans);
    await p.remove(_kHomeworks);
    await p.remove(_kSettings);
  }
}

/// 应用颜色（供 UI 读取）
extension SubjectColor on Subject {
  Color get uiColor {
    switch (this) {
      case Subject.physics:
        return const Color(0xFF4C8DFF);
      case Subject.chemistry:
        return const Color(0xFFFFB020);
      case Subject.biology:
        return const Color(0xFF3DDC97);
      case Subject.mathematics:
        return const Color(0xFF7C6BFF);
      case Subject.technology:
        return const Color(0xFFB07CFF);
      case Subject.science:
        return const Color(0xFF00C2A8);
    }
  }
}
