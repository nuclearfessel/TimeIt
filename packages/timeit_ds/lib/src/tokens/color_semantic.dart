import 'package:flutter/material.dart';

import '_hex.dart';

/// Semantic chrome colors — Figma `2 · Semantic / Color` (Light / Dark modes).
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
///
/// Contrast (C+B): fills stay brand; [onAccent] is ink for small UI on
/// accent/work/standby. Large type on phase fills uses white. Rest chip
/// labels stay white (ink fails AA on rest blue). [link] is darker vermilion
/// for text on cream.
class TimeItColorSemantic {
  const TimeItColorSemantic({
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.line,
    required this.border,
    required this.borderStrong,
    required this.fg,
    required this.mute,
    required this.accent,
    required this.onAccent,
    required this.link,
    required this.error,
    required this.phaseStandby,
    required this.phaseWork,
    required this.phaseRest,
    required this.phaseComplete,
    required this.pressOnAccent,
    required this.hoverOnAccent,
    required this.pressOnSurface,
    required this.hoverOnSurface,
  });

  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color line;
  final Color border;
  final Color borderStrong;
  final Color fg;
  final Color mute;
  final Color accent;
  /// Ink on accent fills (buttons, FAB, work/standby chips) — AA for small type.
  final Color onAccent;
  /// Darker accent for links on cream/canvas.
  final Color link;
  final Color error;
  final Color phaseStandby;
  final Color phaseWork;
  final Color phaseRest;
  final Color phaseComplete;
  final Color pressOnAccent;
  final Color hoverOnAccent;
  final Color pressOnSurface;
  final Color hoverOnSurface;

  /// White for large type / switch thumb / rest chip labels on phase fills.
  static final onChrome = timeitHex('#FFFFFF');

  static final light = TimeItColorSemantic(
    bg: timeitHex('#F7F6F3'),
    surface: timeitHex('#FFFFFF'),
    surfaceElevated: timeitHex('#EFEDE8'),
    line: timeitHex('#D9D6CF'),
    border: timeitHex('#D9D6CF'),
    borderStrong: timeitHex('#6B6B76'),
    fg: timeitHex('#161618'),
    mute: timeitHex('#6B6B76'),
    accent: timeitHex('#D55E00'),
    onAccent: timeitHex('#161618'),
    link: timeitHex('#AF4D00'),
    error: timeitHex('#B00020'),
    phaseStandby: timeitHex('#009E73'),
    phaseWork: timeitHex('#D55E00'),
    phaseRest: timeitHex('#0072B2'),
    phaseComplete: timeitHex('#111111'),
    pressOnAccent: timeitHex('#FFFFFF47'),
    hoverOnAccent: timeitHex('#FFFFFF24'),
    pressOnSurface: timeitHex('#D55E0033'),
    hoverOnSurface: timeitHex('#D55E001A'),
  );

  static final dark = TimeItColorSemantic(
    bg: timeitHex('#0B0B0C'),
    surface: timeitHex('#161618'),
    surfaceElevated: timeitHex('#1C1C1F'),
    line: timeitHex('#2A2A2E'),
    border: timeitHex('#2A2A2E'),
    borderStrong: timeitHex('#9A9AA3'),
    fg: timeitHex('#F4F4F5'),
    mute: timeitHex('#9A9AA3'),
    accent: timeitHex('#D55E00'),
    onAccent: timeitHex('#161618'),
    link: timeitHex('#AF4D00'),
    error: timeitHex('#B00020'),
    phaseStandby: timeitHex('#009E73'),
    phaseWork: timeitHex('#D55E00'),
    phaseRest: timeitHex('#0072B2'),
    phaseComplete: timeitHex('#111111'),
    pressOnAccent: timeitHex('#FFFFFF47'),
    hoverOnAccent: timeitHex('#FFFFFF24'),
    pressOnSurface: timeitHex('#D55E0033'),
    hoverOnSurface: timeitHex('#D55E001A'),
  );

  static TimeItColorSemantic of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}
