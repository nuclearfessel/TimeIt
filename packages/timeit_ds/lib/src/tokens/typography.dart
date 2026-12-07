import 'package:flutter/material.dart';

/// Typography tokens — Figma `1 · Primitive / Typography` + Metrics.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
///
/// Family names are package-qualified (`packages/timeit_ds/…`) so host apps
/// and the gallery resolve the fonts declared in this package’s pubspec.
/// (Bare `HeptaSlab` only works when the host re-registers the same family.)
abstract final class TimeItTypography {
  static const String package = 'timeit_ds';

  /// Asset family id in this package’s pubspec (without package prefix).
  static const String familyDisplayId = 'HeptaSlab';
  static const String familyBodyId = 'PlusJakartaSans';

  /// Resolved [TextStyle.fontFamily] for Hepta Slab (digits + headers).
  /// Must match FontManifest keys from this package’s pubspec fonts.
  static const String familyDisplay = 'packages/timeit_ds/HeptaSlab';

  /// Resolved [TextStyle.fontFamily] for Plus Jakarta Sans (UI copy).
  static const String familyBody = 'packages/timeit_ds/PlusJakartaSans';

  // Primitive sizes — Figma `font/size/*`
  static const double sizeXs = 12;
  static const double sizeSm = 13;
  static const double sizeMd = 15;
  static const double sizeLg = 17;
  static const double sizeXl = 22;
  static const double size2xl = 28;
  static const double sizeDisplay = 72;
  static const double sizeDisplaySm = 48;

  // Letter — Figma `font/letter/*`
  static const double letterTight = -2;
  static const double letterButton = 0.1;

  // Weight — Figma `font/weight/*`
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemibold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;

  // Line — Figma `font/line/*`
  static const double lineDigits = 72;
  static const double lineDigitsSm = 48;
  static const double lineTight = 1;
  static const double lineBody = 1.35;
  static const double lineBodyLoose = 1.4;

  // ── Composed styles (use these; don’t rebuild from ad-hoc sizes) ──────────

  static const TextStyle digits = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeDisplay,
    height: lineTight,
    letterSpacing: letterTight,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle digitsSm = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeDisplaySm,
    height: lineTight,
    letterSpacing: letterTight,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// App bar / screen headers — Hepta xl.
  static const TextStyle header = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeXl,
  );

  /// Card / section titles — Hepta lg+1 (18, matches Home timer cards).
  static const TextStyle title = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 18,
  );

  /// Settings section label — Hepta 18.
  static const TextStyle section = title;

  /// Duration / numeric meta on rows — Hepta 16.
  static const TextStyle meta = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 16,
  );

  /// Slider value readout — Hepta 20.
  static const TextStyle value = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 20,
  );

  /// Filled / outlined button label — Jakarta bold md.
  static const TextStyle button = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: sizeMd,
    letterSpacing: letterButton,
  );

  /// Default UI copy — Jakarta medium md.
  static const TextStyle body = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeMd,
    height: lineBody,
  );

  /// Secondary / mute lines — Jakarta medium sm.
  static const TextStyle subtitle = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeSm,
    height: lineBody,
  );

  /// Sheet option title — Jakarta semibold 16.
  static const TextStyle sheetTitle = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightSemibold,
    fontSize: 16,
    height: 1.2,
  );

  /// Empty-state headline portrait — Hepta 26.
  static const TextStyle emptyHeadline = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 26,
  );

  /// Empty-state headline landscape — Hepta 22 (xl).
  static const TextStyle emptyHeadlineLandscape = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeXl,
  );

  /// Empty-state body portrait.
  static const TextStyle emptyBody = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 14,
    height: lineBodyLoose,
  );

  /// Empty-state body landscape.
  static const TextStyle emptyBodyLandscape = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 13.5,
    height: lineBodyLoose,
  );

  /// Run chrome phase label (WORK / REST).
  static const TextStyle phaseLabel = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 18,
    letterSpacing: 2,
    height: lineTight,
  );

  /// Run chrome phase label when the pane is tight.
  static const TextStyle phaseLabelTight = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 14,
    letterSpacing: 2,
    height: lineTight,
  );

  /// On-chrome primary control (Start / Pause) — Hepta.
  static TextStyle onChromePrimary({required double height}) => TextStyle(
        fontFamily: familyDisplay,
        fontWeight: weightSemibold,
        fontSize: height >= 64 ? 20 : 18,
      );

  /// On-chrome secondary control (Reset / Skip) — Jakarta bold.
  static const TextStyle onChromeSecondary = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 16,
    letterSpacing: 0.2,
  );

  /// Run chrome step summary / up-next — Jakarta medium 14.
  static const TextStyle runMeta = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 14,
    height: 1.3,
  );
}
