import 'package:flutter/material.dart';

/// سیستم طراحی FlashMind — «Pearl Aurora» (تم روشن)
class AppColors {
  // پس‌زمینه‌ها (سفید مرواریدی با ته‌رنگ لوندر)
  static const bg = Color(0xFFF7F8FF);
  static const bgDeep = Color(0xFFECEFFE);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF1F3FD);
  static const surface3 = Color(0xFFE5E9FA);

  // رنگ‌های برند
  static const primary = Color(0xFF6C5CE7); // بنفش نیلی
  static const primary2 = Color(0xFF35B2F5); // آبی آسمانی
  static const accent = Color(0xFFF0589F); // صورتی
  static const amber = Color(0xFFF5A524);

  // معنایی
  static const good = Color(0xFF14B078);
  static const bad = Color(0xFFEF4467);
  static const muted = Color(0xFF6B7392);
  static const text = Color(0xFF1B1F3B);

  /// رنگ روی سطح‌های رنگی/گرادیانی (دکمه‌ها، آیکون‌ها)
  static const onColor = Color(0xFFFFFFFF);

  static const border = Color(0x1F2A2F66);

  /// لایه‌های ظریف روی سطح روشن (به‌جای سفیدِ شفافِ تم تیره)
  static const tint04 = Color(0x0A2A2F66);
  static const tint06 = Color(0x0F2A2F66);
  static const tint08 = Color(0x142A2F66);
  static const tint12 = Color(0x1F2A2F66);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C5CE7), Color(0xFF35B2F5)],
  );
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0589F), Color(0xFF6C5CE7)],
  );
  static const goodGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14B078), Color(0xFF35B2F5)],
  );
  static const badGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4467), Color(0xFFFF8A5C)],
  );

  /// پالت گرادیانی برای درس‌ها (بر اساس شناسه، ثابت و زیبا)
  static const List<List<Color>> lessonPalettes = [
    [Color(0xFF6C5CE7), Color(0xFF35B2F5)],
    [Color(0xFFF0589F), Color(0xFF6C5CE7)],
    [Color(0xFF14B078), Color(0xFF35B2F5)],
    [Color(0xFFF5A524), Color(0xFFF0589F)],
    [Color(0xFF35B2F5), Color(0xFF14B078)],
    [Color(0xFFFF7A4D), Color(0xFFEF4467)],
    [Color(0xFF9B6BFF), Color(0xFFF0589F)],
    [Color(0xFF1FBFAA), Color(0xFF6C5CE7)],
  ];

  static List<Color> paletteFor(int id) =>
      lessonPalettes[id.abs() % lessonPalettes.length];

  /// رنگ هر جعبهٔ لایتنر (از سرد به گرم → سبز)
  static const List<Color> boxColors = [
    Color(0xFFEF4467),
    Color(0xFFFF7A4D),
    Color(0xFFF5A524),
    Color(0xFF35B2F5),
    Color(0xFF6C5CE7),
    Color(0xFF14B078),
  ];
}

/// رنگ‌های شعلهٔ استریک
class FlameColors {
  // [بیرونی بالا، بیرونی پایین، درونی، هستهٔ روشن، درخشش]
  static const List<List<Color>> tiers = [
    [Color(0xFFFF9A3C), Color(0xFFFF5A2A), Color(0xFFFFD166), Color(0xFFFFF3C4), Color(0xFFFF8A3D)],
    [Color(0xFFFF7A2F), Color(0xFFFF3D4A), Color(0xFFFFC24D), Color(0xFFFFF0B8), Color(0xFFFF5A3D)],
    [Color(0xFF5CC8FF), Color(0xFF8B7CFF), Color(0xFFB9F0FF), Color(0xFFFFFFFF), Color(0xFF7C8BFF)],
  ];
}

/// گذار صفحه: سریع، سبک و بدون سایه‌ی شفاف‌روی‌هم
class SnappyTransitions extends PageTransitionsBuilder {
  const SnappyTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: animation,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      ),
      builder: (_, c) {
        // پس‌زمینه تا پایان گذار مات است تا صفحهٔ قبلی از پشت دیده نشود.
        final v = animation.value;
        final a = v < 0.85 ? 1.0 : (1 - (v - 0.85) / 0.15).clamp(0.0, 1.0);
        return ColoredBox(color: AppColors.bg.withOpacity(a), child: c);
      },
    );
  }
}

class AppRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    surface: AppColors.surface,
    primary: AppColors.primary,
    secondary: AppColors.primary2,
    tertiary: AppColors.accent,
    error: AppColors.bad,
    onSurface: AppColors.text,
    onPrimary: Colors.white,
    surfaceContainerHighest: AppColors.surface2,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceTint: Colors.transparent,
  );

  const family = 'Vazirmatn';
  const fallback = ['Vazirmatn', 'Vazir', 'IRANSans', 'Samim', 'Roboto'];
  final base = ThemeData(brightness: Brightness.light, useMaterial3: true);
  final textTheme = base.textTheme
      .apply(
        fontFamily: family,
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
        fontFamilyFallback: fallback,
      )
      .copyWith(
        titleLarge: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.2),
        titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        bodyMedium: const TextStyle(fontSize: 14, height: 1.6),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    fontFamily: family,
    textTheme: textTheme,
    fontFamilyFallback: fallback,
    scaffoldBackgroundColor: Colors.transparent,
    splashFactory: InkRipple.splashFactory,
    dividerColor: AppColors.border,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: SnappyTransitions(),
      TargetPlatform.iOS: SnappyTransitions(),
    }),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.text),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF2A2F5C),
      contentTextStyle: const TextStyle(color: Colors.white, fontFamily: family),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    iconTheme: const IconThemeData(color: AppColors.text),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.surface3,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: const Color(0x332A2F66),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? Colors.white : AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.primary
              : const Color(0xFFCBD1EC)),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    ),
  );
}
