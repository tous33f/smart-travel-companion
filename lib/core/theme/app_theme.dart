import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_color_scheme.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(
        brightness: Brightness.light,
        colorExt: AppColorScheme.light,
        scaffoldBg: AppColorScheme.light.background,
      );

  static ThemeData get darkTheme => _build(
        brightness: Brightness.dark,
        colorExt: AppColorScheme.dark,
        scaffoldBg: AppColorScheme.dark.background,
      );

  static ThemeData _build({
    required Brightness brightness,
    required AppColorScheme colorExt,
    required Color scaffoldBg,
  }) {
    final cs = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      extensions: [colorExt],
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: GoogleFonts.poppinsTextTheme(
        brightness == Brightness.dark
            ? ThemeData.dark().textTheme
            : ThemeData.light().textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: colorExt.textPrimary),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colorExt.cardBg,
        surfaceTintColor: Colors.transparent,
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: colorExt.bottomBarBg,
        elevation: 8,
        shadowColor: colorExt.shadow,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: colorExt.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: colorExt.divider),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorExt.searchBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle: TextStyle(color: colorExt.textHint),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorExt.bottomBarBg,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: colorExt.textHint,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}

