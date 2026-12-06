import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/interval_step.dart';
import '../models/phase_type.dart';
import '../models/timer_round.dart';
import '../models/workout_timer.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.timer,
    this.isNew = false,
    this.skipLastRest = true,
  });

  final WorkoutTimer timer;
  final bool isNew;

  /// Matches Settings → Skip last rest for the Total line.
  final bool skipLastRest;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late WorkoutTimer draft;
  late TextEditingController _name;
  final ScrollController _pageScroll = ScrollController();

  /// While reordering, scroll the editor page when the pointer nears an edge.
  bool _dragAutoScrollActive = false;
  Offset? _dragPointer;
  Timer? _dragAutoScrollTimer;

  static const double _dragEdgePx = 72;
  static const double _dragMaxStepPx = 18;

  @override
  void initState() {
    super.initState();
    draft = widget.timer.copy();
    _name = TextEditingController(text: draft.name);
  }

  @override
  void dispose() {
    _endDragAutoScroll();
    _name.dispose();
    _pageScroll.dispose();
    super.dispose();
  }

  void _beginDragAutoScroll() {
    if (_dragAutoScrollActive) return;
    _dragAutoScrollActive = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onDragPointer);
    _dragAutoScrollTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _tickDragAutoScroll(),
    );
  }

  void _endDragAutoScroll() {
    if (!_dragAutoScrollActive && _dragAutoScrollTimer == null) return;
    _dragAutoScrollActive = false;
    _dragPointer = null;
    _dragAutoScrollTimer?.cancel();
    _dragAutoScrollTimer = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onDragPointer);
  }

  void _onDragPointer(PointerEvent event) {
    if (event is PointerMoveEvent || event is PointerHoverEvent) {
      _dragPointer = event.position;
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _endDragAutoScroll();
    }
  }

  void _tickDragAutoScroll() {
    if (!_dragAutoScrollActive ||
        _dragPointer == null ||
        !_pageScroll.hasClients) {
      return;
    }
    final media = MediaQuery.of(context);
    final y = _dragPointer!.dy;
    final topBound = media.padding.top + kToolbarHeight + _dragEdgePx;
    final bottomBound =
        media.size.height - media.padding.bottom - _dragEdgePx;

    double delta = 0;
    if (y < topBound) {
      final t = ((topBound - y) / _dragEdgePx).clamp(0.0, 1.0);
      delta = -_dragMaxStepPx * t;
    } else if (y > bottomBound) {
      final t = ((y - bottomBound) / _dragEdgePx).clamp(0.0, 1.0);
      delta = _dragMaxStepPx * t;
    }
    if (delta == 0) return;

    final next = (_pageScroll.offset + delta).clamp(
      0.0,
      _pageScroll.position.maxScrollExtent,
    );
    if (next != _pageScroll.offset) {
      _pageScroll.jumpTo(next);
    }
  }

  void _save() {
    draft.name =
        _name.text.trim().isEmpty ? 'Untitled timer' : _name.text.trim();
    if (draft.kind == TimerKind.simple) {
      draft.syncSimpleScalarsFromSteps();
      if (draft.simpleSteps.where((s) => s.seconds > 0).isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least one phase.')),
        );
        return;
      }
    }
    if (draft.kind == TimerKind.advanced) {
      final hasPhase = draft.advancedRounds
          .any((round) => round.activeSteps().isNotEmpty);
      if (!hasPhase) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Add at least one phase in a round.'),
          ),
        );
        return;
      }
    }
    Navigator.of(context).pop(draft);
  }

  void _addSimplePhase(PhaseType type) {
    final seconds = switch (type) {
      PhaseType.standby => 10,
      PhaseType.work => 40,
      PhaseType.rest => 20,
    };
    setState(() {
      draft.simpleSteps.add(IntervalStep(type: type, seconds: seconds));
      draft.syncSimpleScalarsFromSteps();
    });
  }

  static const int _maxPhaseSeconds =
      _DurationWheelSheet.maxMinutes * 60 + _DurationWheelSheet.maxSeconds;

  Future<int?> _pickSeconds(String title, int current) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DurationWheelSheet(
        title: title,
        initialSeconds: current,
      ),
    );
  }

  void _setRounds(int next) {
    setState(() => draft.rounds = next.clamp(1, 99));
  }

  Future<void> _pickRounds() async {
    final next = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RoundsWheelSheet(initial: draft.rounds),
    );
    if (next != null) _setRounds(next);
  }

  Future<PhaseType?> _pickPhase(BuildContext context) {
    final colors = TimeItColors.of(context);
    return showModalBottomSheet<PhaseType>(
      context: context,
      backgroundColor: colors.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < PhaseType.values.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                _SheetPhaseOption(
                  type: PhaseType.values[i],
                  onTap: () => Navigator.pop(ctx, PhaseType.values[i]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? 'New timer' : 'Edit timer'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        controller: _pageScroll,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          TextField(
            controller: _name,
            style: AppTheme.header.copyWith(fontSize: 22),
            textInputAction: TextInputAction.next,
            onTap: () {
              // Some devices keep focus without showing the IME; force it.
              SystemChannels.textInput.invokeMethod<void>('TextInput.show');
            },
            decoration: InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(borderRadius: AppTheme.corners),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            draft.kind == TimerKind.simple ? 'Simple' : 'Advanced',
            style: TextStyle(
              color: TimeItColors.of(context).mute,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          if (draft.kind == TimerKind.simple) ..._simpleFields(),
          if (draft.kind == TimerKind.advanced) ..._advancedFields(context),
          const SizedBox(height: 24),
          Text(
            'Total ${formatSeconds(draft.totalSeconds(skipLastRest: widget.skipLastRest))}',
            style: TextStyle(
              color: TimeItColors.of(context).mute,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _simpleFields() {
    final colors = TimeItColors.of(context);
    return [
      Text(
        'Build the phase stack for each round. Standby before the first work runs once; rounds repeat from the first work phase.',
        style: TextStyle(
          color: colors.mute,
          height: 1.35,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 12),
      if (draft.simpleSteps.isNotEmpty) ...[
        _PhaseStackCard(
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            proxyDecorator: _stackProxyDecorator,
            itemCount: draft.simpleSteps.length,
            onReorderStart: (_) => _beginDragAutoScroll(),
            onReorderEnd: (_) => _endDragAutoScroll(),
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                final item = draft.simpleSteps.removeAt(oldIndex);
                draft.simpleSteps.insert(newIndex, item);
                draft.syncSimpleScalarsFromSteps();
              });
            },
            itemBuilder: (context, index) {
              final step = draft.simpleSteps[index];
              return _StepTile(
                key: ValueKey(
                  'simple-step-$index-${step.type.name}-${step.seconds}',
                ),
                index: index,
                step: step,
                showDividerBelow: index < draft.simpleSteps.length - 1,
                onType: () async {
                  final next = await _pickPhase(context);
                  if (next != null) {
                    setState(() {
                      draft.simpleSteps[index].type = next;
                      draft.syncSimpleScalarsFromSteps();
                    });
                  }
                },
                onDuration: () async {
                  final v = await _pickSeconds(step.type.label, step.seconds);
                  if (v != null) {
                    setState(() {
                      draft.simpleSteps[index].seconds = v.clamp(
                        step.type == PhaseType.work ? 1 : 0,
                        _maxPhaseSeconds,
                      );
                      draft.syncSimpleScalarsFromSteps();
                    });
                  }
                },
                onDelete: () {
                  setState(() {
                    draft.simpleSteps.removeAt(index);
                    draft.syncSimpleScalarsFromSteps();
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
      _PhaseAddControl(onAdd: _addSimplePhase),
      if (draft.simpleSteps.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Add at least one phase.',
            style: TextStyle(
              color: colors.mute,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      const SizedBox(height: 16),
      _RoundsStepper(
        label: 'Rounds',
        value: draft.rounds,
        onNudge: _setRounds,
        onPick: _pickRounds,
      ),
    ];
  }

  List<Widget> _advancedFields(BuildContext context) {
    final colors = TimeItColors.of(context);
    return [
      Text(
        'Each round has its own phase stack and can run up to 99 times. Drag rounds to reorder — numbers update automatically.',
        style: TextStyle(
          color: colors.mute,
          height: 1.35,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 12),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        proxyDecorator: _roundProxyDecorator,
        itemCount: draft.advancedRounds.length,
        onReorderStart: (_) => _beginDragAutoScroll(),
        onReorderEnd: (_) => _endDragAutoScroll(),
        onReorderItem: (oldIndex, newIndex) {
          setState(() {
            final item = draft.advancedRounds.removeAt(oldIndex);
            draft.advancedRounds.insert(newIndex, item);
          });
        },
        itemBuilder: (context, roundIndex) {
          final round = draft.advancedRounds[roundIndex];
          return _RoundCard(
            key: ValueKey(round.id),
            roundIndex: roundIndex,
            roundNumber: roundIndex + 1,
            round: round,
            onReorderDragStart: _beginDragAutoScroll,
            onReorderDragEnd: _endDragAutoScroll,
            onDeleteRound: () {
              setState(() => draft.advancedRounds.removeAt(roundIndex));
            },
            onDuplicateRound: () {
              setState(() {
                draft.advancedRounds.insert(
                  roundIndex + 1,
                  TimerRound(
                    steps: round.steps.map((s) => s.copy()).toList(),
                    repeats: round.repeats,
                  ),
                );
              });
            },
            onRepeatsNudge: (next) {
              setState(() => round.repeats = next.clamp(1, 99));
            },
            onRepeatsPick: () async {
              final next = await showModalBottomSheet<int>(
                context: context,
                backgroundColor: colors.surface,
                isScrollControlled: true,
                builder: (_) => _RoundsWheelSheet(initial: round.repeats),
              );
              if (next != null) {
                setState(() => round.repeats = next.clamp(1, 99));
              }
            },
            onReorderPhases: (oldIndex, newIndex) {
              setState(() {
                final item = round.steps.removeAt(oldIndex);
                round.steps.insert(newIndex, item);
              });
            },
            onAddPhase: (type) {
              setState(() {
                final seconds = switch (type) {
                  PhaseType.standby => 10,
                  PhaseType.work => 40,
                  PhaseType.rest => 20,
                };
                round.steps.add(IntervalStep(type: type, seconds: seconds));
              });
            },
            onPhaseType: (stepIndex) async {
              final next = await _pickPhase(context);
              if (next != null) {
                setState(() => round.steps[stepIndex].type = next);
              }
            },
            onPhaseDuration: (stepIndex) async {
              final step = round.steps[stepIndex];
              final v = await _pickSeconds(step.type.label, step.seconds);
              if (v != null) {
                setState(
                  () => step.seconds = v.clamp(1, _maxPhaseSeconds),
                );
              }
            },
            onDeletePhase: (stepIndex) {
              setState(() => round.steps.removeAt(stepIndex));
            },
          );
        },
      ),
      if (draft.advancedRounds.isEmpty) ...[
        Text(
          'No rounds yet. Add one to build this timer.',
          style: TextStyle(
            color: colors.mute,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
      ] else
        const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          onPressed: () {
            setState(() {
              draft.advancedRounds.add(
                TimerRound(
                  steps: [
                    IntervalStep(type: PhaseType.work, seconds: 40),
                    IntervalStep(type: PhaseType.rest, seconds: 20),
                  ],
                ),
              );
            });
          },
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            shape: AppTheme.shape(),
          ).copyWith(
            overlayColor: AppTheme.pressOverlay(
              pressed: Colors.white.withValues(alpha: 0.28),
              hovered: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          icon: const Icon(Icons.add, weight: 700),
          label: const Text(
            'Add round',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ];
  }
}

class _RoundCard extends StatelessWidget {
  const _RoundCard({
    super.key,
    required this.roundIndex,
    required this.roundNumber,
    required this.round,
    required this.onReorderDragStart,
    required this.onReorderDragEnd,
    required this.onDeleteRound,
    required this.onDuplicateRound,
    required this.onRepeatsNudge,
    required this.onRepeatsPick,
    required this.onReorderPhases,
    required this.onAddPhase,
    required this.onPhaseType,
    required this.onPhaseDuration,
    required this.onDeletePhase,
  });

  final int roundIndex;
  final int roundNumber;
  final TimerRound round;
  final VoidCallback onReorderDragStart;
  final VoidCallback onReorderDragEnd;
  final VoidCallback onDeleteRound;
  final VoidCallback onDuplicateRound;
  final ValueChanged<int> onRepeatsNudge;
  final VoidCallback onRepeatsPick;
  final void Function(int oldIndex, int newIndex) onReorderPhases;
  final void Function(PhaseType type) onAddPhase;
  final void Function(int stepIndex) onPhaseType;
  final void Function(int stepIndex) onPhaseDuration;
  final void Function(int stepIndex) onDeletePhase;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ReorderableDragStartListener(
                  index: roundIndex,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.drag_handle, color: colors.mute),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Round $roundNumber',
                    style: AppTheme.header.copyWith(fontSize: 18),
                  ),
                ),
                IconButton(
                  tooltip: 'Duplicate round',
                  onPressed: onDuplicateRound,
                  // Smaller glyph; same 48×48 padded hit target as delete.
                  iconSize: 20,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  icon: const Icon(Icons.copy_outlined),
                ),
                IconButton(
                  tooltip: 'Delete round',
                  onPressed: onDeleteRound,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 4, 8),
              child: _InlineTimesStepper(
                value: round.repeats,
                onNudge: onRepeatsNudge,
                onPick: onRepeatsPick,
              ),
            ),
            if (round.steps.isNotEmpty)
              _PhaseStackCard(
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  proxyDecorator: _stackProxyDecorator,
                  itemCount: round.steps.length,
                  onReorderStart: (_) => onReorderDragStart(),
                  onReorderEnd: (_) => onReorderDragEnd(),
                  onReorderItem: onReorderPhases,
                  itemBuilder: (context, index) {
                    final step = round.steps[index];
                    return _StepTile(
                      key: ValueKey('${round.id}-step-$index-${step.type.name}'),
                      index: index,
                      step: step,
                      showDividerBelow: index < round.steps.length - 1,
                      onType: () => onPhaseType(index),
                      onDuration: () => onPhaseDuration(index),
                      onDelete: () => onDeletePhase(index),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 4, 0),
              child: _PhaseAddControl(onAdd: onAddPhase),
            ),
            if (round.steps.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 4, 0),
                child: Text(
                  'Add at least one phase to this round.',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Width of two digits at the same type size as phase seconds.
double _roundsTwoDigitWidth(Color color) {
  final painter = TextPainter(
    text: TextSpan(
      text: '00',
      style: AppTheme.header.copyWith(fontSize: 16, color: color),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  return painter.width;
}

/// Compact rounds control: − / + for nudges; tap the value for a scroll wheel.
class _RoundsStepper extends StatelessWidget {
  const _RoundsStepper({
    required this.label,
    required this.value,
    required this.onNudge,
    required this.onPick,
  });

  final String label;
  final int value;
  final ValueChanged<int> onNudge;
  final VoidCallback onPick;

  Widget _stepper({
    required TimeItColors colors,
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: enabled ? onPressed : null,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: colors.fg,
        disabledForegroundColor: colors.mute.withValues(alpha: 0.35),
        padding: const EdgeInsets.all(8),
      ).copyWith(
        overlayColor: AppTheme.pressOverlay(
          pressed: colors.accent.withValues(alpha: 0.20),
          hovered: colors.accent.withValues(alpha: 0.10),
        ),
      ),
      icon: Icon(icon, size: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Row(
          children: [
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: colors.fg,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: fieldFill,
                borderRadius: AppTheme.corners,
                border: Border.all(color: colors.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stepper(
                    colors: colors,
                    icon: Icons.remove,
                    tooltip: 'Decrease',
                    enabled: value > 1,
                    onPressed: () => onNudge(value - 1),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPick,
                      borderRadius: AppTheme.corners,
                      overlayColor: AppTheme.pressOverlay(
                        pressed: colors.accent.withValues(alpha: 0.20),
                        hovered: colors.accent.withValues(alpha: 0.10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        // Match phase-seconds type size (16); fixed 2-digit
                        // width so 9 → 10 does not resize the stepper.
                        child: SizedBox(
                          width: _roundsTwoDigitWidth(colors.fg),
                          child: Text(
                            '$value',
                            textAlign: TextAlign.center,
                            style: AppTheme.header.copyWith(
                              fontSize: 16,
                              color: colors.fg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _stepper(
                    colors: colors,
                    icon: Icons.add,
                    tooltip: 'Increase',
                    enabled: value < 99,
                    onPressed: () => onNudge(value + 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Short wheel sheet for picking 1–99 — no soft keyboard required.
class _RoundsWheelSheet extends StatefulWidget {
  const _RoundsWheelSheet({required this.initial});

  final int initial;

  @override
  State<_RoundsWheelSheet> createState() => _RoundsWheelSheetState();
}

class _RoundsWheelSheetState extends State<_RoundsWheelSheet> {
  static const int _min = 1;
  static const int _max = 99;

  late int _selected;
  late final FixedExtentScrollController _scroll;
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial.clamp(_min, _max);
    _scroll = FixedExtentScrollController(initialItem: _selected - _min);
    _text = TextEditingController(text: '$_selected');
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _setSelected(int value, {bool updateText = true, bool jumpWheel = false}) {
    final next = value.clamp(_min, _max);
    setState(() => _selected = next);
    if (updateText && _text.text != '$next') {
      _text.value = TextEditingValue(
        text: '$next',
        selection: TextSelection.collapsed(offset: '$next'.length),
      );
    }
    if (jumpWheel) {
      _scroll.jumpToItem(next - _min);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;
    final border = OutlineInputBorder(
      borderSide: BorderSide(color: colors.line),
      borderRadius: AppTheme.corners,
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rounds',
              style: AppTheme.header.copyWith(fontSize: 20, color: colors.fg),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: ListWheelScrollView.useDelegate(
                controller: _scroll,
                itemExtent: 40,
                perspective: 0.003,
                diameterRatio: 1.4,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (i) {
                  _setSelected(i + _min);
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: _max - _min + 1,
                  builder: (context, index) {
                    final n = index + _min;
                    final selected = n == _selected;
                    return Center(
                      child: Text(
                        '$n',
                        style: AppTheme.header.copyWith(
                          fontSize: selected ? 28 : 20,
                          color: selected ? colors.fg : colors.mute,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Same keyboard path as Name — default text IME, digits only.
            TextField(
              controller: _text,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (raw) {
                final parsed = int.tryParse(raw);
                if (parsed == null) return;
                _setSelected(parsed, updateText: false, jumpWheel: true);
              },
              onSubmitted: (_) => Navigator.pop(context, _selected),
              decoration: InputDecoration(
                labelText: 'Or type rounds',
                filled: true,
                fillColor: fieldFill,
                border: border,
                enabledBorder: border,
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.accent, width: 1.5),
                  borderRadius: AppTheme.corners,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _selected),
                  child: const Text('Set'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Add-phase row: label + compact text chips (no dots / plus).
class _PhaseAddControl extends StatelessWidget {
  const _PhaseAddControl({required this.onAdd});

  final void Function(PhaseType type) onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;
    return Row(
      children: [
        Text(
          'Add phase',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: colors.fg,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        for (var i = 0; i < PhaseType.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          _PhaseTextChip(
            type: PhaseType.values[i],
            fill: fieldFill,
            onPressed: () => onAdd(PhaseType.values[i]),
          ),
        ],
      ],
    );
  }
}

/// Label-only phase chip — phase color on the border for the cue.
class _PhaseTextChip extends StatelessWidget {
  const _PhaseTextChip({
    required this.type,
    required this.fill,
    required this.onPressed,
  });

  final PhaseType type;
  final Color fill;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final phase = PhaseColors.of(type);
    return Material(
      color: fill,
      shape: AppTheme.shape(side: BorderSide(color: phase)),
      child: InkWell(
        onTap: onPressed,
        customBorder: AppTheme.shape(),
        child: SizedBox(
          height: 8 + 20 + 8,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                type.label,
                softWrap: false,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  height: 1.2,
                  color: colors.fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact times control for a round card (no outer Card).
class _InlineTimesStepper extends StatelessWidget {
  const _InlineTimesStepper({
    required this.value,
    required this.onNudge,
    required this.onPick,
  });

  final int value;
  final ValueChanged<int> onNudge;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;
    return Row(
      children: [
        Expanded(
          child: Text(
            'Times',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: colors.fg,
              fontSize: 14,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: fieldFill,
            borderRadius: AppTheme.corners,
            border: Border.all(color: colors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: value > 1 ? () => onNudge(value - 1) : null,
                tooltip: 'Decrease',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  foregroundColor: colors.fg,
                  disabledForegroundColor: colors.mute.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(8),
                ).copyWith(
                  overlayColor: AppTheme.pressOverlay(
                    pressed: colors.accent.withValues(alpha: 0.20),
                    hovered: colors.accent.withValues(alpha: 0.10),
                  ),
                ),
                icon: const Icon(Icons.remove, size: 20),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onPick,
                  borderRadius: AppTheme.corners,
                  child: SizedBox(
                    width: _roundsTwoDigitWidth(colors.fg),
                    child: Text(
                      '$value',
                      textAlign: TextAlign.center,
                      style: AppTheme.header.copyWith(
                        fontSize: 16,
                        color: colors.fg,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: value < 99 ? () => onNudge(value + 1) : null,
                tooltip: 'Increase',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  foregroundColor: colors.fg,
                  disabledForegroundColor: colors.mute.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(8),
                ).copyWith(
                  overlayColor: AppTheme.pressOverlay(
                    pressed: colors.accent.withValues(alpha: 0.20),
                    hovered: colors.accent.withValues(alpha: 0.10),
                  ),
                ),
                icon: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SheetPhaseOption extends StatelessWidget {
  const _SheetPhaseOption({required this.type, required this.onTap});

  final PhaseType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.corners,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: PhaseColors.of(type),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                type.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dragging proxy: soft alpha shadow (no opaque underlay).
Widget _dragProxyDecorator(
  Widget child,
  int index,
  Animation<double> animation, {
  required double radius,
}) {
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return Material(
        type: MaterialType.transparency,
        elevation: 0,
        shadowColor: Colors.transparent,
        color: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35 * t),
                blurRadius: 18 * t,
                spreadRadius: 0,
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

Widget _stackProxyDecorator(
  Widget child,
  int index,
  Animation<double> animation,
) {
  return _dragProxyDecorator(child, index, animation, radius: AppTheme.corner);
}

Widget _roundProxyDecorator(
  Widget child,
  int index,
  Animation<double> animation,
) {
  return _dragProxyDecorator(child, index, animation, radius: AppTheme.corner);
}

/// Shared outline for a phase stack (simple editor or one advanced round).
class _PhaseStackCard extends StatelessWidget {
  const _PhaseStackCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Material(
      color: colors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: AppTheme.shape(side: BorderSide(color: colors.line)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    super.key,
    required this.index,
    required this.step,
    required this.showDividerBelow,
    required this.onType,
    required this.onDuration,
    required this.onDelete,
  });

  final int index;
  final IntervalStep step;
  final bool showDividerBelow;
  final VoidCallback onType;
  final VoidCallback onDuration;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Material(
      color: colors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    child: Icon(Icons.drag_handle, color: colors.mute),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onType,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: PhaseColors.of(step.type),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            step.type.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onDuration,
                  child: Text(
                    formatSeconds(step.seconds),
                    style: AppTheme.header.copyWith(fontSize: 16),
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (showDividerBelow)
            Divider(
              height: 1,
              thickness: 1,
              color: colors.line,
            ),
        ],
      ),
    );
  }
}

/// Minutes (0–99) + seconds (0–60) wheels for phase duration — simple & advanced.
class _DurationWheelSheet extends StatefulWidget {
  const _DurationWheelSheet({
    required this.title,
    required this.initialSeconds,
  });

  static const int maxMinutes = 99;
  static const int maxSeconds = 60;

  final String title;
  final int initialSeconds;

  @override
  State<_DurationWheelSheet> createState() => _DurationWheelSheetState();
}

class _DurationWheelSheetState extends State<_DurationWheelSheet> {
  late int _minutes;
  late int _seconds;
  late final FixedExtentScrollController _minScroll;
  late final FixedExtentScrollController _secScroll;
  late final TextEditingController _text;

  int get _maxTotal =>
      _DurationWheelSheet.maxMinutes * 60 + _DurationWheelSheet.maxSeconds;

  @override
  void initState() {
    super.initState();
    final total = widget.initialSeconds.clamp(0, _maxTotal);
    _minutes = (total ~/ 60).clamp(0, _DurationWheelSheet.maxMinutes);
    _seconds = (total - _minutes * 60).clamp(0, _DurationWheelSheet.maxSeconds);
    _minScroll = FixedExtentScrollController(initialItem: _minutes);
    _secScroll = FixedExtentScrollController(initialItem: _seconds);
    _text = TextEditingController(text: '$total');
  }

  @override
  void dispose() {
    _minScroll.dispose();
    _secScroll.dispose();
    _text.dispose();
    super.dispose();
  }

  int get _totalSeconds => _minutes * 60 + _seconds;

  void _syncTextFromWheels() {
    final t = '$_totalSeconds';
    if (_text.text != t) {
      _text.value = TextEditingValue(
        text: t,
        selection: TextSelection.collapsed(offset: t.length),
      );
    }
  }

  void _applyTotalSeconds(int total, {bool updateText = true}) {
    final clamped = total.clamp(0, _maxTotal);
    final minutes =
        (clamped ~/ 60).clamp(0, _DurationWheelSheet.maxMinutes);
    final seconds =
        (clamped - minutes * 60).clamp(0, _DurationWheelSheet.maxSeconds);
    setState(() {
      _minutes = minutes;
      _seconds = seconds;
    });
    _minScroll.jumpToItem(_minutes);
    _secScroll.jumpToItem(_seconds);
    if (updateText) {
      final t = '$clamped';
      if (_text.text != t) {
        _text.value = TextEditingValue(
          text: t,
          selection: TextSelection.collapsed(offset: t.length),
        );
      }
    }
  }

  Widget _wheel({
    required TimeItColors colors,
    required FixedExtentScrollController controller,
    required int count,
    required int selected,
    required ValueChanged<int> onChanged,
    required String unit,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            unit,
            style: TextStyle(
              color: colors.mute,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 160,
            child: ListWheelScrollView.useDelegate(
              controller: controller,
              itemExtent: 40,
              perspective: 0.003,
              diameterRatio: 1.4,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: count,
                builder: (context, index) {
                  final selectedItem = index == selected;
                  return Center(
                    child: Text(
                      '$index',
                      style: AppTheme.header.copyWith(
                        fontSize: selectedItem ? 28 : 20,
                        color: selectedItem ? colors.fg : colors.mute,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;
    final border = OutlineInputBorder(
      borderSide: BorderSide(color: colors.line),
      borderRadius: AppTheme.corners,
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: AppTheme.header.copyWith(fontSize: 20, color: colors.fg),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _wheel(
                  colors: colors,
                  controller: _minScroll,
                  count: _DurationWheelSheet.maxMinutes + 1,
                  selected: _minutes,
                  onChanged: (i) {
                    setState(() => _minutes = i);
                    _syncTextFromWheels();
                  },
                  unit: 'min',
                ),
                _wheel(
                  colors: colors,
                  controller: _secScroll,
                  count: _DurationWheelSheet.maxSeconds + 1,
                  selected: _seconds,
                  onChanged: (i) {
                    setState(() => _seconds = i);
                    _syncTextFromWheels();
                  },
                  unit: 'sec',
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Same keyboard path as Name — default text IME, digits only.
            TextField(
              controller: _text,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (raw) {
                final parsed = int.tryParse(raw);
                if (parsed == null) return;
                _applyTotalSeconds(parsed, updateText: false);
              },
              onSubmitted: (_) => Navigator.pop(context, _totalSeconds),
              decoration: InputDecoration(
                labelText: 'Or type total seconds',
                filled: true,
                fillColor: fieldFill,
                border: border,
                enabledBorder: border,
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.accent, width: 1.5),
                  borderRadius: AppTheme.corners,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _totalSeconds),
                  child: const Text('Set'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
