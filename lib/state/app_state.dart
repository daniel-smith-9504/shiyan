import 'package:material_ui/material_ui.dart';

import '../content/catalog.dart';
import '../core/backup.dart';
import '../core/file_io.dart';
import '../core/share.dart';
import '../core/storage.dart';
import '../domain/diy.dart';
import '../domain/homework.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/textbook.dart';

/// 全局应用状态
class AppState extends ChangeNotifier {
  AppState();

  Profile profile = Profile();
  Map<String, ExperimentProgress> progress = {};
  List<Attempt> attempts = [];
  List<Bookmark> bookmarks = [];
  List<Entitlement> entitlements = [];
  List<ExamPaper> papers = [];
  List<DiyExperiment> diyExperiments = [];
  List<StudyPlan> plans = [];
  List<Homework> homeworks = [];
  bool soundEnabled = true;
  Textbook textbook = Textbook.renjiao;
  bool guideSeen = false;
  bool ready = false;

  /// 全部权益默认解锁且免费
  static List<Entitlement> get defaultEntitlements => [
        Entitlement(
          id: 'all-experiments',
          title: '全部虚拟实验',
          description: '物理 / 化学 / 生物 / 科技 共 '
              '${Catalog.experiments.length} 个可交互实验，全部开放',
          icon: Icons.science_rounded,
        ),
        Entitlement(
          id: 'all-questions',
          title: '全部练习题',
          description: '${Catalog.allQuestions.length} 道配套练习与解析，全部开放',
          icon: Icons.quiz_rounded,
        ),
        Entitlement(
          id: 'data-export',
          title: '学习记录导出',
          description: '导出你的实验进度、错题本与收藏记录',
          icon: Icons.file_download_rounded,
        ),
        Entitlement(
          id: 'no-ads',
          title: '无广告',
          description: '纯净的学习界面，不打断你的思路',
          icon: Icons.block_rounded,
        ),
      ];

  Future<void> init() async {
    profile = await Storage.loadProfile();
    progress = await Storage.loadProgress();
    attempts = await Storage.loadAttempts();
    bookmarks = await Storage.loadBookmarks();
    entitlements = await Storage.loadEntitlements();
    if (entitlements.isEmpty) {
      entitlements = defaultEntitlements;
      await Storage.saveEntitlements(entitlements);
    }
    papers = await Storage.loadPapers();
    diyExperiments = await Storage.loadDiyExperiments();
    plans = await Storage.loadStudyPlans();
    homeworks = await Storage.loadHomeworks();
    soundEnabled = await Storage.loadSound();
    textbook = await Storage.loadTextbook();
    guideSeen = await Storage.loadGuideSeen();
    ready = true;
    notifyListeners();
  }

  // ───────────────────────── 档案 ─────────────────────────
  Future<void> updateProfile({
    String? nickname,
    int? grade,
    GradeStage? stage,
    Set<Subject>? subjects,
  }) async {
    if (nickname != null) profile.nickname = nickname;
    if (grade != null) profile.grade = grade;
    if (stage != null) profile.stage = stage;
    if (subjects != null) profile.subjects = subjects;
    await Storage.saveProfile(profile);
    notifyListeners();
  }

  // ───────────────────────── 进度 ─────────────────────────
  ExperimentProgress progressOf(String experimentId) {
    final exp = Catalog.byId(experimentId);
    final total = exp?.steps.length ?? 0;
    return progress[experimentId] ??= ExperimentProgress(stepsTotal: total);
  }

  Future<void> saveExperimentProgress(ExperimentProgress p, String id) async {
    progress[id] = p;
    await Storage.saveProgress(progress);
    notifyListeners();
  }

  Future<void> markStepDone(String experimentId, int stepIndex) async {
    final exp = Catalog.byId(experimentId);
    final p = progressOf(experimentId);
    p.stepsTotal = exp?.steps.length ?? 0;
    if (stepIndex >= p.stepsDone) p.stepsDone = stepIndex + 1;
    p.completed = p.stepsDone >= p.stepsTotal && p.stepsTotal > 0;
    p.lastPlayedAt = DateTime.now();
    await saveExperimentProgress(p, experimentId);
  }

  Future<void> completeExperiment(String experimentId, double score) async {
    final exp = Catalog.byId(experimentId);
    final p = progressOf(experimentId);
    p.stepsTotal = exp?.steps.length ?? 0;
    p.stepsDone = p.stepsTotal;
    p.completed = true;
    p.lastPlayedAt = DateTime.now();
    p.bestScore = mathMax(p.bestScore ?? 0, score);
    await saveExperimentProgress(p, experimentId);
  }

