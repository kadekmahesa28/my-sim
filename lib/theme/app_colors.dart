import 'package:material_ui/material_ui.dart';

import '../models/question.dart';

/// Token warna neumorphism. Light & dark memakai permukaan yang sama dengan
/// latar layar; status selalu punya warna aksen + ikon, bukan bayangan saja.
@immutable
class NeuPalette extends ThemeExtension<NeuPalette> {
  const NeuPalette({
    required this.background,
    required this.surface,
    required this.surfaceDeep,
    required this.shadowLight,
    required this.shadowDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.neutralSoft,
    required this.rambu,
    required this.etika,
    required this.prioritas,
  });

  final Color background;
  final Color surface;
  final Color surfaceDeep;
  final Color shadowLight;
  final Color shadowDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;
  final Color neutralSoft;
  final Color rambu;
  final Color etika;
  final Color prioritas;

  static const NeuPalette light = NeuPalette(
    background: Color(0xFFE4EBF5),
    surface: Color(0xFFE4EBF5),
    surfaceDeep: Color(0xFFD9E1EC),
    shadowLight: Color(0xE6FFFFFF),
    shadowDark: Color(0x99A3B1C6),
    textPrimary: Color(0xFF2D3A4B),
    textSecondary: Color(0xFF5A677A),
    textMuted: Color(0xFF8592A6),
    accent: Color(0xFF4F5BD5),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF1B7A4B),
    successSoft: Color(0xFFD4EDDF),
    danger: Color(0xFFC93A3F),
    dangerSoft: Color(0xFFF6D9DA),
    warning: Color(0xFFC2620A),
    warningSoft: Color(0xFFFBE5CF),
    neutralSoft: Color(0xFFD3DAE5),
    rambu: Color(0xFF2F6FD6),
    etika: Color(0xFF0F8C80),
    prioritas: Color(0xFFB7791F),
  );

  static const NeuPalette dark = NeuPalette(
    background: Color(0xFF2A2E37),
    surface: Color(0xFF2A2E37),
    surfaceDeep: Color(0xFF24272F),
    shadowLight: Color(0xFF363B46),
    shadowDark: Color(0xFF1B1E24),
    textPrimary: Color(0xFFE6E9EF),
    textSecondary: Color(0xFFA7AFBD),
    textMuted: Color(0xFF6F7787),
    accent: Color(0xFF7C86F2),
    onAccent: Color(0xFF14172A),
    success: Color(0xFF4CC38A),
    successSoft: Color(0xFF1F3A2E),
    danger: Color(0xFFF0686C),
    dangerSoft: Color(0xFF45272A),
    warning: Color(0xFFF2A65A),
    warningSoft: Color(0xFF45351F),
    neutralSoft: Color(0xFF3A3F4B),
    rambu: Color(0xFF6EA0F2),
    etika: Color(0xFF4FC7BA),
    prioritas: Color(0xFFE8B45A),
  );

  Color categoryColor(QuestionCategory category) {
    return switch (category) {
      QuestionCategory.rambu => rambu,
      QuestionCategory.etika => etika,
      QuestionCategory.prioritas => prioritas,
    };
  }

  @override
  NeuPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceDeep,
    Color? shadowLight,
    Color? shadowDark,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? warningSoft,
    Color? neutralSoft,
    Color? rambu,
    Color? etika,
    Color? prioritas,
  }) {
    return NeuPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceDeep: surfaceDeep ?? this.surfaceDeep,
      shadowLight: shadowLight ?? this.shadowLight,
      shadowDark: shadowDark ?? this.shadowDark,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      neutralSoft: neutralSoft ?? this.neutralSoft,
      rambu: rambu ?? this.rambu,
      etika: etika ?? this.etika,
      prioritas: prioritas ?? this.prioritas,
    );
  }

  @override
  NeuPalette lerp(ThemeExtension<NeuPalette>? other, double t) {
    if (other is! NeuPalette) return this;
    return NeuPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceDeep: Color.lerp(surfaceDeep, other.surfaceDeep, t)!,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t)!,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      neutralSoft: Color.lerp(neutralSoft, other.neutralSoft, t)!,
      rambu: Color.lerp(rambu, other.rambu, t)!,
      etika: Color.lerp(etika, other.etika, t)!,
      prioritas: Color.lerp(prioritas, other.prioritas, t)!,
    );
  }
}

extension NeuPaletteContext on BuildContext {
  NeuPalette get palette =>
      Theme.of(this).extension<NeuPalette>() ?? NeuPalette.light;
}
