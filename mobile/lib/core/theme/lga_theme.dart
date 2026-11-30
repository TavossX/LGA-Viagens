import 'package:material_ui/material_ui.dart';

import 'lga_colors.dart';

class LgaTheme {
  const LgaTheme._();

  static ThemeData light() {
    final textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: LgaColors.neutral900,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: LgaColors.neutral900,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: LgaColors.neutral900,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: LgaColors.neutral800,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: LgaColors.neutral800,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: LgaColors.neutral800,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: LgaColors.neutral700,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: LgaColors.neutral500,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: LgaColors.neutral700,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Funnel Sans',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: LgaColors.neutral500,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Funnel Sans',
      scaffoldBackgroundColor: LgaColors.neutral50,
      colorScheme: const ColorScheme.light(
        primary: LgaColors.brand500,
        onPrimary: Colors.white,
        primaryContainer: LgaColors.brand50,
        onPrimaryContainer: LgaColors.brand900,
        secondary: LgaColors.brand800,
        onSecondary: Colors.white,
        secondaryContainer: LgaColors.brand100,
        onSecondaryContainer: LgaColors.brand900,
        surface: Colors.white,
        onSurface: LgaColors.neutral800,
        surfaceContainerHighest: LgaColors.neutral100,
        outline: LgaColors.neutral200,
        outlineVariant: LgaColors.neutral100,
        error: LgaColors.error,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: LgaColors.neutral900,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Funnel Sans',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: LgaColors.neutral900,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: LgaColors.neutral100,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LgaColors.neutral200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LgaColors.neutral200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LgaColors.brand500, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LgaColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LgaColors.error, width: 1.5),
        ),
        labelStyle: TextStyle(
          fontFamily: 'Funnel Sans',
          fontWeight: FontWeight.w600,
          color: LgaColors.neutral700,
        ),
        hintStyle: TextStyle(
          fontFamily: 'Funnel Sans',
          color: LgaColors.neutral500,
        ),
        prefixIconColor: LgaColors.neutral500,
        suffixIconColor: LgaColors.neutral500,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LgaColors.brand500,
          foregroundColor: Colors.white,
          disabledBackgroundColor: LgaColors.brand200,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          textStyle: TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          minimumSize: const Size(0, 52),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LgaColors.brand700,
          side: const BorderSide(color: LgaColors.neutral200),
          textStyle: TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          minimumSize: const Size(0, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LgaColors.brand600,
          textStyle: TextStyle(
            fontFamily: 'Funnel Sans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: LgaColors.neutral200),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LgaColors.brand50,
        selectedColor: LgaColors.brand100,
        side: const BorderSide(color: LgaColors.brand100),
        labelStyle: TextStyle(
          fontFamily: 'Funnel Sans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: LgaColors.brand800,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: LgaColors.brand700,
        unselectedLabelColor: LgaColors.neutral500,
        indicatorColor: LgaColors.brand500,
        dividerColor: LgaColors.neutral100,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LgaColors.brand500,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LgaColors.neutral900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: TextStyle(
          fontFamily: 'Funnel Sans',
          color: Colors.white,
        ),
      ),
    );
  }
}
