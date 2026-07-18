import 'package:flutter/material.dart';

/// The exact color tokens from the web app's `src/index.css` `:root` / `[data-theme='dark']`
/// variables, ported 1:1 so both clients render the same palette - not a generic Material theme.
@immutable
class KatKatColors extends ThemeExtension<KatKatColors> {
  final Color text;
  final Color textHeading;
  final Color textMuted;
  final Color bg;
  final Color surface;
  final Color border;
  final Color accent;
  final Color accentHover;
  final Color accentBg;
  final Color danger;
  final Color dangerBg;
  final Color success;
  final Color successBg;

  const KatKatColors({
    required this.text,
    required this.textHeading,
    required this.textMuted,
    required this.bg,
    required this.surface,
    required this.border,
    required this.accent,
    required this.accentHover,
    required this.accentBg,
    required this.danger,
    required this.dangerBg,
    required this.success,
    required this.successBg,
  });

  static const light = KatKatColors(
    text: Color(0xFF3F3D45),
    textHeading: Color(0xFF08060D),
    textMuted: Color(0xFF6B6375),
    bg: Color(0xFFF7F7F9),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E4E7),
    accent: Color(0xFF7C3AED),
    accentHover: Color(0xFF6D28D9),
    accentBg: Color(0x1A7C3AED),
    danger: Color(0xFFDC2626),
    dangerBg: Color(0x1ADC2626),
    success: Color(0xFF16A34A),
    successBg: Color(0x1A16A34A),
  );

  static const dark = KatKatColors(
    text: Color(0xFFD1D0D4),
    textHeading: Color(0xFFF3F4F6),
    textMuted: Color(0xFF9CA3AF),
    bg: Color(0xFF101116),
    surface: Color(0xFF181920),
    border: Color(0xFF2E303A),
    accent: Color(0xFFA78BFA),
    accentHover: Color(0xFFC4B5FD),
    accentBg: Color(0x26A78BFA),
    danger: Color(0xFFF87171),
    dangerBg: Color(0x26F87171),
    success: Color(0xFF4ADE80),
    successBg: Color(0x264ADE80),
  );

  @override
  KatKatColors copyWith({
    Color? text,
    Color? textHeading,
    Color? textMuted,
    Color? bg,
    Color? surface,
    Color? border,
    Color? accent,
    Color? accentHover,
    Color? accentBg,
    Color? danger,
    Color? dangerBg,
    Color? success,
    Color? successBg,
  }) {
    return KatKatColors(
      text: text ?? this.text,
      textHeading: textHeading ?? this.textHeading,
      textMuted: textMuted ?? this.textMuted,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentBg: accentBg ?? this.accentBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
    );
  }

  @override
  KatKatColors lerp(ThemeExtension<KatKatColors>? other, double t) {
    if (other is! KatKatColors) return this;
    return KatKatColors(
      text: Color.lerp(text, other.text, t)!,
      textHeading: Color.lerp(textHeading, other.textHeading, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentBg: Color.lerp(accentBg, other.accentBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
    );
  }
}

extension KatKatThemeContext on BuildContext {
  KatKatColors get colors => Theme.of(this).extension<KatKatColors>()!;
}
