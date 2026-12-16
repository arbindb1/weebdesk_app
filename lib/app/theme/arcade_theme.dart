import 'dart:ui' show FontFeature, lerpDouble;

import 'package:flutter/material.dart';

/// Raw palette. Widgets read colors through [ArcadeTokens], never these hexes.
abstract final class ArcadePalette {
  static const Color canvas = Color(0xFFFFF6E8);
  static const Color surface = Color(0xFFFFFDF8);
  static const Color ink = Color(0xFF231B3A);
  static const Color inkMuted = Color(0xFF675F80);
  static const Color divider = Color(0xFFE9DDCB);
  static const Color dailyDrop = Color(0xFFFFD25C);
  static const Color malClash = Color(0xFF74CBFF);
  static const Color arena = Color(0xFFFF9E66);
  static const Color redFlag = Color(0xFFFF7FA0);
  static const Color slashRed = Color(0xFFE5303F);
  static const Color tierList = Color(0xFFB09BFF);
  static const Color blindRank = Color(0xFF86DDA8);
  static const Color chronoDrop = Color(0xFFFFB0D6);
  static const Color posterSnipe = Color(0xFFCDEA72);
  static const Color aniGrid = Color(0xFF8DB8FF);
  static const Color characterWordle = Color(0xFFFFBC94);
  static const Color connections = Color(0xFFFFB648);
  static const Color emojiPlot = Color(0xFF6FE3D2);

  // Weekly League divisions, Bronze to Monarch: metals, then jewels.
  static const List<Color> leagueTiers = [
    Color(0xFFE2A06F),
    Color(0xFFCBD3E0),
    Color(0xFFFFD25C),
    Color(0xFFA6E6DA),
    Color(0xFF9AD0FF),
    Color(0xFFC3A2FF),
  ];

  // Connections difficulty tiers, easiest to hardest.
  static const Color groupYellow = Color(0xFFFFD25C);
  static const Color groupGreen = Color(0xFF86DDA8);
  static const Color groupBlue = Color(0xFF74CBFF);
  static const Color groupPurple = Color(0xFFB09BFF);

  // Hint tiles: exact / close / miss. Always paired with an icon.
  static const Color hintExact = Color(0xFF86DDA8);
  static const Color hintClose = Color(0xFFFFD25C);
  static const Color hintMiss = Color(0xFFE9DDCB);
}

/// Design tokens exposed through [ThemeData.extensions].
@immutable
class ArcadeTokens extends ThemeExtension<ArcadeTokens> {
  const ArcadeTokens({
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.divider,
    required this.dailyDrop,
    required this.malClash,
    required this.arena,
    required this.redFlag,
    required this.tierList,
    required this.blindRank,
    required this.chronoDrop,
    required this.posterSnipe,
    required this.aniGrid,
    required this.characterWordle,
    required this.hintExact,
    required this.hintClose,
    required this.hintMiss,
    required this.connections,
    required this.emojiPlot,
    required this.groupYellow,
    required this.groupGreen,
    required this.groupBlue,
    required this.groupPurple,
    required this.radius,
    required this.borderWidth,
    required this.gutter,
    required this.offset,
  });

  static const ArcadeTokens standard = ArcadeTokens(
    canvas: ArcadePalette.canvas,
    surface: ArcadePalette.surface,
    ink: ArcadePalette.ink,
    inkMuted: ArcadePalette.inkMuted,
    divider: ArcadePalette.divider,
    dailyDrop: ArcadePalette.dailyDrop,
    malClash: ArcadePalette.malClash,
    arena: ArcadePalette.arena,
    redFlag: ArcadePalette.redFlag,
    tierList: ArcadePalette.tierList,
    blindRank: ArcadePalette.blindRank,
    chronoDrop: ArcadePalette.chronoDrop,
    posterSnipe: ArcadePalette.posterSnipe,
    aniGrid: ArcadePalette.aniGrid,
    characterWordle: ArcadePalette.characterWordle,
    hintExact: ArcadePalette.hintExact,
    hintClose: ArcadePalette.hintClose,
    hintMiss: ArcadePalette.hintMiss,
    connections: ArcadePalette.connections,
    emojiPlot: ArcadePalette.emojiPlot,
    groupYellow: ArcadePalette.groupYellow,
    groupGreen: ArcadePalette.groupGreen,
    groupBlue: ArcadePalette.groupBlue,
    groupPurple: ArcadePalette.groupPurple,
    radius: 18,
    borderWidth: 2,
    gutter: 16,
    offset: 3,
  );