  // ───────────────────────── 答题 ─────────────────────────
  Future<void> recordAttempt(Attempt attempt) async {
    attempts.insert(0, attempt);
    if (attempts.length > 500) attempts.removeRange(500, attempts.length);
    await Storage.saveAttempts(attempts);
    notifyListeners();
  }

  int get correctCount => attempts.where((a) => a.correct).length;

  double get accuracy =>
      attempts.isEmpty ? 0 : correctCount / attempts.length;

  /// 错题本
  List<Question> get wrongQuestions {
    final wrongIds = <String>{};
    for (final a in attempts) {
      if (!a.correct && a.questionId.isNotEmpty) wrongIds.add(a.questionId);
    }
    final all = Catalog.allQuestions;
    return all.where((q) => wrongIds.contains(q.id)).toList();
  }

  // ───────────────────────── 收藏 ─────────────────────────
  bool isBookmarked(String experimentId) =>
      bookmarks.any((b) => b.experimentId == experimentId);

  Future<void> toggleBookmark(String experimentId) async {
    if (isBookmarked(experimentId)) {
      bookmarks.removeWhere((b) => b.experimentId == experimentId);
    } else {
      bookmarks.insert(0, Bookmark(experimentId: experimentId, at: DateTime.now()));
    }
    await Storage.saveBookmarks(bookmarks);
    notifyListeners();
  }

  // ───────────────────────── 试卷 ─────────────────────────
  Future<void> savePaper(ExamPaper paper) async {
    final i = papers.indexWhere((p) => p.id == paper.id);
    if (i >= 0) {
      papers[i] = paper;
    } else {
      papers.insert(0, paper);
    }
    await Storage.savePapers(papers);
    notifyListeners();
  }

  Future<void> removePaper(String id) async {
    papers.removeWhere((p) => p.id == id);
    await Storage.savePapers(papers);
    notifyListeners();
  }

  // ───────────────────────── 学习计划 ─────────────────────────
  Future<void> addPlan(StudyPlan plan) async {
    plans.insert(0, plan);
    await Storage.saveStudyPlans(plans);
    notifyListeners();
  }

  Future<void> removePlan(String id) async {
    plans.removeWhere((p) => p.id == id);
    await Storage.saveStudyPlans(plans);
    notifyListeners();
  }

  Future<void> togglePlanTask(String planId, String taskId) async {
    final i = plans.indexWhere((p) => p.id == planId);
    if (i < 0) return;
    final plan = plans[i];
    final j = plan.tasks.indexWhere((t) => t.id == taskId);
    if (j < 0) return;
    final t = plan.tasks[j];
    final next = t.copyWith(
      done: !t.done,
      doneAt: t.done ? null : DateTime.now(),
    );
    final tasks = [...plan.tasks]..[j] = next;
    plans[i] = plan.copyWith(tasks: tasks);
    await Storage.saveStudyPlans(plans);
    notifyListeners();
  }

  // ───────────────────────── 我的作业 ─────────────────────────
  Future<void> addHomework(Homework homework) async {
    homeworks.insert(0, homework);
    await Storage.saveHomeworks(homeworks);
    notifyListeners();
  }

  Future<void> removeHomework(String id) async {
    homeworks.removeWhere((h) => h.id == id);
    await Storage.saveHomeworks(homeworks);
    notifyListeners();
  }

  /// 记录一道作业题的作答结果
  Future<void> submitHomeworkAnswer(
    String homeworkId,
    String questionId, {
    required bool correct,
  }) async {
    final i = homeworks.indexWhere((h) => h.id == homeworkId);
    if (i < 0) return;
    final h = homeworks[i];
    if (h.doneQuestionIds.contains(questionId)) return;
    final done = {...h.doneQuestionIds, questionId};
    final right = {...h.correctQuestionIds};
    if (correct) right.add(questionId);
    homeworks[i] = h.copyWith(
      doneQuestionIds: done,
      correctQuestionIds: right,
    );
    await Storage.saveHomeworks(homeworks);
    notifyListeners();
  }

  // ───────────────────────── DIY 实验室 ─────────────────────────
  Future<void> addDiy(DiyExperiment e) async {
    diyExperiments.insert(0, e);
    await Storage.saveDiyExperiments(diyExperiments);
    notifyListeners();
  }

