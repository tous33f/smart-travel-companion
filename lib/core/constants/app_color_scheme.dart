import 'package:flutter/material.dart';

/// ThemeExtension that carries custom colors not covered by Material3 ColorScheme.
/// Access via [BuildContext.colors].
@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.background,
    required this.cardBg,
    required this.bottomBarBg,
    required this.searchBg,
    required this.chipUnselectedBg,
    required this.chipUnselectedText,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.divider,
    required this.shadow,
    required this.drawerHeaderBg,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color background;
  final Color cardBg;
  final Color bottomBarBg;
  final Color searchBg;
  final Color chipUnselectedBg;
  final Color chipUnselectedText;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color divider;
  final Color shadow;
  final Color drawerHeaderBg;
  final Color shimmerBase;
  final Color shimmerHighlight;

  // ── Light ────────────────────────────────────────────────────────────────

  static const light = AppColorScheme(
    background: Color(0xFFF8FAFC),
    cardBg: Color(0xFFFFFFFF),
    bottomBarBg: Color(0xFFFFFFFF),
    searchBg: Color(0xFFF1F5F9),
    chipUnselectedBg: Color(0xFFF1F5F9),
    chipUnselectedText: Color(0xFF64748B),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    textHint: Color(0xFF94A3B8),
    divider: Color(0xFFE2E8F0),
    shadow: Color(0x1A0F172A),
    drawerHeaderBg: Color(0xFF6C63FF),
    shimmerBase: Color(0xFFE2E8F0),
    shimmerHighlight: Color(0xFFF8FAFC),
  );

  // ── Dark ─────────────────────────────────────────────────────────────────

  static const dark = AppColorScheme(
    background: Color(0xFF0F172A),
    cardBg: Color(0xFF1E293B),
    bottomBarBg: Color(0xFF1E293B),
    searchBg: Color(0xFF1E293B),
    chipUnselectedBg: Color(0xFF1E293B),
    chipUnselectedText: Color(0xFFCBD5E1),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textHint: Color(0xFF64748B),
    divider: Color(0xFF334155),
    shadow: Color(0x33000000),
    drawerHeaderBg: Color(0xFF6C63FF),
    shimmerBase: Color(0xFF1E293B),
    shimmerHighlight: Color(0xFF334155),
  );

  // ── ThemeExtension boilerplate ────────────────────────────────────────────

  @override
  AppColorScheme copyWith({
    Color? background,
    Color? cardBg,
    Color? bottomBarBg,
    Color? searchBg,
    Color? chipUnselectedBg,
    Color? chipUnselectedText,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? divider,
    Color? shadow,
    Color? drawerHeaderBg,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppColorScheme(
      background: background ?? this.background,
      cardBg: cardBg ?? this.cardBg,
      bottomBarBg: bottomBarBg ?? this.bottomBarBg,
      searchBg: searchBg ?? this.searchBg,
      chipUnselectedBg: chipUnselectedBg ?? this.chipUnselectedBg,
      chipUnselectedText: chipUnselectedText ?? this.chipUnselectedText,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
      drawerHeaderBg: drawerHeaderBg ?? this.drawerHeaderBg,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other == null) return this;
    return AppColorScheme(
      background: Color.lerp(background, other.background, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      bottomBarBg: Color.lerp(bottomBarBg, other.bottomBarBg, t)!,
      searchBg: Color.lerp(searchBg, other.searchBg, t)!,
      chipUnselectedBg:
          Color.lerp(chipUnselectedBg, other.chipUnselectedBg, t)!,
      chipUnselectedText:
          Color.lerp(chipUnselectedText, other.chipUnselectedText, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      drawerHeaderBg: Color.lerp(drawerHeaderBg, other.drawerHeaderBg, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}

/// Convenience shortcut: `context.colors.textPrimary`
extension AppColorSchemeX on BuildContext {
  AppColorScheme get colors =>
      Theme.of(this).extension<AppColorScheme>() ?? AppColorScheme.light;
}
