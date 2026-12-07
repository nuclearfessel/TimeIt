import 'package:flutter/material.dart';
import 'package:timeit_ds/timeit_ds.dart';

import '../models/phase_type.dart';

/// Maps app [PhaseType] → design-system [TimeItPhase].
extension PhaseTypeDs on PhaseType {
  TimeItPhase get asDs => switch (this) {
        PhaseType.standby => TimeItPhase.standby,
        PhaseType.work => TimeItPhase.work,
        PhaseType.rest => TimeItPhase.rest,
      };
}

/// Phase colors — same hex as Foundations `TimeItColorPrimitive` (const for guide literals).
class PhaseColors {
  static const standby = Color(0xFF009E73);
  static const work = Color(0xFFAF4D00);
  static const rest = Color(0xFF0072B2);
  static const complete = Color(0xFF111111);

  static Color of(PhaseType type) => switch (type) {
        PhaseType.standby => standby,
        PhaseType.work => work,
        PhaseType.rest => rest,
      };
}

/// App chrome colors — ThemeExtension bridge over [TimeItColorSemantic].
class TimeItColors extends ThemeExtension<TimeItColors> {
  const TimeItColors({
    required this.bg,
    required this.surface,
    required this.line,
    required this.fg,
    required this.mute,
    required this.accent,
  });

  final Color bg;
  final Color surface;
  final Color line;
  final Color fg;
  final Color mute;
  final Color accent;

  factory TimeItColors.fromSemantic(TimeItColorSemantic s) => TimeItColors(
        bg: s.bg,
        surface: s.surface,
        line: s.line,
        fg: s.fg,
        mute: s.mute,
        accent: s.accent,
      );

  static final dark = TimeItColors.fromSemantic(TimeItColorSemantic.dark);
  static final light = TimeItColors.fromSemantic(TimeItColorSemantic.light);

  static TimeItColors of(BuildContext context) {
    return Theme.of(context).extension<TimeItColors>() ?? TimeItColors.dark;
  }

  TimeItColorSemantic get semantic => TimeItColorSemantic(
        bg: bg,
        surface: surface,
        surfaceElevated: this == dark
            ? TimeItColorSemantic.dark.surfaceElevated
            : TimeItColorSemantic.light.surfaceElevated,
        line: line,
        border: line,
        borderStrong: mute,
        fg: fg,
        mute: mute,
        accent: accent,
        onAccent: TimeItColorSemantic.light.onAccent,
        link: TimeItColorSemantic.light.link,
        error: TimeItColorSemantic.light.error,
        phaseStandby: TimeItColorPrimitive.standby,
        phaseWork: TimeItColorPrimitive.work,
        phaseRest: TimeItColorPrimitive.rest,
        phaseComplete: TimeItColorPrimitive.complete,
        pressOnAccent: TimeItColorSemantic.light.pressOnAccent,
        hoverOnAccent: TimeItColorSemantic.light.hoverOnAccent,
        pressOnSurface: TimeItColorSemantic.light.pressOnSurface,
        hoverOnSurface: TimeItColorSemantic.light.hoverOnSurface,
        scrim: TimeItColorSemantic.light.scrim,
      );

