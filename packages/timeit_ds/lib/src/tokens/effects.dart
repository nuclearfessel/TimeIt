import 'package:flutter/material.dart';

/// Elevation effect styles — Figma Foundations `Elevation/Soft` + `Elevation/Press`.
/// There is no “None” token (flat UI = omit elevation). Source: 2026-12-06 Bridge.
abstract final class TimeItEffects {
  /// Soft drop shadow (optional lift — not used as default chrome in the app).
  static const soft = [
    BoxShadow(
      color: Color(0x1F161618),
      offset: Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  /// Press cue — accent-tinted inner shadow (approximate; prefer overlay fills
  /// for Material buttons via [TimeItColorSemantic.pressOnAccent]).
  static const press = [
    BoxShadow(
      color: Color(0x33AF4D00),
      offset: Offset.zero,
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
}
