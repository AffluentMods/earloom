// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 Affluent Labs LLC

import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import 'cover_scheme.dart';
import 'tokens.dart';
import 'typography.dart';

/// The theme choices offered to the user. Stored in GlobalDb settings.
enum AppThemeMode {
  system,
  light,
  dark,

  /// Dark with pure black surfaces, for OLED screens.
  amoled;

  static AppThemeMode fromName(String? name) =>
      values.firstWhere((m) => m.name == name, orElse: () => AppThemeMode.system);

  ThemeMode get materialMode => switch (this) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark || AppThemeMode.amoled => ThemeMode.dark,
  };
}

abstract final class AppTheme {
  /// Neutral shell scheme. Color in the app comes from covers, not from here.
  static ColorScheme shellScheme(Brightness brightness, {bool amoled = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: NeutralSeed.color,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    );
    if (brightness == Brightness.light) return CoverSchemeService.ensureReadable(toPaper(slateAccents(scheme)));
    return CoverSchemeService.ensureReadable(amoled ? toAmoled(scheme) : scheme);
  }

  /// Light surfaces from [Paper]: a crisp near-white page, white for the
  /// lowest container, and soft cool grays for cards and raised surfaces.
  static ColorScheme toPaper(ColorScheme scheme) {
    assert(scheme.brightness == Brightness.light, 'Paper is the light theme');
    final paper = TonalPalette.of(Paper.hue, Paper.chroma);
    Color tone(int t) => Color(paper.get(t));
    return scheme.copyWith(
      surface: tone(99),
      surfaceBright: tone(99),
      surfaceDim: tone(87),
      surfaceContainerLowest: tone(100),
      surfaceContainerLow: tone(97),
      surfaceContainer: tone(95),
      surfaceContainerHigh: tone(93),
      surfaceContainerHighest: tone(90),
      onSurface: tone(10),
      onSurfaceVariant: tone(30),
      outline: tone(50),
      outlineVariant: tone(85),
      inverseSurface: tone(20),
      onInverseSurface: tone(95),
    );
  }

  /// The light shell's accent roles in [Paper]'s slate, so selected tabs and
  /// neutral buttons match the surfaces instead of a lavender gray.
  static ColorScheme slateAccents(ColorScheme scheme) {
    final slate = TonalPalette.of(Paper.hue, Paper.accentChroma);
    final soft = TonalPalette.of(Paper.hue, Paper.accentChroma * 0.6);
    Color tone(TonalPalette p, int t) => Color(p.get(t));
    return scheme.copyWith(
      primary: tone(slate, 30),
      onPrimary: tone(slate, 100),
      primaryContainer: tone(slate, 90),
      onPrimaryContainer: tone(slate, 10),
      secondary: tone(soft, 40),
      onSecondary: tone(soft, 100),
      secondaryContainer: tone(soft, 89),
      onSecondaryContainer: tone(soft, 10),
    );
  }

  /// Forces the base surfaces of a dark scheme to pure black and keeps the
  /// raised container roles close to it, so cards still separate from the
  /// background.
  static ColorScheme toAmoled(ColorScheme scheme) {
    assert(scheme.brightness == Brightness.dark, 'AMOLED only applies to dark schemes');
    const black = Colors.black;
    Color lift(double amount) => Color.lerp(black, scheme.surfaceContainerHighest, amount)!;
    return scheme.copyWith(
      surface: black,
      surfaceDim: black,
      surfaceContainerLowest: black,
      surfaceContainerLow: lift(0.25),
      surfaceContainer: lift(0.4),
      surfaceContainerHigh: lift(0.6),
      surfaceContainerHighest: lift(0.8),
    );
  }

  static ThemeData light() => fromScheme(shellScheme(Brightness.light));
  static ThemeData dark() => fromScheme(shellScheme(Brightness.dark));
  static ThemeData amoled() => fromScheme(shellScheme(Brightness.dark, amoled: true));

  /// Builds the full theme from any scheme: the neutral shell scheme, or the
  /// scheme of a cover for the screens that take their color from the book.
  static ThemeData fromScheme(ColorScheme scheme) {
    final text = buildTextTheme(scheme);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      // Set explicitly, not left to the default. MaterialApp localizes both
      // text themes, and CoverTheme animates from that localized theme to a
      // fresh one: if this were left to the default, its styles would differ
      // in `inherit` and the animation would throw on its first frame.
      primaryTextTheme: buildTextTheme(
        ColorScheme.fromSeed(
          seedColor: scheme.primary,
          brightness: ThemeData.estimateBrightnessForColor(scheme.primary),
        ),
      ),
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        selectedLabelTextStyle: text.labelMedium?.copyWith(color: scheme.onSurface),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(Radii.card))),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.onSurface.withValues(alpha: 0.18),
        thumbColor: scheme.primary,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
