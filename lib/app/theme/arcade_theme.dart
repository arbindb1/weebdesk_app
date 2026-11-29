import 'dart:ui' show FontFeature, lerpDouble;

import 'package:flutter/material.dart';

/// Raw palette. Widgets read colors through [ArcadeTokens], never these hexes.
abstract final class ArcadePalette {
  static const Color ink = Color(0xFF0B0B12);
  static const Color inkRaised = Color(0xFF15151F);
  static const Color paper = Color(0xFFF4F1E8);
  static const Color paperMuted = Color(0xFFA5A2B3);
  static const Color dailyDrop = Color(0xFFC6FF3D);
  static const Color malClash = Color(0xFF00E5FF);
  static const Color arena = Color(0xFFFF8A1F);
  static const Color redFlag = Color(0xFFFF3B5C);
  static const Color tierList = Color(0xFFA970FF);
}

/// Design tokens exposed through [ThemeData.extensions].
@immutable
class ArcadeTokens extends ThemeExtension<ArcadeTokens> {
  const ArcadeTokens({
    required this.ink,
    required this.inkRaised,
    required this.paper,
    required this.paperMuted,
    required this.dailyDrop,
    required this.malClash,
    required this.arena,
    required this.redFlag,
    required this.tierList,
    required this.radius,
    required this.borderWidth,
    required this.gutter,
    required this.offset,
  });

  static const ArcadeTokens standard = ArcadeTokens(
    ink: ArcadePalette.ink,
    inkRaised: ArcadePalette.inkRaised,
    paper: ArcadePalette.paper,
    paperMuted: ArcadePalette.paperMuted,
    dailyDrop: ArcadePalette.dailyDrop,
    malClash: ArcadePalette.malClash,
    arena: ArcadePalette.arena,
    redFlag: ArcadePalette.redFlag,
    tierList: ArcadePalette.tierList,
    radius: 6,
    borderWidth: 1.5,
    gutter: 16,
    offset: 4,
  );

  final Color ink;
  final Color inkRaised;
  final Color paper;
  final Color paperMuted;
  final Color dailyDrop;
  final Color malClash;
  final Color arena;
  final Color redFlag;
  final Color tierList;

  /// Corner radius for tiles, buttons, sheets.
  final double radius;

  /// Hairline border width; depth comes from borders, not blur.
  final double borderWidth;

  /// Screen side padding.
  final double gutter;

  /// Flat offset-block depth.
  final double offset;

  BorderRadius get borderRadius => BorderRadius.circular(radius);

  @override
  ArcadeTokens copyWith({
    Color? ink,
    Color? inkRaised,
    Color? paper,
    Color? paperMuted,
    Color? dailyDrop,
    Color? malClash,
    Color? arena,
    Color? redFlag,
    Color? tierList,
    double? radius,
    double? borderWidth,
    double? gutter,
    double? offset,
  }) {
    return ArcadeTokens(
      ink: ink ?? this.ink,
      inkRaised: inkRaised ?? this.inkRaised,
      paper: paper ?? this.paper,
      paperMuted: paperMuted ?? this.paperMuted,
      dailyDrop: dailyDrop ?? this.dailyDrop,
      malClash: malClash ?? this.malClash,
      arena: arena ?? this.arena,
      redFlag: redFlag ?? this.redFlag,
      tierList: tierList ?? this.tierList,
      radius: radius ?? this.radius,
      borderWidth: borderWidth ?? this.borderWidth,
      gutter: gutter ?? this.gutter,
      offset: offset ?? this.offset,
    );
  }

  @override
  ArcadeTokens lerp(ThemeExtension<ArcadeTokens>? other, double t) {
    if (other is! ArcadeTokens) return this;
    return ArcadeTokens(
      ink: Color.lerp(ink, other.ink, t)!,
      inkRaised: Color.lerp(inkRaised, other.inkRaised, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      paperMuted: Color.lerp(paperMuted, other.paperMuted, t)!,
      dailyDrop: Color.lerp(dailyDrop, other.dailyDrop, t)!,
      malClash: Color.lerp(malClash, other.malClash, t)!,
      arena: Color.lerp(arena, other.arena, t)!,
      redFlag: Color.lerp(redFlag, other.redFlag, t)!,
      tierList: Color.lerp(tierList, other.tierList, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      gutter: lerpDouble(gutter, other.gutter, t)!,
      offset: lerpDouble(offset, other.offset, t)!,
    );
  }
}

extension ArcadeThemeContext on BuildContext {
  ArcadeTokens get arcade =>
      Theme.of(this).extension<ArcadeTokens>() ?? ArcadeTokens.standard;

  TextTheme get arcadeText => Theme.of(this).textTheme;
}

extension ArcadeTextStyleX on TextStyle {
  /// Tabular figures for scores, timers, counters.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

abstract final class ArcadeTheme {
  static const String displayFont = 'BarlowCondensed';
  static const String bodyFont = 'SpaceGrotesk';

  // Legacy aliases for screens not yet restyled. Prefer [ArcadeTokens].
  static const Color background = ArcadePalette.ink;
  static const Color surface = ArcadePalette.inkRaised;
  static const Color accent = ArcadePalette.tierList;
  static const Color accentSecondary = ArcadePalette.malClash;

  static TextTheme _textTheme(ArcadeTokens t) {
    TextStyle display(double size) => TextStyle(
      fontFamily: displayFont,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: 0.95,
      color: t.paper,
    );
    TextStyle body(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: bodyFont,
      fontWeight: weight,
      fontSize: size,
      height: 1.3,
      color: color,
    );

    return TextTheme(
      displayLarge: display(48),
      displayMedium: display(40),
      displaySmall: display(36),
      headlineLarge: display(32),
      headlineMedium: display(32),
      headlineSmall: display(24),
      titleLarge: display(20),
      titleMedium: body(15, FontWeight.w700, t.paper),
      titleSmall: body(12, FontWeight.w700, t.paper),
      bodyLarge: body(15, FontWeight.w400, t.paper),
      bodyMedium: body(15, FontWeight.w400, t.paper),
      bodySmall: body(12, FontWeight.w400, t.paperMuted),
      labelLarge: body(15, FontWeight.w700, t.paper),
      labelMedium: body(12, FontWeight.w700, t.paper),
      labelSmall: body(12, FontWeight.w500, t.paperMuted),
    );
  }

  static final ThemeData dark = _buildDark();

  static ThemeData _buildDark() {
    const t = ArcadeTokens.standard;
    final colorScheme = const ColorScheme.dark().copyWith(
      primary: t.paper,
      onPrimary: t.ink,
      secondary: t.malClash,
      onSecondary: t.ink,
      surface: t.inkRaised,
      onSurface: t.paper,
      error: t.redFlag,
      onError: t.ink,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: t.borderRadius,
      side: BorderSide(color: t.paperMuted.withValues(alpha: 0.25), width: t.borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: t.ink,
      canvasColor: t.ink,
      colorScheme: colorScheme,
      textTheme: _textTheme(t),
      extensions: const [t],
      appBarTheme: AppBarTheme(
        backgroundColor: t.ink,
        foregroundColor: t.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(color: t.inkRaised, elevation: 0, shape: shape),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.inkRaised,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.paper,
        contentTextStyle: TextStyle(
          fontFamily: bodyFont,
          color: t.ink,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: t.borderRadius),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: t.inkRaised,
        selectedItemColor: t.paper,
        unselectedItemColor: t.paperMuted,
        selectedLabelStyle: const TextStyle(
          fontFamily: bodyFont,
          fontWeight: FontWeight.w700,
        ),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
