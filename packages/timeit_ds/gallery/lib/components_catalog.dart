import 'package:flutter/material.dart';
import 'package:timeit_ds/timeit_ds.dart';

import 'gallery_appearance.dart';

class _ComponentEntry {
  const _ComponentEntry({
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

/// Index of individual TimeIt DS components (not full screen compositions).
final _componentEntries = <_ComponentEntry>[
  _ComponentEntry(
    title: 'App Bar',
    subtitle: 'Screen title chrome',
    builder: (_) => const _AppBarSpecimen(),
  ),
  _ComponentEntry(
    title: 'Bottom Sheet',
    subtitle: 'New timer choices + round rename',
    builder: (_) => const _BottomSheetSpecimen(),
  ),
  _ComponentEntry(
    title: 'Button',
    subtitle: 'Filled, outlined, text',
    builder: (_) => const _ButtonSpecimen(),
  ),
  _ComponentEntry(
    title: 'Button / On Chrome',
    subtitle: 'Run-screen controls on phase fill',
    builder: (_) => const _OnChromeButtonSpecimen(),
  ),
  _ComponentEntry(
    title: 'Card',
    subtitle: 'Surface container',
    builder: (_) => const _CardSpecimen(),
  ),
  _ComponentEntry(
    title: 'Dialog',
    subtitle: 'Confirm / cancel modal',
    builder: (_) => const _DialogSpecimen(),
  ),
  _ComponentEntry(
    title: 'Dropdown',
    subtitle: 'Title, subtitle, value row',
    builder: (_) => const _DropdownSpecimen(),
  ),
  _ComponentEntry(
    title: 'Empty State',
    subtitle: 'Home empty — mark, copy, CTAs',
    builder: (_) => const _EmptyStateSpecimen(),
  ),
  _ComponentEntry(
    title: 'FAB / Extended',
    subtitle: 'New timer floating action',
    builder: (_) => const _FabSpecimen(),
  ),
  _ComponentEntry(
    title: 'Icon Button',
    subtitle: 'App-bar icon action',
    builder: (_) => const _IconButtonSpecimen(),
  ),
  _ComponentEntry(
    title: 'List Row',
    subtitle: 'Settings toggles (Sound + Timers)',
    builder: (_) => const _ListRowSpecimen(),
  ),
  _ComponentEntry(
    title: 'Phase Band',
    subtitle: 'Standby / Work / Rest identity',
    builder: (_) => const _PhaseBandSpecimen(),
  ),
  _ComponentEntry(
    title: 'Phase Chip',
    subtitle: 'Add-phase chip',
    builder: (_) => const _PhaseChipSpecimen(),
  ),
  _ComponentEntry(
    title: 'Phase Row',
    subtitle: 'Editor phase list row',
    builder: (_) => const _PhaseRowSpecimen(),
  ),
  _ComponentEntry(
    title: 'Progress',
    subtitle: 'Linear, circular, run on-chrome bar',
    builder: (_) => const _ProgressSpecimen(),
  ),
  _ComponentEntry(
    title: 'Segmented',
    subtitle: 'Light / Dark — smooth slide (drives gallery theme)',
    builder: (_) => const _SegmentedSpecimen(),
  ),
  _ComponentEntry(
    title: 'Sheet Option',
    subtitle: 'Bottom-sheet choice row',
    builder: (_) => const _SheetOptionSpecimen(),
  ),
  _ComponentEntry(
    title: 'Slider',
    subtitle: 'Integer preference + Hepta value',
    builder: (_) => const _SliderSpecimen(),
  ),
  _ComponentEntry(
    title: 'Snackbar',
    subtitle: 'Transient bottom message',
    builder: (_) => const _SnackbarSpecimen(),
  ),
  _ComponentEntry(
    title: 'Stepper',
    subtitle: 'Rounds (card) + Times (inline)',
    builder: (_) => const _StepperSpecimen(),
  ),
  _ComponentEntry(
    title: 'Switch',
    subtitle: 'On / Off preference',
    builder: (_) => const _SwitchSpecimen(),
  ),
  _ComponentEntry(
    title: 'Text Field',
    subtitle: 'Labeled editor field',
    builder: (_) => const _TextFieldSpecimen(),
  ),
  _ComponentEntry(
    title: 'Text Link',
    subtitle: 'Accent text action',
    builder: (_) => const _TextLinkSpecimen(),
  ),
  _ComponentEntry(
    title: 'Timer Digits',
    subtitle: 'Hepta countdown',
    builder: (_) => const _TimerDigitsSpecimen(),
  ),
];

/// Lists every coded component; tap opens a focused specimen.
class ComponentsCatalogPage extends StatelessWidget {
  const ComponentsCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);

    return Scaffold(
      appBar: const TimeItAppBar(title: 'Components'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          TimeItSpace.insetScreen,
          TimeItSpace.gapDefault,
          TimeItSpace.insetScreen,
          TimeItSpace.gapSection,
        ),
        itemCount: _componentEntries.length,
        separatorBuilder: (_, _) =>
            const SizedBox(height: TimeItSpace.s2 + 2),
        itemBuilder: (context, i) {
          final e = _componentEntries[i];
          return TimeItCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: e.builder),
            ),
            padding: const EdgeInsets.fromLTRB(
              TimeItSize.cardPadding,
              TimeItSize.sheetOptionPaddingY,
              TimeItSpace.gapDefault,
              TimeItSize.sheetOptionPaddingY,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.title, style: TimeItTypography.title),
                      const SizedBox(height: TimeItSpace.gapTight),
                      Text(
                        e.subtitle,
                        style: TimeItTypography.subtitle
                            .copyWith(color: colors.mute),
                      ),
                    ],
                  ),
                ),
                Icon(
                  TimeItIcons.chevronRight,
                  size: TimeItSize.icon,
                  color: colors.mute,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget _specimenScaffold({
  required String title,
  required List<Widget> children,
}) {
  return Scaffold(
    appBar: TimeItAppBar(title: title),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(
        TimeItSpace.insetScreen,
        TimeItSpace.gapDefault,
        TimeItSpace.insetScreen,
        TimeItSpace.gapSection,
      ),
      children: children,
    ),
  );
}