  /// Screen background.
  final Color canvas;

  /// Tiles, sheets, cards.
  final Color surface;

  /// Text, borders, hard shadows, and text on accent fills.
  final Color ink;

  /// Secondary text.
  final Color inkMuted;

  /// Section rules and list separators.
  final Color divider;

  final Color dailyDrop;
  final Color malClash;
  final Color arena;
  final Color redFlag;
  final Color tierList;

  /// Matcha.
  final Color blindRank;

  /// Sakura.
  final Color chronoDrop;

  /// Yuzu.
  final Color posterSnipe;

  /// Ramune.
  final Color aniGrid;

  /// Peach.
  final Color characterWordle;

  /// Hint tile fills: green exact, yellow close, gray miss.
  final Color hintExact;
  final Color hintClose;
  final Color hintMiss;

  /// Mikan.
  final Color connections;

  /// Mint soda.
  final Color emojiPlot;

  /// Connections group banners, easiest (yellow) to hardest (purple).
  final Color groupYellow;
  final Color groupGreen;
  final Color groupBlue;
  final Color groupPurple;

  /// Corner radius for tiles, buttons, sheets.
  final double radius;

  /// Ink outline width (sticker line).
  final double borderWidth;

  /// Screen side padding.
  final double gutter;

  /// Crisp sticker-shadow depth.
  final double offset;

  BorderRadius get borderRadius => BorderRadius.circular(radius);

  Border get outline => Border.all(color: ink, width: borderWidth);

  /// Crisp, unblurred ink sticker shadow offset down-right.
  List<BoxShadow> get hardShadow => [
    BoxShadow(color: ink, offset: Offset(offset, offset)),
  ];

  /// Bold red for slash strokes. A fill only, never text.
  Color get slashRed => ArcadePalette.slashRed;

  /// Fill for Weekly League division [level] (1 Bronze to 6 Monarch).
  Color leagueTier(int level) =>
      ArcadePalette.leagueTiers[level.clamp(1, 6) - 1];

  /// Depth of the 3D bottom lip on [ArcadeButton]-style pressables.
  double get lipDepth => offset + 2;

  /// Fully rounded pill shape for badges, chips, and nav items.
  BorderRadius get pillRadius => BorderRadius.circular(999);

