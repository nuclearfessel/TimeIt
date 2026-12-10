import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timeit_ds/timeit_ds.dart';

import '../models/workout_timer.dart';
import '../services/settings_store.dart';
import '../services/timer_store.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'editor_screen.dart';
import 'run_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.settings,
  });

  final TimerStore store;
  final SettingsStore settings;

  Future<void> _create(BuildContext context, TimerKind kind) async {
    final draft =
        kind == TimerKind.simple ? WorkoutTimer.newSimple() : WorkoutTimer.newAdvanced();
    final saved = await Navigator.of(context).push<WorkoutTimer>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          timer: draft,
          isNew: true,
          skipLastRest: settings.skipLastRest,
        ),
      ),
    );
    if (saved != null) {
      await store.upsert(saved);
    }
  }

  Future<void> _edit(BuildContext context, WorkoutTimer timer) async {
    final edited = await Navigator.of(context).push<WorkoutTimer>(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          timer: timer.copy(),
          skipLastRest: settings.skipLastRest,
        ),
      ),
    );
    if (edited != null) {
      await store.upsert(edited);
    }
  }

  Future<void> _rename(BuildContext context, WorkoutTimer timer) async {
    final next = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _TimerNameSheet(initialName: timer.name),
    );
    final name = next?.trim() ?? '';
    // A blank name would leave an unlabelled card, so keep the old one.
    if (name.isEmpty || name == timer.name) return;
    await store.upsert(timer.copy()..name = name);
  }

  Future<void> _delete(BuildContext context, WorkoutTimer timer) async {
    if (settings.deleteWithoutConfirmation) {
      await store.delete(timer.id);
      return;
    }
    final ok = await TimeItDialog.show(
      context: context,
      title: 'Delete timer?',
      body: 'Remove “${timer.name}”?',
      confirmLabel: 'Delete',
    );
    if (ok == true) await store.delete(timer.id);
  }

  /// Context menu anchored at [anchor] (the more button, or the long-press
  /// point): edit, duplicate, delete.
  Future<void> _showMenu(
    BuildContext context,
    WorkoutTimer timer,
    Rect anchor,
  ) async {
    HapticFeedback.selectionClick();
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;

    PopupMenuItem<_TimerAction> item(
      _TimerAction value,
      String label, {
      Color? color,
    }) {
      return PopupMenuItem<_TimerAction>(
        value: value,
        child: Text(
          label,
          style: TimeItTypography.body.copyWith(color: color ?? colors.fg),
        ),
      );
    }

    final action = await showMenu<_TimerAction>(
      context: context,
      position: RelativeRect.fromRect(anchor, Offset.zero & overlay.size),
      color: colors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: TimeItRadius.control,
        side: BorderSide(color: colors.line),
      ),
      items: [
        item(_TimerAction.edit, 'Edit timer'),
        item(_TimerAction.rename, 'Rename timer'),
        item(_TimerAction.duplicate, 'Duplicate timer'),
        item(_TimerAction.delete, 'Delete timer', color: colors.error),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _TimerAction.edit:
        await _edit(context, timer);
      case _TimerAction.rename:
        await _rename(context, timer);
      case _TimerAction.duplicate:
        await store.insertAfter(timer.id, timer.duplicate());
      case _TimerAction.delete:
        await _delete(context, timer);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([store, settings]),
      builder: (context, _) {
        final timers = store.timers;
        return Scaffold(
          appBar: TimeItAppBar(
            titleWidget: TimeItBrand.appBarTitle(),
            actions: [
              TimeItIconButton(
                tooltip: 'Settings',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(settings: settings),
                    ),
                  );
                },
                icon: TimeItIcons.settings,
                fill: 1,
              ),
            ],
          ),
          body: !store.loaded
              ? const Center(
                  child: TimeItProgress(type: TimeItProgressType.circular),
                )
              : timers.isEmpty
                  ? TimeItEmptyState(
                      title: 'Your next routine starts here.',
                      body:
                          'Create a timer. Simple work/rest rounds, or advanced rounds each with their own phase stack.',
                      primaryLabel: 'Create timer',
                      onPrimary: () => _create(context, TimerKind.simple),
                      secondaryLabel: 'Create advanced timer',
                      onSecondary: () => _create(context, TimerKind.advanced),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      // Dragging starts from each card's handle only, so a
                      // long-press on the card still opens its menu.
                      buildDefaultDragHandles: false,
                      proxyDecorator: _dragProxyDecorator,
                      itemCount: timers.length,
                      onReorderItem: store.reorder,
                      itemBuilder: (context, i) {
                        final timer = timers[i];
                        return Padding(
                          key: ValueKey(timer.id),
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TimerCard(
                            timer: timer,
                            index: i,
                            skipLastRest: settings.skipLastRest,
                            onStart: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RunScreen(
                                    timer: timer,
                                    settings: settings,
                                  ),
                                ),
                              );
                            },
                            onMenu: (anchor) =>
                                _showMenu(context, timer, anchor),
                          ),
                        );
                      },
                    ),
          floatingActionButton: timers.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 12),
                  child: TimeItFabExtended(
                    label: 'New timer',
                    onPressed: () async {
                      final kind = await TimeItBottomSheet.show<TimerKind>(
                        context: context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TimeItSheetOption(
                              title: 'Simple timer',
                              subtitle:
                                  'Standby, work, rest phases and rounds',
                              onTap: () => Navigator.pop(
                                context,
                                TimerKind.simple,
                              ),
                            ),
                            const SizedBox(height: TimeItSpace.gapDefault),
                            TimeItSheetOption(
                              title: 'Advanced timer',
                              subtitle:
                                  'Rounds with their own phase stacks',
                              onTap: () => Navigator.pop(
                                context,
                                TimerKind.advanced,
                              ),
                            ),
                          ],
                        ),
                      );
                      if (kind != null && context.mounted) {
                        await _create(context, kind);
                      }
                    },
                  ),
                ),
        );
      },
    );
  }
}

