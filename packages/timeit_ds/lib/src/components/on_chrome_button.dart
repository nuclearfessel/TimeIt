import 'package:flutter/material.dart';

import '../tokens/radius.dart';
import '../tokens/typography.dart';

enum TimeItOnChromeButtonVariant { filled, outlined }

/// Run-screen controls drawn on a phase-colored (or complete) field.
///
/// Visual contract is the shipped run chrome: primary is inverted fill
/// ([onChrome] background, black label, Hepta); secondary is outline + label
/// in [onChrome]. Not the default semantic [TimeItButton].
class TimeItOnChromeButton extends StatelessWidget {
  const TimeItOnChromeButton({
    super.key,
    required this.label,
    required this.onChrome,
    required this.onPressed,
    this.variant = TimeItOnChromeButtonVariant.filled,
    this.height = 56,
    this.expanded = false,
  });

  final String label;
  final Color onChrome;
  final VoidCallback? onPressed;
  final TimeItOnChromeButtonVariant variant;
  final double height;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final shape = RoundedRectangleBorder(borderRadius: TimeItRadius.control);

    final Widget button = switch (variant) {
      TimeItOnChromeButtonVariant.filled => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: onChrome,
            foregroundColor: Colors.black,
            disabledBackgroundColor: onChrome.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.black.withValues(alpha: 0.7),
            minimumSize: Size(0, height),
            shape: shape,
            textStyle: TextStyle(
              fontFamily: TimeItTypography.familyDisplay,
              fontSize: height >= 64 ? 20 : 18,
              fontWeight: TimeItTypography.weightSemibold,
            ),
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return Colors.black.withValues(alpha: 0.18);
              }
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)) {
                return Colors.black.withValues(alpha: 0.08);
              }
              return null;
            }),
          ),
          child: Text(label),
        ),
      TimeItOnChromeButtonVariant.outlined => SizedBox(
          height: height,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: TimeItRadius.control,
              splashColor: onChrome.withValues(alpha: 0.28),
              highlightColor: onChrome.withValues(alpha: 0.14),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: TimeItRadius.control,
                  border: Border.all(
                    // Same as shipped run chrome: outline sits at 0.55 alpha.
                    color: onChrome.withValues(alpha: 0.55),
                  ),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: TimeItTypography.familyBody,
                      fontSize: 16,
                      fontWeight: TimeItTypography.weightBold,
                      letterSpacing: 0.2,
                      color: onChrome.withValues(alpha: enabled ? 1 : 0.4),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    };

    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
