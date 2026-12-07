import 'package:flutter/material.dart';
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
                icon: Icons.settings_outlined,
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
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: timers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final timer = timers[i];
                        return _TimerCard(
                          timer: timer,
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
                          onEdit: () async {
                            final edited =
                                await Navigator.of(context).push<WorkoutTimer>(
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
                          },
                          onDelete: () async {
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
                          },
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

class _TimerCard extends StatelessWidget {
  const _TimerCard({
    required this.timer,
    required this.skipLastRest,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkoutTimer timer;
  final bool skipLastRest;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final kindLabel =
        timer.kind == TimerKind.simple ? 'Simple' : 'Advanced';
    final total = formatSeconds(timer.totalSeconds(skipLastRest: skipLastRest));
    final summary = timer.kind == TimerKind.simple
        ? '${timer.simpleSteps.length} phases · ${timer.rounds} rounds · $total'
        : '${timer.advancedRoundCount} rounds · ${timer.advancedRounds.fold<int>(0, (n, r) => n + r.repeats)} runs · $total';

    return TimeItCard(
      onTap: onStart,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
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
          TimeItIconButton(
            tooltip: 'Edit',
            onPressed: onEdit,
            icon: Icons.edit_outlined,
          ),
          TimeItIconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: Icons.delete_outline,
          ),
        ],
      ),
    );
  }
}
