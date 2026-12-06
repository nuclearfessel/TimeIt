import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/typography.dart';
import 'overlays.dart';

/// Segmented Control — Figma `Segmented Control` (Material SegmentedButton themed).
class TimeItSegmented<T> extends StatelessWidget {
  const TimeItSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.expanded = true,
  });

  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final control = SegmentedButton<T>(
      segments: segments,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      showSelectedIcon: false,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.accent;
          return colors.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.onAccent;
          return colors.fg;
        }),
        side: WidgetStatePropertyAll(BorderSide(color: colors.line)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: TimeItRadius.control),
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: TimeItTypography.familyBody,
            fontWeight: TimeItTypography.weightMedium,
            fontSize: TimeItTypography.sizeSm,
          ),
        ),
        overlayColor: TimeItOverlays.forSurface(colors),
      ),
    );

    if (!expanded) return control;
    return SizedBox(width: double.infinity, child: control);
  }
}
