import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';

/// App Bar — Figma `App Bar` (flat, Hepta title, semantic bg).
class TimeItAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TimeItAppBar({
    super.key,
    this.title = '',
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  /// Plain string title (Hepta). Ignored when [titleWidget] is set.
  final String title;

  /// Custom title row (e.g. brand mark + name). Takes precedence over [title].
  final Widget? titleWidget;

  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(TimeItSize.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    return AppBar(
      title: titleWidget ?? Text(title),
      leading: leading,
      actions: actions,
      centerTitle: centerTitle,
      backgroundColor: colors.bg,
      foregroundColor: colors.fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: TimeItTypography.familyDisplay,
        fontWeight: TimeItTypography.weightSemibold,
        fontSize: TimeItTypography.sizeXl,
        color: colors.fg,
      ),
      iconTheme: IconThemeData(color: colors.fg),
      actionsIconTheme: IconThemeData(color: colors.fg),
    );
  }
}