Widget _sectionLabel(String label, Color mute) {
  return Padding(
    padding: const EdgeInsets.only(
      top: TimeItSpace.s3,
      bottom: TimeItSpace.gapTight,
    ),
    child: Text(
      label,
      style: TimeItTypography.subtitle.copyWith(color: mute),
    ),
  );
}

class _AppBarSpecimen extends StatelessWidget {
  const _AppBarSpecimen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TimeItAppBar(
        title: 'Timers',
        actions: [
          TimeItIconButton(
            tooltip: 'Settings',
            onPressed: () {},
            icon: TimeItIcons.settings,
          ),
        ],
      ),
      body: const Center(
        child: Text('TimeItAppBar', style: TimeItTypography.title),
      ),
    );
  }
}

class _BottomSheetSpecimen extends StatelessWidget {
  const _BottomSheetSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Bottom Sheet',
      children: [
        _sectionLabel('New timer', mute),
        TimeItButton(
          label: 'Show new-timer sheet',
          onPressed: () {
            TimeItBottomSheet.show(
              context: context,
              title: 'New timer',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TimeItSheetOption(
                    title: 'Simple timer',
                    subtitle: 'Standby, work, rest phases and rounds',
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: TimeItSpace.gapDefault),
                  TimeItSheetOption(
                    title: 'Advanced timer',
                    subtitle: 'Rounds with their own phase stacks',
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          },
        ),
        _sectionLabel('Round rename', mute),
        TimeItButton(
          label: 'Show rename sheet',
          variant: TimeItButtonVariant.outlined,
          onPressed: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (sheetContext) {
                final colors =
                    TimeItColorSemantic.of(Theme.of(sheetContext).brightness);
                final inset = MediaQuery.viewInsetsOf(sheetContext).bottom;
                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + inset),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Round name',
                          style: TimeItTypography.header.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 12),
                        const TimeItTextField(
                          label: 'Name',
                          hintText: 'Round 1',
                          autofocus: true,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Leave blank to use “Round 1”.',
                          style: TimeItTypography.subtitle
                              .copyWith(color: colors.mute),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TimeItButton(
                                label: 'Cancel',
                                variant: TimeItButtonVariant.outlined,
                                onPressed: () =>
                                    Navigator.pop(sheetContext),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TimeItButton(
                                label: 'Save',
                                onPressed: () => Navigator.pop(sheetContext),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ButtonSpecimen extends StatelessWidget {
  const _ButtonSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Button',
      children: [
        _sectionLabel('Filled', mute),
        TimeItButton(label: 'Start workout', onPressed: () {}),
        _sectionLabel('Outlined', mute),
        TimeItButton(
          label: 'Cancel',
          variant: TimeItButtonVariant.outlined,
          onPressed: () {},
        ),
        _sectionLabel('Text', mute),
        TimeItButton(
          label: 'User guide',
          variant: TimeItButtonVariant.text,
          onPressed: () {},
        ),
        _sectionLabel('Disabled', mute),
        const TimeItButton(label: 'Unavailable', onPressed: null),
      ],
    );
  }
}

class _OnChromeButtonSpecimen extends StatelessWidget {
  const _OnChromeButtonSpecimen();

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final fill = colors.phaseWork;
    final onChrome = TimeItColorSemantic.onChrome;

    return Scaffold(
      appBar: const TimeItAppBar(title: 'On Chrome'),
      body: ColoredBox(
        color: fill,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(TimeItSpace.insetScreen),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TimeItOnChromeButton(
                        label: 'Reset',
                        onChrome: onChrome,
                        variant: TimeItOnChromeButtonVariant.outlined,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: TimeItSpace.gapDefault),
                    Expanded(
                      flex: 2,
                      child: TimeItOnChromeButton(
                        label: 'Pause',
                        onChrome: onChrome,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: TimeItSpace.gapDefault),
                    Expanded(
                      child: TimeItOnChromeButton(
                        label: 'Skip',
                        onChrome: onChrome,
                        variant: TimeItOnChromeButtonVariant.outlined,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardSpecimen extends StatelessWidget {
  const _CardSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Card',
      children: [
        TimeItCard(
          onTap: () {},
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HIIT 40/20', style: TimeItTypography.title),
              const SizedBox(height: TimeItSpace.gapTight),
              Text(
                '8 rounds · Simple',
                style: TimeItTypography.subtitle.copyWith(color: mute),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialogSpecimen extends StatelessWidget {
  const _DialogSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Dialog',
      children: [
        TimeItButton(
          label: 'Show dialog',
          onPressed: () {
            TimeItDialog.show(
              context: context,
              title: 'Delete timer?',
              body: 'Remove “HIIT 40/20”?',
              confirmLabel: 'Delete',
            );
          },
        ),
      ],
    );
  }
}

class _DropdownSpecimen extends StatefulWidget {
  const _DropdownSpecimen();

  @override
  State<_DropdownSpecimen> createState() => _DropdownSpecimenState();
}

class _DropdownSpecimenState extends State<_DropdownSpecimen> {
  String _tone = 'Beep';

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Dropdown',
      children: [
        TimeItDropdown<String>(
          title: 'Start sound',
          subtitle: 'Short soft “do” at the start of each phase',
          value: _tone,
          items: const ['Beep', 'Chime', 'Silent'],
          onChanged: (v) => setState(() => _tone = v),
        ),
      ],
    );
  }
}

class _EmptyStateSpecimen extends StatelessWidget {
  const _EmptyStateSpecimen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TimeItAppBar(
        titleWidget: TimeItBrand.appBarTitle(),
      ),
      body: TimeItEmptyState(
        title: 'Your next routine starts here.',
        body:
            'Create a timer. Simple work/rest rounds, or advanced rounds each with their own phase stack.',
        primaryLabel: 'Create timer',
        onPrimary: () {},
        secondaryLabel: 'Create advanced timer',
        onSecondary: () {},
      ),
    );
  }
}

class _FabSpecimen extends StatelessWidget {
  const _FabSpecimen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TimeItAppBar(title: 'FAB / Extended'),
      floatingActionButton: TimeItFabExtended(
        label: 'New timer',
        onPressed: () {},
      ),
      body: const Center(
        child: Text('TimeItFabExtended', style: TimeItTypography.title),
      ),
    );
  }
}

class _IconButtonSpecimen extends StatelessWidget {
  const _IconButtonSpecimen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TimeItAppBar(
        title: 'Icon Button',
        actions: [
          TimeItIconButton(
            tooltip: 'Settings',
            onPressed: () {},
            icon: TimeItIcons.settings,
          ),
        ],
      ),
      body: Center(
        child: TimeItIconButton(
          tooltip: 'More',
          onPressed: () {},
          icon: TimeItIcons.moreHoriz,
        ),
      ),
    );
  }
}

class _ListRowSpecimen extends StatefulWidget {
  const _ListRowSpecimen();

  @override
  State<_ListRowSpecimen> createState() => _ListRowSpecimenState();
}

class _ListRowSpecimenState extends State<_ListRowSpecimen> {
  bool _sounds = true;
  bool _keepScreenOn = false;
  bool _skipLastRest = true;

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'List Row',
      children: [
        _sectionLabel('Sound', mute),
        TimeItListRow(
          title: 'Alert sounds',
          subtitle: 'Start beeps, end beeps, confirm, and workout complete',
          trailing: TimeItSwitch(
            value: _sounds,
            onChanged: (v) => setState(() => _sounds = v),
          ),
          onTap: () => setState(() => _sounds = !_sounds),
        ),
        _sectionLabel('Timers', mute),
        TimeItListRow(
          title: 'Keep screen on',
          subtitle:
              'While a workout is running or paused, don’t let the phone sleep',
          trailing: TimeItSwitch(
            value: _keepScreenOn,
            onChanged: (v) => setState(() => _keepScreenOn = v),
          ),
          onTap: () => setState(() => _keepScreenOn = !_keepScreenOn),
        ),
        TimeItListRow(
          title: 'Skip last rest',
          subtitle:
              'End the workout after the last work — omit a trailing rest',
          trailing: TimeItSwitch(
            value: _skipLastRest,
            onChanged: (v) => setState(() => _skipLastRest = v),
          ),
          onTap: () => setState(() => _skipLastRest = !_skipLastRest),
        ),
      ],
    );
  }
}

class _PhaseBandSpecimen extends StatelessWidget {
  const _PhaseBandSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Phase Band',
      children: [
        for (final phase in TimeItPhase.values) ...[
          _sectionLabel(phase.label, mute),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: TimeItPhaseBand(
              phase: phase,
              timeText: '00:28',
            ),
          ),
          const SizedBox(height: TimeItSpace.gapDefault),
        ],
      ],
    );
  }
}