enum _TimerAction { edit, rename, duplicate, delete }

/// Rename sheet for a timer — owns the text controller lifecycle.
class _TimerNameSheet extends StatefulWidget {
  const _TimerNameSheet({required this.initialName});

  final String initialName;

  @override
  State<_TimerNameSheet> createState() => _TimerNameSheetState();
}

class _TimerNameSheetState extends State<_TimerNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _controller.selection =
        TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rename timer',
              style: AppTheme.header.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 12),
            TimeItTextField(
              controller: _controller,
              label: 'Name',
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TimeItButton(
                    label: 'Cancel',
                    variant: TimeItButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TimeItButton(label: 'Save', onPressed: _save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Lifted-card look while dragging a timer (same shadow as the editor).
Widget _dragProxyDecorator(
  Widget child,
  int index,
  Animation<double> animation,
) {
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TimeItSize.cardRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35 * t),
                blurRadius: 18 * t,
                offset: Offset(0, 10 * t),
              ),
            ],
          ),
          child: child,
        ),
      );
    },
    child: child,
  );
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({
    required this.timer,
    required this.index,
    required this.skipLastRest,
    required this.onStart,
    required this.onMenu,
  });

  final WorkoutTimer timer;

  /// Position in the reorderable list (drives the drag handle).
  final int index;
  final bool skipLastRest;
  final VoidCallback onStart;
  /// Called with the rect the context menu should open from.
  final ValueChanged<Rect> onMenu;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final kindLabel =
        timer.kind == TimerKind.simple ? 'Simple' : 'Advanced';
    final total = formatSeconds(timer.totalSeconds(skipLastRest: skipLastRest));
    final summary = timer.kind == TimerKind.simple
        ? '${timer.simpleSteps.length} phases · ${timer.rounds} rounds · $total'
        : '${timer.advancedRoundCount} rounds · ${timer.advancedRounds.fold<int>(0, (n, r) => n + r.repeats)} runs · $total';

    return GestureDetector(
      onLongPressStart: (d) => onMenu(d.globalPosition & Size.zero),
      child: TimeItCard(
        onTap: onStart,
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
        child: Row(
          children: [
            // Drag handle: 40×40 container, same glyph as the editor's.
            ReorderableDragStartListener(
              index: index,
              child: SizedBox(
                width: TimeItSize.iconButton,
                height: TimeItSize.iconButton,
                child: Icon(TimeItIcons.dragHandle, color: colors.mute),
              ),
            ),
            const SizedBox(width: TimeItSpace.gapDefault),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timer.name,
                    style: TimeItTypography.title,
                  ),
                  const SizedBox(height: TimeItSpace.gapTight),
                  Text(
                    '$kindLabel · $summary',
                    style: TimeItTypography.subtitle.copyWith(
                      color: colors.mute,
                    ),
                  ),
                ],
              ),
            ),
            Builder(
              builder: (buttonContext) => TimeItIconButton(
                tooltip: 'More',
                onPressed: () {
                  final box = buttonContext.findRenderObject()! as RenderBox;
                  onMenu(box.localToGlobal(Offset.zero) & box.size);
                },
                icon: TimeItIcons.moreVert,
                weight: 700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
