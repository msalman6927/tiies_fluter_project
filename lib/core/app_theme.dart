import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const primaryBlue = Color(0xFF0095F6);
  static const primaryBlueDisabled = Color(0xFFB2DFFC);
  static const link = Color(0xFF00376B);
  static const error = Color(0xFFED4956);
  static const success = Color(0xFF58C322);

  static const lightField = Color(0xFFFAFAFA);
  static const lightBorder = Color(0xFFDBDBDB);
  static const lightTextSecondary = Color(0xFF737373);

  static const darkField = Color(0xFF121212);
  static const darkBorder = Color(0xFF363636);
  static const darkTextSecondary = Color(0xFFA8A8A8);

  /// Brand gradient used for the logo mark.
  static const brandGradient = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [
      Color(0xFFFEDA75),
      Color(0xFFFA7E1E),
      Color(0xFFD62976),
      Color(0xFF962FBF),
      Color(0xFF4F5BD5),
    ],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final field = isDark ? AppColors.darkField : AppColors.lightField;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    OutlineInputBorder outline(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: c, width: w),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? Colors.black : Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        brightness: brightness,
        primary: AppColors.primaryBlue,
        error: AppColors.error,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: secondary, fontSize: 14),
        labelStyle: TextStyle(color: secondary, fontSize: 14),
        floatingLabelStyle: TextStyle(color: secondary, fontSize: 13),
        errorStyle: const TextStyle(fontSize: 12, height: 1.2),
        errorMaxLines: 2,
        border: outline(border),
        enabledBorder: outline(border),
        focusedBorder: outline(isDark ? Colors.white54 : Colors.black45),
        errorBorder: outline(AppColors.error),
        focusedErrorBorder: outline(AppColors.error, 1.4),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
