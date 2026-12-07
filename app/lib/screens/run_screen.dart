import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:timeit_ds/timeit_ds.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/interval_step.dart';
import '../models/workout_timer.dart';
import '../services/settings_store.dart';
import '../services/timer_engine.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({
    super.key,
    required this.timer,
    required this.settings,
  });

  final WorkoutTimer timer;
  final SettingsStore settings;

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  late final TimerEngine engine;
  EngineStatus? _announcedStatus;
  int? _announcedIndex;

  @override
  void initState() {
    super.initState();
    engine = TimerEngine(settings: widget.settings);
    engine.addListener(_onEngineChanged);
    widget.settings.addListener(_onSettingsChanged);
    engine.load(
      widget.timer.expand(skipLastRest: widget.settings.skipLastRest),
    );
    unawaited(_syncWakelock());
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    engine.removeListener(_onEngineChanged);
    unawaited(WakelockPlus.disable());
    engine.dispose();
    super.dispose();
  }

  void _onSettingsChanged() => unawaited(_syncWakelock());

  void _onEngineChanged() {
    unawaited(_syncWakelock());
    final status = engine.status;
    final index = engine.index;
    if (status == _announcedStatus && index == _announcedIndex) return;
    _announcedStatus = status;
    _announcedIndex = index;

    final message = switch (status) {
      EngineStatus.running || EngineStatus.paused => () {
          final phase = engine.phase?.label ?? 'Phase';
          final secs = engine.remaining.inSeconds;
          return '$phase, $secs seconds';
        }(),
      EngineStatus.finished => 'Workout complete',
      EngineStatus.idle => null,
    };
    if (message == null || !mounted) return;
    // Ignore announcement failures — never block the run UI.
    try {
      final view = View.maybeOf(context);
      if (view == null) return;
      unawaited(
        SemanticsService.sendAnnouncement(view, message, TextDirection.ltr),
      );
    } catch (_) {}
  }

  /// Keep the screen awake while a workout is running or paused (Settings).
  Future<void> _syncWakelock() async {
    final hold = widget.settings.keepScreenOnDuringWorkout &&
        (engine.status == EngineStatus.running ||
            engine.status == EngineStatus.paused);
    try {
      if (hold) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Platform wakelock failures must never break the run screen.
    }
  }

  Color _bg(BuildContext context) {
    if (engine.status == EngineStatus.finished) return PhaseColors.complete;
    final phase = engine.phase;
    if (phase == null) return TimeItColors.of(context).bg;
    return PhaseColors.of(phase);
  }

  String get _phaseLabel {
    if (engine.status == EngineStatus.finished) return 'Done';
    return engine.phase?.label.toUpperCase() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final bg = _bg(context);
        const onBg = Colors.white;
        final timerPane = _TimerPane(
          title: widget.timer.name,
          phaseLabel: _phaseLabel,
          digits: formatDuration(engine.remaining),
          progress: engine.status == EngineStatus.finished
              ? 1
              : engine.phaseProgress,
          stepSummary: engine.status == EngineStatus.finished
              ? 'Workout complete'
              : 'Step ${engine.index + 1} of ${engine.totalSteps} · ${formatDuration(engine.totalRemaining)} left',
          showProgress: engine.status != EngineStatus.finished,
          onClose: () => Navigator.pop(context),
          onBg: onBg,
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: bg,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                // Portrait and landscape: timer on top, up next + controls underneath.
                // Never show the phase stack list.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: timerPane),
                    const SizedBox(height: 12),
                    _RunControls(
                      engine: engine,
                      onBg: onBg,
                      horizontal: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TimerPane extends StatelessWidget {
  const _TimerPane({
    required this.title,
    required this.phaseLabel,
    required this.digits,
    required this.progress,
    required this.stepSummary,
    required this.showProgress,
    required this.onClose,
    required this.onBg,
  });

  final String title;
  final String phaseLabel;
  final String digits;
  final double progress;
  final String stepSummary;
  final bool showProgress;
  final VoidCallback onClose;
  final Color onBg;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TimeItIconButton(
              onPressed: onClose,
              icon: TimeItIcons.close,
              color: onBg,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w500,
                  color: onBg.withValues(alpha: 0.9),
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final digitSize = (constraints.maxWidth / 3.8)
                  .clamp(40.0, 96.0)
                  .toDouble();
              final tight = constraints.maxHeight < 220;
              final gap = tight ? 6.0 : 12.0;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth - 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          phaseLabel,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            fontSize: tight ? 14.0 : 18.0,
                            color: onBg.withValues(alpha: 0.92),
                          ),
                        ),
                        SizedBox(height: gap),
                        TimeItTimerDigits(
                          text: digits,
                          color: onBg,
                          compact: tight,
                          fontSize: digitSize,
                        ),
                        SizedBox(height: tight ? 8 : 16),
                        if (showProgress)
                          SizedBox(
                            width: constraints.maxWidth - 16,
                            child: TimeItProgress(
                              type: TimeItProgressType.linear,
                              value: progress,
                              onChrome: true,
                            ),
                          ),
                        SizedBox(height: gap),
                        Text(
                          stepSummary,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: onBg.withValues(alpha: 0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RunControls extends StatelessWidget {
  const _RunControls({
    required this.engine,
    required this.onBg,
    required this.horizontal,
  });

  final TimerEngine engine;
  final Color onBg;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final hasNext = engine.index + 1 < engine.totalSteps &&
        engine.status != EngineStatus.finished;
    // Always reserve the strip height so the timer block does not jump when
    // the last step has no “up next” (portrait and landscape).
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _UpNext(
          next: hasNext ? engine.schedule[engine.index + 1] : null,
          onBg: onBg,
        ),
        const SizedBox(height: 12),
        _Controls(engine: engine, onBg: onBg, horizontal: horizontal),
      ],
    );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext({
    required this.next,
    required this.onBg,
  });

  final IntervalStep? next;
  final Color onBg;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'PlusJakartaSans',
      color: onBg.withValues(alpha: next == null ? 0 : 0.9),
      fontWeight: FontWeight.w500,
      fontSize: 14,
      height: 1.3,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: next == null
            ? Colors.transparent
            : Colors.black.withValues(alpha: 0.18),
        borderRadius: AppTheme.corners,
      ),
      child: Text(
        next == null
            ? 'Up next: '
            : 'Up next: ${next!.type.label} · ${formatSeconds(next!.seconds)}',
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.engine,
    required this.onBg,
    this.horizontal = false,
  });

  final TimerEngine engine;
  final Color onBg;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final running = engine.status == EngineStatus.running;
    final finished = engine.status == EngineStatus.finished;
    final primaryLabel = finished
        ? 'Restart'
        : running
            ? 'Pause'
            : engine.status == EngineStatus.paused
                ? 'Resume'
                : 'Start';

    final controlHeight = horizontal ? 64.0 : 56.0;
    final primary = TimeItOnChromeButton(
      label: primaryLabel,
      onChrome: onBg,
      height: controlHeight,
      expanded: true,
      onPressed: () {
        if (finished) {
          engine.stop();
          engine.start();
        } else {
          engine.toggle();
        }
      },
    );

    if (horizontal) {
      return Row(
        children: [
          Expanded(
            child: TimeItOnChromeButton(
              label: 'Reset',
              onChrome: onBg,
              variant: TimeItOnChromeButtonVariant.outlined,
              height: 64,
              onPressed: engine.stop,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: primary),
          const SizedBox(width: 10),
          Expanded(
            child: TimeItOnChromeButton(
              label: 'Skip',
              onChrome: onBg,
              variant: TimeItOnChromeButtonVariant.outlined,
              height: 64,
              onPressed: finished ? null : engine.skip,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TimeItOnChromeButton(
                label: 'Reset',
                onChrome: onBg,
                variant: TimeItOnChromeButtonVariant.outlined,
                height: 48,
                onPressed: engine.stop,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TimeItOnChromeButton(
                label: 'Skip',
                onChrome: onBg,
                variant: TimeItOnChromeButtonVariant.outlined,
                height: 48,
                onPressed: finished ? null : engine.skip,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
