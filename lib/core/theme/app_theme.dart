import 'package:flutter/material.dart';

@immutable
class JeevadayaColors extends ThemeExtension<JeevadayaColors> {
  const JeevadayaColors({
    required this.scaffoldBg,
    required this.cardBg,
    required this.warmCream,
    required this.border,
    required this.ink,
    required this.mutedInk,
    required this.accentGold,
    required this.successBg,
    required this.successFg,
    required this.warningBg,
    required this.warningFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.infoBg,
    required this.infoFg,
  });

  final Color scaffoldBg;
  final Color cardBg;
  final Color warmCream;
  final Color border;
  final Color ink;
  final Color mutedInk;
  final Color accentGold;
  final Color successBg;
  final Color successFg;
  final Color warningBg;
  final Color warningFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color infoBg;
  final Color infoFg;

  static const light = JeevadayaColors(
    scaffoldBg: Color(0xFFFAF7F2),
    cardBg: Color(0xFFFFFFFF),
    warmCream: Color(0xFFF5EFE6),
    border: Color(0xFFE7E0D6),
    ink: Color(0xFF1C1917),
    mutedInk: Color(0xFF78716C),
    accentGold: Color(0xFFD97706),
    successBg: Color(0xFFDCFCE7),
    successFg: Color(0xFF15803D),
    warningBg: Color(0xFFFEF3C7),
    warningFg: Color(0xFFB45309),
    dangerBg: Color(0xFFFFE4E6),
    dangerFg: Color(0xFFBE123C),
    infoBg: Color(0xFFFFEDD5),
    infoFg: Color(0xFF9A3412),
  );

  @override
  JeevadayaColors copyWith({
    Color? scaffoldBg,
    Color? cardBg,
    Color? warmCream,
    Color? border,
    Color? ink,
    Color? mutedInk,
    Color? accentGold,
    Color? successBg,
    Color? successFg,
    Color? warningBg,
    Color? warningFg,
    Color? dangerBg,
    Color? dangerFg,
    Color? infoBg,
    Color? infoFg,
  }) {
    return JeevadayaColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      warmCream: warmCream ?? this.warmCream,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      accentGold: accentGold ?? this.accentGold,
      successBg: successBg ?? this.successBg,
      successFg: successFg ?? this.successFg,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerFg: dangerFg ?? this.dangerFg,
      infoBg: infoBg ?? this.infoBg,
      infoFg: infoFg ?? this.infoFg,
    );
  }

  @override
  JeevadayaColors lerp(ThemeExtension<JeevadayaColors>? other, double t) {
    if (other is! JeevadayaColors) return this;
    return JeevadayaColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      warmCream: Color.lerp(warmCream, other.warmCream, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
    );
  }
}

extension JeevadayaThemeX on BuildContext {
  JeevadayaColors get jColors =>
      Theme.of(this).extension<JeevadayaColors>() ?? JeevadayaColors.light;
}

ThemeData buildAppTheme() {
  const seed = Color(0xFF9A3412);
  const colors = JeevadayaColors.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    surface: colors.scaffoldBg,
  ).copyWith(
    primary: seed,
    onPrimary: Colors.white,
    secondary: colors.accentGold,
    surface: colors.scaffoldBg,
    surfaceContainerLowest: colors.cardBg,
    surfaceContainerLow: colors.warmCream,
    outlineVariant: colors.border,
    onSurface: colors.ink,
    onSurfaceVariant: colors.mutedInk,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: const [colors],
    scaffoldBackgroundColor: colors.scaffoldBg,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.scaffoldBg,
      foregroundColor: colors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: colors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.cardBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.cardBg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: seed, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        side: BorderSide(color: colors.border),
        backgroundColor: colors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.cardBg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.infoBg,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? seed : colors.mutedInk,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? seed : colors.mutedInk);
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.cardBg,
      indicatorColor: colors.infoBg,
      selectedIconTheme: const IconThemeData(color: seed),
      unselectedIconTheme: IconThemeData(color: colors.mutedInk),
      selectedLabelTextStyle: const TextStyle(
        color: seed,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: colors.mutedInk,
        fontWeight: FontWeight.w500,
        fontSize: 12,
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
  );
}