  @override
  TimeItColors copyWith({
    Color? bg,
    Color? surface,
    Color? line,
    Color? fg,
    Color? mute,
    Color? accent,
  }) {
    return TimeItColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      line: line ?? this.line,
      fg: fg ?? this.fg,
      mute: mute ?? this.mute,
      accent: accent ?? this.accent,
    );
  }

  @override
  TimeItColors lerp(ThemeExtension<TimeItColors>? other, double t) {
    if (other is! TimeItColors) return this;
    return TimeItColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      line: Color.lerp(line, other.line, t)!,
      fg: Color.lerp(fg, other.fg, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

class AppTheme {
  /// Shared corner radius — Foundations `radius/md`.
  static const double corner = TimeItRadius.md;

  static BorderRadius get corners => TimeItRadius.control;

  static RoundedRectangleBorder shape({BorderSide side = BorderSide.none}) =>
      RoundedRectangleBorder(borderRadius: corners, side: side);

  static ThemeData dark() => _build(Brightness.dark, TimeItColors.dark);

  static ThemeData light() => _build(Brightness.light, TimeItColors.light);

  /// Prefer [TimeItOverlays] for new code; kept for existing call sites.
  static WidgetStateProperty<Color?> pressOverlay({
    required Color pressed,
    Color? hovered,
    Color? focused,
  }) {
    final hover = hovered ?? pressed.withValues(alpha: pressed.a * 0.65);
    final focus = focused ?? pressed.withValues(alpha: pressed.a * 0.5);
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) return pressed;
      if (states.contains(WidgetState.hovered)) return hover;
      if (states.contains(WidgetState.focused)) return focus;
      return null;
    });
  }

  static ThemeData _build(Brightness brightness, TimeItColors colors) {
    final semantic = TimeItColorSemantic.of(brightness);
    final onAccentPress = semantic.pressOnAccent;
    final onAccentHover = semantic.hoverOnAccent;
    final onSurfacePress = semantic.pressOnSurface;
    final onSurfaceHover = semantic.hoverOnSurface;

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.bg,
      splashFactory: InkRipple.splashFactory,
      splashColor: onSurfacePress,
      highlightColor: onSurfaceHover,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accent,
        onPrimary: semantic.onAccent,
        secondary: colors.accent,
        onSecondary: semantic.onAccent,
        error: semantic.error,
        onError: semantic.onAccent,
        surface: colors.surface,
        onSurface: colors.fg,
        outline: colors.line,
        scrim: semantic.scrim,
      ),
      extensions: [colors],
    );

    final body = base.textTheme.apply(
      fontFamily: TimeItTypography.familyBody,
      bodyColor: colors.fg,
      displayColor: colors.fg,
    );
    TextStyle medium(TextStyle? s) =>
        (s ?? const TextStyle()).copyWith(fontWeight: TimeItTypography.weightMedium);

    return base.copyWith(
      textTheme: body.copyWith(
        bodyLarge: medium(body.bodyLarge),
        bodyMedium: medium(body.bodyMedium),
        bodySmall: medium(body.bodySmall),
        labelLarge: medium(body.labelLarge),
        labelMedium: medium(body.labelMedium),
        labelSmall: medium(body.labelSmall),
        titleSmall: medium(body.titleSmall),
        titleMedium: medium(body.titleMedium),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TimeItTypography.header.copyWith(color: colors.fg),
        iconTheme: IconThemeData(color: colors.fg, weight: 300),
        actionsIconTheme: IconThemeData(color: colors.fg, weight: 300),
      ),
      iconTheme: IconThemeData(color: colors.fg, weight: 300),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: shape(side: BorderSide(color: colors.line)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: semantic.onAccent,
        splashColor: onAccentPress,
        focusColor: onAccentHover,
        hoverColor: onAccentHover,
        shape: shape(),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: TimeItSize.fabPaddingX,
        ),
        extendedIconLabelSpacing: TimeItSize.fabGap,
        extendedTextStyle: TimeItTypography.button,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: semantic.onAccent,
          padding: const EdgeInsets.symmetric(
            horizontal: TimeItSize.buttonPaddingX,
            vertical: TimeItSize.buttonPaddingY,
          ),
          shape: shape(),
          textStyle: TimeItTypography.button,
        ).copyWith(overlayColor: TimeItOverlays.forAccent(semantic)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.fg,
          side: BorderSide(color: colors.line, width: TimeItBorder.button),
          padding: const EdgeInsets.symmetric(
            horizontal: TimeItSize.buttonPaddingX,
            vertical: TimeItSize.buttonPaddingY,
          ),
          shape: shape(),
          textStyle: TimeItTypography.button,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(semantic)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.fg,
          textStyle: TimeItTypography.body,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(semantic)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.fg,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(semantic)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: semantic.onAccent,
          shape: shape(),
        ).copyWith(overlayColor: TimeItOverlays.forAccent(semantic)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          overlayColor: TimeItOverlays.forSurface(semantic),
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: TimeItTypography.body.copyWith(color: colors.fg),
      ),
      dividerColor: colors.line,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surface,
        contentTextStyle: TimeItTypography.body.copyWith(color: colors.fg),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBarrierColor: semantic.scrim,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.fg,
        textColor: colors.fg,
        selectedColor: colors.accent,
      ),
    );
  }

  /// Digits style without a fixed size — call sites set `fontSize`.
  static final digits = TimeItTypography.digits.copyWith(fontSize: null);

  /// Header style without a fixed size — call sites set `fontSize`.
  static final header = TimeItTypography.header.copyWith(fontSize: null);
}
