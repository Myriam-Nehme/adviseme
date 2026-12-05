import 'package:flutter/material.dart';

/// Shared design language for the redesigned AdviseMe app.
class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const primaryLight = Color(0xFF7C70FF);
  static const primaryDark = Color(0xFF312E81);
  static const primarySoft = Color(0xFFEAE8FF);
  static const secondary = Color(0xFF8B5CF6);
  static const accent = Color(0xFF22C7B8);

  static const ink = Color(0xFF15192B);
  static const ink2 = Color(0xFF394155);
  static const muted = Color(0xFF72778A);
  static const line = Color(0xFFE3E7F1);
  static const bg = Color(0xFFF3F1FF);
  static const bg2 = Color(0xFFEFF5FF);

  static const darkBg = Color(0xFF0D1120);
  static const darkPanel = Color(0xFF131A2D);
  static const darkPanelSoft = Color(0xFF1A2138);
  static const darkLine = Color(0xFF2A334A);
  static const darkMuted = Color(0xFF99A3BD);

  static const ok = Color(0xFF0E9F6E);
  static const okSoft = Color(0xFFE5FBF3);
  static const warn = Color(0xFFD38A19);
  static const warnText = Color(0xFF7A4A06);
  static const warnSoft = Color(0xFFFFF6E6);
  static const warnBorder = Color(0xFFF2D5A0);
  static const bad = Color(0xFFD1435A);
  static const badSoft = Color(0xFFFFEFF2);
  static const badBorder = Color(0xFFF6CBD3);
  static const dot = Color(0xFFFF5B7B);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      error: AppColors.bad,
      surface: Colors.white,
    );
    return _base(scheme, Brightness.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryLight,
      brightness: Brightness.dark,
      primary: const Color(0xFF9B94FF),
      secondary: const Color(0xFFC2A7FF),
      error: const Color(0xFFFF7F93),
      surface: AppColors.darkPanel,
    );
    return _base(scheme, Brightness.dark);
  }

  static ThemeData _base(ColorScheme scheme, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.bg,
      canvasColor: dark ? AppColors.darkBg : AppColors.bg,
      textSelectionTheme: TextSelectionThemeData(cursorColor: scheme.primary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF1C243A) : AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerColor: dark ? AppColors.darkLine : AppColors.line,
      cardColor: dark ? AppColors.darkPanel : Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: dark ? Colors.white : AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xAA131A2D) : Colors.white.withAlpha(205),
        hintStyle: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: dark ? AppColors.darkLine : AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: dark ? AppColors.darkLine : AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
            bodyColor: dark ? Colors.white : AppColors.ink,
            displayColor: dark ? Colors.white : AppColors.ink,
          ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.primary.withAlpha(dark ? 200 : 255)
              : (dark ? AppColors.darkLine : AppColors.line),
        ),
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}

class AppText {
  static const title = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.1,
  );
  static const h2 = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 14.5, height: 1.45);
  static const bodyStrong = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
  static const small = TextStyle(fontSize: 12.5, height: 1.35);
  static const eyebrow = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
  );
  static const step = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700);
}

InputDecoration fieldDecoration(BuildContext context, {
  String? hint,
  IconData? icon,
  bool error = false,
  Widget? suffix,
  String? suffixText,
  String? counterText,
}) {
  final scheme = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: scheme.onSurfaceVariant),
    prefixIcon: icon == null ? null : Icon(icon, color: error ? scheme.error : scheme.onSurfaceVariant, size: 20),
    suffixIcon: suffix,
    suffixText: suffixText,
    suffixStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
    counterText: counterText,
    filled: true,
    fillColor: scheme.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: border(error ? scheme.error : scheme.outlineVariant, error ? 1.5 : 1),
    focusedBorder: border(error ? scheme.error : scheme.primary, 1.5),
    border: border(scheme.outlineVariant),
  );
}

/// NFR-06: a fixed height that grows with the phone's text size,
/// so text is never cut off (up to 200%).
double scaledHeight(BuildContext context, double height) {
  final factor = MediaQuery.textScalerOf(context).scale(14) / 14;
  return factor > 1 ? height * factor : height;
}
