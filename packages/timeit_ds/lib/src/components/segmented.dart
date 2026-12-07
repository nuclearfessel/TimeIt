import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/typography.dart';
import 'overlays.dart';

/// Segmented Control — Figma `Segmented Control`.
///
/// Same accent / surface / line look as before; the selected fill **slides**
/// between options instead of swapping in place.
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

  static const Duration _slideDuration = Duration(milliseconds: 220);
  static const Curve _slideCurve = Curves.easeInOutCubic;
  static const double _height = 40;
  static const double _iconSize = 18;
  static const double _iconGap = 8;

  @override
  Widget build(BuildContext context) {
    assert(segments.isNotEmpty, 'TimeItSegmented requires at least one segment.');
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final selectedIndex =
        segments.indexWhere((segment) => selected.contains(segment.value));

    final control = Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: TimeItRadius.control,
        side: BorderSide(color: colors.line, width: TimeItBorder.button),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: _height,
        width: expanded ? double.infinity : null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = segments.length;
            final segmentWidth = constraints.maxWidth / count;

            return Stack(
              fit: StackFit.expand,
              children: [
                if (selectedIndex >= 0)
                  AnimatedPositioned(
                    duration: _slideDuration,
                    curve: _slideCurve,
                    left: segmentWidth * selectedIndex,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    child: ColoredBox(color: colors.accent),
                  ),
                Row(
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: _Segment(
                          segment: segments[i],
                          selected: i == selectedIndex,
                          colors: colors,
                          onTap: segments[i].enabled
                              ? () => onSelectionChanged({segments[i].value})
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );

    if (!expanded) return control;
    return SizedBox(width: double.infinity, child: control);
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final ButtonSegment<T> segment;
  final bool selected;
  final TimeItColorSemantic colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.onAccent : colors.fg;
    final content = IconTheme(
      data: IconThemeData(color: fg, size: TimeItSegmented._iconSize),
      child: DefaultTextStyle(
        style: TimeItTypography.subtitle.copyWith(color: fg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (segment.icon != null) segment.icon!,
            if (segment.icon != null && segment.label != null)
              const SizedBox(width: TimeItSegmented._iconGap),
            if (segment.label != null) segment.label!,
          ],
        ),
      ),
    );

    Widget child = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        overlayColor: TimeItOverlays.forSurface(colors),
        child: SizedBox(
          height: TimeItSegmented._height,
          child: Center(child: content),
        ),
      ),
    );

    final tooltip = segment.tooltip;
    if (tooltip != null && tooltip.isNotEmpty) {
      child = Tooltip(message: tooltip, child: child);
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: child,
    );
  }
}