class _PhaseChipSpecimen extends StatelessWidget {
  const _PhaseChipSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Phase Chip',
      children: [
        Wrap(
          spacing: TimeItSpace.gapDefault,
          runSpacing: TimeItSpace.gapDefault,
          children: [
            for (final phase in TimeItPhase.values)
              TimeItPhaseChip(phase: phase, onPressed: () {}),
            TimeItPhaseChip(
              phase: TimeItPhase.work,
              label: 'Phase',
              active: false,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }
}

class _PhaseRowSpecimen extends StatelessWidget {
  const _PhaseRowSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Phase Row',
      children: [
        TimeItCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              TimeItPhaseRow(
                phase: TimeItPhase.standby,
                durationLabel: '10s',
                dragIndex: 0,
                showDividerBelow: true,
                onPhaseTap: () {},
                onDurationTap: () {},
                onDelete: () {},
              ),
              TimeItPhaseRow(
                phase: TimeItPhase.work,
                durationLabel: '40s',
                dragIndex: 1,
                showDividerBelow: true,
                onPhaseTap: () {},
                onDurationTap: () {},
                onDelete: () {},
              ),
              TimeItPhaseRow(
                phase: TimeItPhase.rest,
                durationLabel: '20s',
                dragIndex: 2,
                onPhaseTap: () {},
                onDurationTap: () {},
                onDelete: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressSpecimen extends StatelessWidget {
  const _ProgressSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    final work = TimeItColorSemantic.of(Theme.of(context).brightness).phaseWork;
    return _specimenScaffold(
      title: 'Progress',
      children: [
        _sectionLabel('Linear (determinate)', mute),
        const TimeItProgress(
          type: TimeItProgressType.linear,
          value: 0.35,
        ),
        const SizedBox(height: TimeItSpace.gapDefault),
        _sectionLabel('Circular (indeterminate — Home loading)', mute),
        const Center(
          child: TimeItProgress(type: TimeItProgressType.circular),
        ),
        const SizedBox(height: TimeItSpace.gapDefault),
        _sectionLabel('Circular (determinate)', mute),
        const Center(
          child: TimeItProgress(
            type: TimeItProgressType.circular,
            value: 0.35,
          ),
        ),
        const SizedBox(height: TimeItSpace.gapDefault),
        _sectionLabel('On chrome (run phase bar)', mute),
        ColoredBox(
          color: work,
          child: const Padding(
            padding: EdgeInsets.all(TimeItSpace.insetMd),
            child: TimeItProgress(
              type: TimeItProgressType.linear,
              value: 0.45,
              onChrome: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedSpecimen extends StatelessWidget {
  const _SegmentedSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: galleryAppearance,
      builder: (context, mode, _) {
        return _specimenScaffold(
          title: 'Segmented',
          children: [
            Text(
              'Same motion as Settings: accent slides and labels track the pill. '
              'Theme updates with the selection (no mid-slide brightness flip).',
              style: TimeItTypography.subtitle.copyWith(color: mute),
            ),
            const SizedBox(height: TimeItSpace.insetSm),
            TimeItSegmented<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(TimeItIcons.lightMode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(TimeItIcons.darkMode),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (next) {
                if (next.isNotEmpty) {
                  galleryAppearance.value = next.first;
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class _SheetOptionSpecimen extends StatelessWidget {
  const _SheetOptionSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Sheet Option',
      children: [
        TimeItSheetOption(
          title: 'Simple timer',
          subtitle: 'Standby, work, rest phases and rounds',
          onTap: () {},
        ),
        const SizedBox(height: TimeItSpace.gapDefault),
        TimeItSheetOption(
          title: 'Advanced timer',
          subtitle: 'Rounds with their own phase stacks',
          onTap: () {},
        ),
      ],
    );
  }
}

class _SliderSpecimen extends StatefulWidget {
  const _SliderSpecimen();

  @override
  State<_SliderSpecimen> createState() => _SliderSpecimenState();
}

class _SliderSpecimenState extends State<_SliderSpecimen> {
  double _value = 3;

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Slider',
      children: [
        TimeItSlider(
          title: 'Start beeps',
          subtitle: 'Count before phase begins',
          value: _value,
          min: 0,
          max: 5,
          onChanged: (v) => setState(() => _value = v),
        ),
      ],
    );
  }
}

class _SnackbarSpecimen extends StatelessWidget {
  const _SnackbarSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Snackbar',
      children: [
        TimeItButton(
          label: 'Show snackbar',
          onPressed: () {
            TimeItSnackbar.show(
              context: context,
              message: 'Add at least one phase.',
            );
          },
        ),
      ],
    );
  }
}

class _StepperSpecimen extends StatefulWidget {
  const _StepperSpecimen();

  @override
  State<_StepperSpecimen> createState() => _StepperSpecimenState();
}

class _StepperSpecimenState extends State<_StepperSpecimen> {
  int _rounds = 8;
  int _times = 3;

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Stepper',
      children: [
        _sectionLabel('Card — Simple editor Rounds', mute),
        TimeItStepper(
          label: 'Rounds',
          value: _rounds,
          onNudge: (v) => setState(() => _rounds = v),
          onPick: () {},
        ),
        const SizedBox(height: TimeItSpace.gapDefault),
        _sectionLabel('Inline — Advanced round Times', mute),
        TimeItCard(
          child: TimeItStepper(
            layout: TimeItStepperLayout.inline,
            label: 'Times',
            value: _times,
            onNudge: (v) => setState(() => _times = v),
            onPick: () {},
          ),
        ),
      ],
    );
  }
}

class _SwitchSpecimen extends StatefulWidget {
  const _SwitchSpecimen();

  @override
  State<_SwitchSpecimen> createState() => _SwitchSpecimenState();
}

class _SwitchSpecimenState extends State<_SwitchSpecimen> {
  bool _on = true;

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Switch',
      children: [
        Row(
          children: [
            Text('Alert sounds', style: TimeItTypography.title),
            const Spacer(),
            TimeItSwitch(
              value: _on,
              onChanged: (v) => setState(() => _on = v),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextFieldSpecimen extends StatefulWidget {
  const _TextFieldSpecimen();

  @override
  State<_TextFieldSpecimen> createState() => _TextFieldSpecimenState();
}

class _TextFieldSpecimenState extends State<_TextFieldSpecimen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: 'HIIT 40/20');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Text Field',
      children: [
        TimeItTextField(
          controller: _controller,
          label: 'Name',
        ),
      ],
    );
  }
}

class _TextLinkSpecimen extends StatelessWidget {
  const _TextLinkSpecimen();

  @override
  Widget build(BuildContext context) {
    return _specimenScaffold(
      title: 'Text Link',
      children: [
        TimeItTextLink(
          label: 'User guide',
          onPressed: () {},
        ),
      ],
    );
  }
}

class _TimerDigitsSpecimen extends StatelessWidget {
  const _TimerDigitsSpecimen();

  @override
  Widget build(BuildContext context) {
    final mute = TimeItColorSemantic.of(Theme.of(context).brightness).mute;
    return _specimenScaffold(
      title: 'Timer Digits',
      children: [
        _sectionLabel('On surface', mute),
        const Center(child: TimeItTimerDigits(text: '12:34')),
        _sectionLabel('On chrome', mute),
        ColoredBox(
          color: TimeItColorSemantic.of(Theme.of(context).brightness).phaseWork,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: TimeItSpace.s7),
            child: Center(
              child: TimeItTimerDigits(
                text: '00:28',
                color: TimeItColorSemantic.onChrome,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
