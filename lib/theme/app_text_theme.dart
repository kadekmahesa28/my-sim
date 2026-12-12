import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

const String kFontFamily = 'Plus Jakarta Sans';

/// FontFeature untuk angka yang berubah (timer, skor, nomor soal).
const List<FontFeature> kTabularFigures = <FontFeature>[
  FontFeature.tabularFigures(),
];

TextTheme buildTextTheme(NeuPalette palette) {
  final base = Typography.material2021(platform: TargetPlatform.android).black
      .apply(fontFamily: kFontFamily, bodyColor: palette.textPrimary);

  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 48,
      fontWeight: FontWeight.w800,
      height: 1.1,
      color: palette.textPrimary,
    ),
    displayMedium: base.displayMedium?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w800,
      color: palette.textPrimary,
    ),
    displaySmall: base.displaySmall?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
    ),
    headlineLarge: base.headlineLarge?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: palette.textPrimary,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: palette.textPrimary,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: palette.textPrimary,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      color: palette.textPrimary,
    ),
    bodyLarge: base.bodyLarge?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w500,
      height: 1.55,
      color: palette.textPrimary,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: palette.textPrimary,
    ),
    bodySmall: base.bodySmall?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: palette.textSecondary,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0.2,
      color: palette.textPrimary,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontFamily: kFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: palette.textSecondary,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: FontWeight.w600,
      color: palette.textSecondary,
    ),
  );
}
