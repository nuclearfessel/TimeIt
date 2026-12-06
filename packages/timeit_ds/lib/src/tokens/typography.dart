import 'package:flutter/material.dart';

/// Typography tokens — Figma `1 · Primitive / Typography` + Metrics.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
///
/// Flutter [fontFamily] values match the app’s registered asset families
/// (`HeptaSlab`, `PlusJakartaSans`), not the Figma display names.
abstract final class TimeItTypography {
  static const String familyDisplay = 'HeptaSlab';
  static const String familyBody = 'PlusJakartaSans';

  static const double sizeXs = 12;
  static const double sizeSm = 13;
  static const double sizeMd = 15;
  static const double sizeLg = 17;
  static const double sizeXl = 22;
  static const double size2xl = 28;
  static const double sizeDisplay = 72;
  static const double sizeDisplaySm = 48;

  static const double letterTight = -2;
  static const double letterButton = 0.1;

  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemibold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;

  static const double lineDigits = 72;
  static const double lineDigitsSm = 48;
  static const double lineTight = 1;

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

  static const TextStyle header = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeXl,
  );

  static const TextStyle button = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: sizeMd,
    letterSpacing: letterButton,
  );

  static const TextStyle body = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeMd,
  );
}
