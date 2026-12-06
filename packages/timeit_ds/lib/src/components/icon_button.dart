import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import 'overlays.dart';

/// Icon Button — Figma `Icon Button` (44×44 hit target by default).
class TimeItIconButton extends StatelessWidget {
  const TimeItIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.iconSize,
    this.compact = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  /// Override foreground (e.g. on phase-colored run chrome).
  final Color? color;

  /// Override glyph size; default [TimeItSize.icon].
  final double? iconSize;

  /// Tighter padding for steppers / dense toolbars.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final fg = color ?? colors.fg;
    final button = IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      icon: Icon(icon, size: iconSize ?? TimeItSize.icon),
      style: IconButton.styleFrom(
        foregroundColor: fg,
        disabledForegroundColor: colors.mute,
        minimumSize: compact
            ? const Size(40, 40)
            : const Size(TimeItSize.iconButton, TimeItSize.iconButton),
        padding: compact ? const EdgeInsets.all(8) : null,
        shape: RoundedRectangleBorder(borderRadius: TimeItRadius.control),
      ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
    );
    return button;
  }
}