  @override
  ArcadeTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? ink,
    Color? inkMuted,
    Color? divider,
    Color? dailyDrop,
    Color? malClash,
    Color? arena,
    Color? redFlag,
    Color? tierList,
    Color? blindRank,
    Color? chronoDrop,
    Color? posterSnipe,
    Color? aniGrid,
    Color? characterWordle,
    Color? hintExact,
    Color? hintClose,
    Color? hintMiss,
    Color? connections,
    Color? emojiPlot,
    Color? groupYellow,
    Color? groupGreen,
    Color? groupBlue,
    Color? groupPurple,
    double? radius,
    double? borderWidth,
    double? gutter,
    double? offset,
  }) {
    return ArcadeTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      divider: divider ?? this.divider,
      dailyDrop: dailyDrop ?? this.dailyDrop,
      malClash: malClash ?? this.malClash,
      arena: arena ?? this.arena,
      redFlag: redFlag ?? this.redFlag,
      tierList: tierList ?? this.tierList,
      blindRank: blindRank ?? this.blindRank,
      chronoDrop: chronoDrop ?? this.chronoDrop,
      posterSnipe: posterSnipe ?? this.posterSnipe,
      aniGrid: aniGrid ?? this.aniGrid,
      characterWordle: characterWordle ?? this.characterWordle,
      hintExact: hintExact ?? this.hintExact,
      hintClose: hintClose ?? this.hintClose,
      hintMiss: hintMiss ?? this.hintMiss,
      connections: connections ?? this.connections,
      emojiPlot: emojiPlot ?? this.emojiPlot,
      groupYellow: groupYellow ?? this.groupYellow,
      groupGreen: groupGreen ?? this.groupGreen,
      groupBlue: groupBlue ?? this.groupBlue,
      groupPurple: groupPurple ?? this.groupPurple,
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
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      dailyDrop: Color.lerp(dailyDrop, other.dailyDrop, t)!,
      malClash: Color.lerp(malClash, other.malClash, t)!,
      arena: Color.lerp(arena, other.arena, t)!,
      redFlag: Color.lerp(redFlag, other.redFlag, t)!,
      tierList: Color.lerp(tierList, other.tierList, t)!,
      blindRank: Color.lerp(blindRank, other.blindRank, t)!,
      chronoDrop: Color.lerp(chronoDrop, other.chronoDrop, t)!,
      posterSnipe: Color.lerp(posterSnipe, other.posterSnipe, t)!,
      aniGrid: Color.lerp(aniGrid, other.aniGrid, t)!,
      characterWordle: Color.lerp(characterWordle, other.characterWordle, t)!,
      hintExact: Color.lerp(hintExact, other.hintExact, t)!,
      hintClose: Color.lerp(hintClose, other.hintClose, t)!,
      hintMiss: Color.lerp(hintMiss, other.hintMiss, t)!,
      connections: Color.lerp(connections, other.connections, t)!,
      emojiPlot: Color.lerp(emojiPlot, other.emojiPlot, t)!,
      groupYellow: Color.lerp(groupYellow, other.groupYellow, t)!,
      groupGreen: Color.lerp(groupGreen, other.groupGreen, t)!,
      groupBlue: Color.lerp(groupBlue, other.groupBlue, t)!,
      groupPurple: Color.lerp(groupPurple, other.groupPurple, t)!,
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
  static const String displayFont = 'Fredoka';
  static const String bodyFont = 'DMSans';

  static TextTheme _textTheme(ArcadeTokens t) {
    // Fredoka is wide and rounded: sizes sit a notch below a condensed face.
    TextStyle display(double size, [FontWeight weight = FontWeight.w600]) =>
        TextStyle(
          fontFamily: displayFont,
          fontWeight: weight,
          fontSize: size,
          height: 1.05,
          letterSpacing: -0.2,
          color: t.ink,
        );
    TextStyle body(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: bodyFont,
      fontWeight: weight,
      fontSize: size,
      height: 1.3,
      color: color,
    );

    return TextTheme(
      displayLarge: display(40, FontWeight.w700),
      displayMedium: display(34, FontWeight.w700),
      displaySmall: display(30),
      headlineLarge: display(28),
      headlineMedium: display(26),
      headlineSmall: display(21),
      titleLarge: display(18),
      titleMedium: body(15, FontWeight.w700, t.ink),
      titleSmall: body(12, FontWeight.w700, t.ink),
      bodyLarge: body(15, FontWeight.w400, t.ink),
      bodyMedium: body(15, FontWeight.w400, t.ink),
      bodySmall: body(12, FontWeight.w400, t.inkMuted),
      labelLarge: body(15, FontWeight.w700, t.ink),
      labelMedium: body(12, FontWeight.w700, t.ink),
      labelSmall: body(12, FontWeight.w500, t.inkMuted),
    );
  }

  static final ThemeData light = _build();

  static ThemeData _build() {
    const t = ArcadeTokens.standard;
    final colorScheme = const ColorScheme.light().copyWith(
      primary: t.ink,
      onPrimary: t.surface,
      secondary: t.dailyDrop,
      onSecondary: t.ink,
      surface: t.surface,
      onSurface: t.ink,
      error: t.redFlag,
      onError: t.ink,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: t.borderRadius,
      side: BorderSide(color: t.ink, width: t.borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: t.canvas,
      canvasColor: t.canvas,
      colorScheme: colorScheme,
      textTheme: _textTheme(t),
      extensions: const [t],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: t.divider,
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.ink),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(t.radius)),
          side: BorderSide(color: t.ink, width: t.borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.surface,
        contentTextStyle: TextStyle(
          fontFamily: bodyFont,
          color: t.ink,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        border: OutlineInputBorder(
          borderRadius: t.borderRadius,
          borderSide: BorderSide(color: t.ink, width: t.borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: t.borderRadius,
          borderSide: BorderSide(color: t.ink, width: t.borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: t.borderRadius,
          borderSide: BorderSide(color: t.ink, width: t.borderWidth + 1),
        ),
      ),
    );
  }
}
