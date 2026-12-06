import 'package:flutter/material.dart';

import '_hex.dart';
import 'color_semantic.dart';

/// Component color contracts — Figma `3 · Component / Color`.
/// Dark mode aliases semantic chrome (fixed Check! 2026-12-06).
class TimeItColorComponent {
  const TimeItColorComponent({
    required this.buttonBackground,
    required this.buttonBorder,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.buttonOutlinedLabel,
    required this.buttonOutlinedIcon,
    required this.chipBackground,
    required this.chipBorder,
    required this.chipLabel,
    required this.chipIcon,
    required this.chipWorkBackground,
    required this.chipWorkLabel,
    required this.chipStandbyBackground,
    required this.chipStandbyLabel,
    required this.chipRestBackground,
    required this.chipRestLabel,
    required this.cardBackground,
    required this.cardBorder,
    required this.cardLabel,
    required this.cardIcon,
    required this.cardElevatedBackground,
    required this.fieldBackground,
    required this.fieldBorder,
    required this.fieldLabel,
    required this.fieldIcon,
    required this.iconButtonBackground,
    required this.iconButtonBorder,
    required this.iconButtonIcon,
    required this.iconButtonLabel,
  });

  final Color buttonBackground;
  final Color buttonBorder;
  final Color buttonLabel;
  final Color buttonIcon;
  final Color buttonOutlinedLabel;
  final Color buttonOutlinedIcon;
  final Color chipBackground;
  final Color chipBorder;
  final Color chipLabel;
  final Color chipIcon;
  final Color chipWorkBackground;
  final Color chipWorkLabel;
  final Color chipStandbyBackground;
  final Color chipStandbyLabel;
  final Color chipRestBackground;
  final Color chipRestLabel;
  final Color cardBackground;
  final Color cardBorder;
  final Color cardLabel;
  final Color cardIcon;
  final Color cardElevatedBackground;
  final Color fieldBackground;
  final Color fieldBorder;
  final Color fieldLabel;
  final Color fieldIcon;
  final Color iconButtonBackground;
  final Color iconButtonBorder;
  final Color iconButtonIcon;
  final Color iconButtonLabel;

  factory TimeItColorComponent.fromSemantic(TimeItColorSemantic s) {
    return TimeItColorComponent(
      buttonBackground: s.accent,
      buttonBorder: s.line,
      buttonLabel: s.onAccent,
      buttonIcon: s.onAccent,
      buttonOutlinedLabel: s.fg,
      buttonOutlinedIcon: s.fg,
      chipBackground: s.surface,
      chipBorder: s.line,
      chipLabel: s.fg,
      chipIcon: s.fg,
      chipWorkBackground: s.phaseWork,
      chipWorkLabel: s.onAccent,
      chipStandbyBackground: s.phaseStandby,
      chipStandbyLabel: s.onAccent,
      chipRestBackground: s.phaseRest,
      // White: ink fails AA on rest blue; large-type exception pair for rest chips.
      chipRestLabel: TimeItColorSemantic.onChrome,
      cardBackground: s.surface,
      cardBorder: s.line,
      cardLabel: s.fg,
      cardIcon: s.fg,
      cardElevatedBackground: s.surfaceElevated,
      fieldBackground: s.surface,
      fieldBorder: s.line,
      fieldLabel: s.fg,
      fieldIcon: s.mute,
      iconButtonBackground: timeitHex('#FFFFFF00'),
      iconButtonBorder: timeitHex('#FFFFFF00'),
      iconButtonIcon: s.fg,
      iconButtonLabel: s.fg,
    );
  }

  static final light = TimeItColorComponent.fromSemantic(TimeItColorSemantic.light);
  static final dark = TimeItColorComponent.fromSemantic(TimeItColorSemantic.dark);

  static TimeItColorComponent of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}
