import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/domain/models.dart';
import 'package:kaiwu_lab/state/app_state.dart';
import 'package:kaiwu_lab/ui/pages/bank_page.dart';
import 'package:kaiwu_lab/ui/pages/exam_page.dart';
import 'package:kaiwu_lab/ui/pages/home_page.dart';
import 'package:kaiwu_lab/ui/pages/practice_page.dart';
import 'package:kaiwu_lab/ui/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 把页面包在 AppState 里渲染
Widget _wrap(Widget child, AppState state) => ChangeNotifierProvider<AppState>(
      create: (_) => state,
      child: MaterialApp(home: child),
    );

/// 计数文本形如「共 349 道题」
String _counterText(WidgetTester tester) {
  for (final w in tester.widgetList<Text>(find.textContaining('道题'))) {
    if (w.data != null && w.data!.startsWith('共 ')) return w.data!;
  }
  return '';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('题库页', () {
    testWidgets('渲染出三行筛选、题目计数与题目卡片', (tester) async {
      await tester.pumpWidget(_wrap(const BankPage(), AppState()));
      await tester.pumpAndSettle();

      expect(find.text('题库'), findsWidgets);
      expect(_counterText(tester), isNotEmpty);
      // 学科筛选
      expect(find.textContaining('物理'), findsWidgets);
      expect(find.textContaining('化学'), findsWidgets);
      // 题型筛选
      expect(find.text('单选'), findsWidgets);
      expect(find.text('判断'), findsWidgets);
      // 难度筛选
      expect(find.text('基础'), findsWidgets);
      expect(find.text('挑战'), findsWidgets);
      // 题目卡片
      expect(find.byType(LabCard), findsWidgets);
    });

    testWidgets('切换学科会改变题目数量', (tester) async {
      await tester.pumpWidget(_wrap(const BankPage(), AppState()));
      await tester.pumpAndSettle();

      final before = _counterText(tester);
      expect(before, isNotEmpty);

      await tester.tap(find.textContaining('化学').first);
      await tester.pumpAndSettle();
      final after = _counterText(tester);
      expect(after, isNotEmpty);
      expect(after, isNot(before));
    });

    testWidgets('搜索无结果时显示空状态', (tester) async {
      await tester.pumpWidget(_wrap(const BankPage(), AppState()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '不存在的关键词zzz');
      await tester.pumpAndSettle();
      expect(find.text('没有符合条件的题目'), findsOneWidget);
    });
  });

  group('组卷考试页', () {
    testWidgets('渲染出学科、难度与数量控制', (tester) async {
      await tester.pumpWidget(_wrap(const ExamPage(), AppState()));
      await tester.pumpAndSettle();

      expect(find.text('组卷考试'), findsWidgets);
      expect(find.text('选择学科'), findsOneWidget);
      expect(find.text('题目难度'), findsOneWidget);
      expect(find.text('开始考试'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('我的试卷'), findsOneWidget);
    });

    testWidgets('点击开始考试进入答题页并出现倒计时', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_wrap(ExamPage(), state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('开始考试'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // 计时器格式 M:SS
      expect(find.textContaining(RegExp(r'^\d+:\d\d$')), findsOneWidget);
      expect(find.text('下一题'), findsOneWidget);
      expect(find.text('提前交卷'), findsOneWidget);
      expect(state.papers.length, 1);

      // 退出答题页，避免定时器悬挂
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    });

    testWidgets('交卷后给出成绩与逐题回顾', (tester) async {
      final state = AppState();
      await tester.pumpWidget(_wrap(ExamPage(), state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('开始考试'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('提前交卷'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, '确认交卷'));
      await tester.pumpAndSettle();

      expect(find.text('考试成绩'), findsOneWidget);
      expect(find.text('分'), findsOneWidget);
      expect(find.textContaining('答对'), findsOneWidget);
      expect(find.text('逐题回顾'), findsOneWidget);
      expect(state.papers.first.finished, isTrue);
      expect(state.papers.first.score, isNotNull);
    });
  });

  group('练习页', () {
    testWidgets('从题库进入练习可看到题目与选项', (tester) async {
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.singleChoice);
      await tester.pumpWidget(
          _wrap(PracticePage(questionIds: [q.id]), AppState()));
      await tester.pumpAndSettle();

      expect(find.text('练习 1/1'), findsOneWidget);
      expect(find.text(q.stem), findsOneWidget);
      expect(find.text('提交答案'), findsOneWidget);
      for (final opt in q.options) {
        expect(find.text(opt), findsOneWidget);
      }
    });

    testWidgets('答对后显示正确的解析', (tester) async {
      final state = AppState();
      final q = Catalog.allQuestions.firstWhere(
          (x) => x.type == QuestionType.singleChoice);
      await tester.pumpWidget(
          _wrap(PracticePage(questionIds: [q.id]), state));
      await tester.pumpAndSettle();

      await tester.tap(find.text(q.options[q.answerIndexes.first]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('提交答案'));
      await tester.pumpAndSettle();

      expect(find.textContaining('回答正确'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.correct, isTrue);
    });
  });

  group('首页', () {
    testWidgets('展示内容总览、快捷入口与知识模块', (tester) async {
      await tester.pumpWidget(_wrap(const HomePage(), AppState()));
      await tester.pumpAndSettle();

      expect(find.textContaining('个可交互实验'), findsOneWidget);
      expect(find.textContaining('道配套题目'), findsOneWidget);

      // 快捷入口在滚动区下方，需要滚动才能构建
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('快捷入口'), findsOneWidget);
      expect(find.text('题库'), findsOneWidget);
      expect(find.text('组卷考试'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('知识模块'), findsOneWidget);
    });
  });
}
