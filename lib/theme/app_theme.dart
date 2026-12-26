import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0D16);
  static const bgTop = Color(0xFF151A2B);
  static const accent = Color(0xFF2FD0FF);
  static const accentAlt = Color(0xFF7C6BFF);
  static const up = Color(0xFFF5485C);
  static const down = Color(0xFF2EBD85);
  static const warn = Color(0xFFFFA24B);
  static const textHi = Color(0xFFF3F6FC);
  static const textMid = Color(0xFF9AA5BC);
  static const textLow = Color(0xFF5E6883);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          secondary: AppColors.accentAlt,
          surface: AppColors.bg,
          onSurface: AppColors.textHi,
        ),
        scaffoldBackgroundColor: Colors.transparent,
      );
}
