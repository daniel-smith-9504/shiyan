import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/core/theme.dart';
import 'package:kaiwu_lab/state/app_state.dart';
import 'package:kaiwu_lab/ui/pages/bank_page.dart';
import 'package:kaiwu_lab/ui/pages/exam_page.dart';
import 'package:kaiwu_lab/ui/pages/experiment_page.dart';
import 'package:kaiwu_lab/ui/pages/explore_page.dart';
import 'package:kaiwu_lab/ui/pages/home_page.dart';
import 'package:kaiwu_lab/ui/pages/practice_page.dart';
import 'package:kaiwu_lab/ui/pages/profile_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 把指定页面渲染成 PNG，便于人工检查布局。
///
/// 运行：flutter test tool/render_pages.dart --dart-define=PAGE=bank
/// PAGE 可选 home / bank / exam / explore / experiment / practice / profile，
/// 输出：build/pages/<名称>.png
void main() {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  const page = String.fromEnvironment('PAGE', defaultValue: 'home');

  testWidgets('渲染 $page', (tester) async {
    final loader = FontLoader('KaiwuSans');
    loader.addFont(Future.value(ByteData.sublistView(
        File('assets/fonts/KaiwuSans.ttf').readAsBytesSync())));
    await loader.load();

    final dir = Directory('build/pages');
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final Widget target = switch (page) {
      'bank' => const BankPage(),
      'exam' => const ExamPage(),
      'explore' => const ExplorePage(),
      'experiment' => const ExperimentPage(experimentId: 'phy-pressure'),
      'practice' => const PracticePage(experimentId: 'phy-pressure'),
      'profile' => const ProfilePage(),
      _ => const HomePage(),
    };

    final key = GlobalKey();
    await tester.pumpWidget(ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: MaterialApp(
        theme: AppTheme.build(),
        home: RepaintBoundary(key: key, child: target),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.4);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/pages/$page.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
    stdout.writeln('已输出 build/pages/$page.png');
  });
}
