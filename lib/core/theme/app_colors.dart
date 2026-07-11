import 'package:flutter/material.dart';

/// Brand colors — constant across light & dark (elegant fashion look:
/// near-black ink + warm gold accent). Surface/text colors that must flip
/// between light and dark live in [AppPalette] below.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1E1E1E);
  static const Color accent = Color(0xFFC9A227);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);

  // Light-mode defaults kept for backwards compatibility. Prefer
  // `context.palette.*` in widgets so colors adapt to the active theme.
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF757575);
  static const Color inputFill = Color(0xFFF2F2F2);
}

/// Theme-aware surface & text colors. Read via `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color inputFill;
  final Color textPrimary;
  final Color textSecondary;

  /// A high-contrast ink color for filled controls (selected chips, avatars,
  /// borders). Near-black on light, near-white on dark so it stays visible.
  final Color ink;

  /// Text/icon color that reads well on top of an [ink] fill.
  final Color onInk;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.inputFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.ink,
    required this.onInk,
  });

  static const AppPalette light = AppPalette(
    background: Color(0xFFFAFAFA),
    surface: Colors.white,
    inputFill: Color(0xFFF2F2F2),
    textPrimary: Color(0xFF1E1E1E),
    textSecondary: Color(0xFF757575),
    ink: Color(0xFF1E1E1E),
    onInk: Colors.white,
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    inputFill: Color(0xFF2C2C2C),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA8A8A8),
    ink: Color(0xFFF5F5F5),
    onInk: Color(0xFF1E1E1E),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? inputFill,
    Color? textPrimary,
    Color? textSecondary,
    Color? ink,
    Color? onInk,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      inputFill: inputFill ?? this.inputFill,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      ink: ink ?? this.ink,
      onInk: onInk ?? this.onInk,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
    );
  }
}

/// Convenient access to the active [AppPalette] from any widget.
extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