  Future<void> removeDiy(String id) async {
    diyExperiments.removeWhere((e) => e.id == id);
    await Storage.saveDiyExperiments(diyExperiments);
    notifyListeners();
  }

  // ─────────────────── 学习记录导出 / 导入 ───────────────────

  /// 当前平台是否支持导出/导入文件。
  bool get backupSupported => FileIo.isSupported;

  /// 当前平台是否支持分享。
  bool get shareSupported => Share.isSupported;

  /// 分享一段纯文本（分享实验摘要、学习小结等）。
  ///
  /// 返回便于展示给用户的位置描述，失败时抛出异常。
  Future<String> shareText(String text, {String? filename}) =>
      Share.shareText(text, filename: filename);

  /// 把全部学习数据打包成一份备份文件并交给系统保存。
  ///
  /// 返回落盘位置（原生端为文件路径，Web 端为文件名），失败时抛出异常。
  Future<String> exportBackup() async {
    final backup = Backup(
      profile: profile,
      progress: progress,
      attempts: attempts,
      bookmarks: bookmarks,
      papers: papers,
      diyExperiments: diyExperiments,
      plans: plans,
      homeworks: homeworks,
      soundEnabled: soundEnabled,
      textbook: textbook,
      exportedAt: DateTime.now(),
    );
    return FileIo.saveTextFile(Backup.suggestFilename(), backup.encode());
  }

  /// 让用户挑一份备份文件并恢复。
  ///
  /// 返回恢复结果描述；用户取消选择时返回 `null`。
  /// 文件不是本应用备份或格式损坏时抛出 [FormatException]。
  Future<String?> importBackup() async {
    final raw = await FileIo.pickTextFile();
    if (raw == null) return null;
    final backup = Backup.decode(raw);
    await _applyBackup(backup);
    return '已恢复：${backup.progress.length} 个实验进度、'
        '${backup.attempts.length} 条答题记录、'
        '${backup.bookmarks.length} 个收藏、'
        '${backup.diyExperiments.length} 个自定义实验';
  }

  Future<void> _applyBackup(Backup backup) async {
    profile = backup.profile;
    progress = backup.progress;
    attempts = backup.attempts;
    bookmarks = backup.bookmarks;
    papers = backup.papers;
    diyExperiments = backup.diyExperiments;
    plans = backup.plans;
    homeworks = backup.homeworks;
    soundEnabled = backup.soundEnabled;
    textbook = backup.textbook;

    await Storage.saveProfile(profile);
    await Storage.saveProgress(progress);
    await Storage.saveAttempts(attempts);
    await Storage.saveBookmarks(bookmarks);
    await Storage.savePapers(papers);
    await Storage.saveDiyExperiments(diyExperiments);
    await Storage.saveStudyPlans(plans);
    await Storage.saveHomeworks(homeworks);
    await Storage.saveSound(soundEnabled);
    await Storage.saveTextbook(textbook);
    notifyListeners();
  }

  // ───────────────────────── 设置 ─────────────────────────
  Future<void> setSound(bool value) async {
    soundEnabled = value;
    await Storage.saveSound(value);
    notifyListeners();
  }

  /// 切换教材版本
  Future<void> setTextbook(Textbook value) async {
    textbook = value;
    await Storage.saveTextbook(value);
    notifyListeners();
  }

  Future<void> resetAll() async {
    // 引导标记不属于学习记录，清空后不再重复展示引导页
    final keepGuideSeen = guideSeen;
    await Storage.clearAll();
    profile = Profile();
    progress = {};
    attempts = [];
    bookmarks = [];
    papers = [];
    diyExperiments = [];
    plans = [];
    homeworks = [];
    entitlements = defaultEntitlements;
    textbook = Textbook.renjiao;
    guideSeen = keepGuideSeen;
    ready = true;
    notifyListeners();
  }

  /// 标记首次引导页已看过
  Future<void> markGuideSeen() async {
    guideSeen = true;
    await Storage.saveGuideSeen(true);
    notifyListeners();
  }

  // ───────────────────────── 统计 ─────────────────────────
  int get completedCount => progress.values.where((p) => p.completed).length;

  int get startedCount =>
      progress.values.where((p) => p.stepsDone > 0 && !p.completed).length;

  double get totalSimSeconds =>
      progress.values.fold(0.0, (sum, p) => sum + p.simSeconds);
}

double mathMax(double a, double b) => a > b ? a : b;
