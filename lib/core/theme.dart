import 'package:material_ui/material_ui.dart';

/// 应用配色
class AppColors {
  const AppColors._();

  /// 页面背景
  static const Color bg = Color(0xFF0E1626);

  /// 卡片背景
  static const Color bgCard = Color(0xFF16233A);

  /// 面板背景
  static const Color bgPanel = Color(0xFF1E2E48);

  /// 浮层背景
  static const Color bgElevated = Color(0xFF1A2840);

  /// 主题色
  static const Color primary = Color(0xFF3DDC97);

  /// 主题色上的前景色
  static const Color onPrimary = Color(0xFF06251A);

  /// 分隔线
  static const Color divider = Color(0xFF27384F);

  /// 图表坐标轴
  static const Color chartAxis = Color(0xFF5B7290);

  /// 主要文字
  static const Color text = Color(0xFFE8EEF7);

  /// 次要文字
  static const Color textDim = Color(0xFF9AAAC0);

  /// 极弱文字
  static const Color textFaint = Color(0xFF64748B);

  /// 成功
  static const Color success = Color(0xFF34D399);

  /// 警告
  static const Color warning = Color(0xFFFBBF24);

  /// 危险
  static const Color danger = Color(0xFFF87171);

  /// 信息
  static const Color info = Color(0xFF60A5FA);

  /// 学科色
  static const Color physics = Color(0xFF4C8DFF);
  static const Color chemistry = Color(0xFFFFB020);
  static const Color biology = Color(0xFF3DDC97);
  static const Color technology = Color(0xFFB07CFF);
}

/// 圆角
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// 主题
class AppTheme {
  const AppTheme._();

  static ThemeData build() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.info,
      surface: AppColors.bgCard,
      onSurface: AppColors.text,
      error: AppColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      fontFamily: 'KaiwuSans',
      dividerColor: AppColors.divider,
      splashColor: AppColors.primary.withValues(alpha: 0.08),
      highlightColor: AppColors.primary.withValues(alpha: 0.05),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgCard,
        hintStyle: const TextStyle(
            color: AppColors.textFaint, fontSize: 14, fontFamily: 'KaiwuSans'),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: AppColors.bgPanel,
        thumbColor: AppColors.primary,
        overlayColor: AppColors.primary.withValues(alpha: 0.12),
        trackHeight: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: AppColors.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontFamily: 'KaiwuSans',
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textDim,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgPanel,
        contentTextStyle: const TextStyle(
            color: AppColors.text, fontFamily: 'KaiwuSans'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgCard,
        side: const BorderSide(color: AppColors.divider),
        labelStyle: const TextStyle(
            color: AppColors.textDim, fontSize: 12, fontFamily: 'KaiwuSans'),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          fontFamily: 'KaiwuSans',
        ),
        selectedColor: AppColors.primary.withValues(alpha: 0.18),
        checkmarkColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.textDim,
        textColor: AppColors.text,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}
