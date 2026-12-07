import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timeit_ds/timeit_ds.dart';

import 'components_catalog.dart';
import 'gallery_appearance.dart';

void main() => runApp(const TimeItDsGalleryApp());

class TimeItDsGalleryApp extends StatelessWidget {
  const TimeItDsGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: galleryAppearance,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'TimeIt DS Gallery',
          debugShowCheckedModeBanner: false,
          theme: TimeItTheme.light(),
          darkTheme: TimeItTheme.dark(),
          themeMode: mode,
          // Instant swap — see app main.dart (ThemeData.lerp brightness flip).
          themeAnimationDuration: Duration.zero,
          home: const GalleryHome(),
        );
      },
    );
  }
}

class _Entry {
  const _Entry({
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

/// Gallery entries mirror shipped screens — foundations show only via components.
final _entries = <_Entry>[
  _Entry(
    title: 'Home — empty',
    subtitle: 'Brand mark, empty copy, dual CTAs',
    builder: (_) => const _HomeEmptyPage(),
  ),
  _Entry(
    title: 'Home — list + sheet',
    subtitle: 'Timer cards, FAB, new-timer sheet',
    builder: (_) => const _HomeListPage(),
  ),
  _Entry(
    title: 'Run — Work chrome',
    subtitle: 'Digits, progress, Start / Reset / Skip',
    builder: (_) => const _RunChromePage(phase: TimeItPhase.work),
  ),
  _Entry(
    title: 'Run — Rest chrome',
    subtitle: 'Same controls on rest fill',
    builder: (_) => const _RunChromePage(phase: TimeItPhase.rest),
  ),
  _Entry(
    title: 'Settings rows',
    subtitle: 'Sound + Timers (Keep screen on, Skip last rest)',
    builder: (_) => const _SettingsPage(),
  ),
  _Entry(
    title: 'Editor — Advanced round',
    subtitle: 'Phase stack + tap name to rename (sheet)',
    builder: (_) => const _EditorPhasesPage(),
  ),
  _Entry(
    title: 'Dialog + snackbar',
    subtitle: 'Delete confirm and editor toast',
    builder: (_) => const _OverlaysPage(),
  ),
];

class GalleryHome extends StatelessWidget {
  const GalleryHome({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);

    return Scaffold(
      appBar: TimeItAppBar(
        titleWidget: TimeItBrand.appBarTitle(name: 'DS Gallery'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          TimeItSpace.insetScreen,
          TimeItSpace.gapDefault,
          TimeItSpace.insetScreen,
          TimeItSpace.gapSection,
        ),
        children: [
          _sectionHeading('Components', colors.mute),
          const SizedBox(height: TimeItSpace.gapTight),
          _GalleryLinkCard(
            title: 'Components',
            subtitle: 'Individual component specimens',
            colors: colors,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ComponentsCatalogPage(),
              ),
            ),
          ),
          const SizedBox(height: TimeItSpace.gapSection),
          _sectionHeading('Screens', colors.mute),
          const SizedBox(height: TimeItSpace.gapTight),
          for (var i = 0; i < _entries.length; i++) ...[
            if (i > 0) const SizedBox(height: TimeItSpace.s2 + 2),
            _GalleryLinkCard(
              title: _entries[i].title,
              subtitle: _entries[i].subtitle,
              colors: colors,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: _entries[i].builder),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Widget _sectionHeading(String label, Color mute) {
  return Text(
    label,
    style: TimeItTypography.subtitle.copyWith(color: mute),
  );
}

class _GalleryLinkCard extends StatelessWidget {
  const _GalleryLinkCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final TimeItColorSemantic colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TimeItCard(
      onTap: onTap,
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
                Text(title, style: TimeItTypography.title),
                const SizedBox(height: TimeItSpace.gapTight),
                Text(
                  subtitle,
                  style: TimeItTypography.subtitle.copyWith(color: colors.mute),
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
  }
}

// ── Home empty (shipped copy + brand) ───────────────────────────────────────

class _HomeEmptyPage extends StatelessWidget {
  const _HomeEmptyPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TimeItAppBar(
        titleWidget: TimeItBrand.appBarTitle(),
        actions: [
          TimeItIconButton(
            tooltip: 'Settings',
            onPressed: () {},
            icon: TimeItIcons.settings,
          ),
        ],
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

// ── Home list + FAB + new-timer sheet ───────────────────────────────────────

class _HomeListPage extends StatelessWidget {
  const _HomeListPage();

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);

    return Scaffold(
      appBar: TimeItAppBar(
        titleWidget: TimeItBrand.appBarTitle(),
        actions: [
          TimeItIconButton(
            tooltip: 'Settings',
            onPressed: () {},
            icon: TimeItIcons.settings,
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(
          right: TimeItSpace.insetMd,
          bottom: TimeItSpace.s3,
        ),
        child: TimeItFabExtended(
          label: 'New timer',
          onPressed: () {
            TimeItBottomSheet.show(
              context: context,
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
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          TimeItSpace.insetScreen,
          TimeItSpace.gapDefault,
          TimeItSpace.insetScreen,
          100,
        ),
        children: [
          _TimerListCard(
            name: 'Morning intervals',
            summary: 'Simple · 3 phases · 8 rounds · 24:00',
            colors: colors,
          ),
          const SizedBox(height: TimeItSpace.s2 + 2),
          _TimerListCard(
            name: 'Tabata block',
            summary: 'Advanced · 4 rounds · 8 runs · 12:40',
            colors: colors,
          ),
        ],
      ),
    );
  }
}

class _TimerListCard extends StatelessWidget {
  const _TimerListCard({
    required this.name,
    required this.summary,
    required this.colors,
  });

  final String name;
  final String summary;
  final TimeItColorSemantic colors;

  @override
  Widget build(BuildContext context) {
    return TimeItCard(
      onTap: () {},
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
                Text(name, style: TimeItTypography.title),
                const SizedBox(height: TimeItSpace.gapTight),
                Text(
                  summary,
                  style: TimeItTypography.subtitle.copyWith(
                    color: colors.mute,
                  ),
                ),
              ],
            ),
          ),
          TimeItIconButton(
            tooltip: 'Edit',
            onPressed: () {},
            icon: TimeItIcons.edit,
          ),
          TimeItIconButton(
            tooltip: 'Delete',
            onPressed: () {},
            icon: TimeItIcons.delete,
          ),
        ],
      ),
    );
  }
}

// ── Run chrome (matches RunScreen controls + pane) ──────────────────────────

class _RunChromePage extends StatelessWidget {
  const _RunChromePage({required this.phase});

  final TimeItPhase phase;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final bg = phase.color(colors);
    final onBg = TimeItColorSemantic.onChrome;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              TimeItSpace.insetSm,
              TimeItSpace.gapDefault,
              TimeItSpace.insetSm,
              TimeItSpace.insetSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _RunTimerPane(
                    title: 'Morning intervals',
                    phaseLabel: phase.label.toUpperCase(),
                    digits: phase == TimeItPhase.work ? '0:42' : '0:15',
                    progress: phase == TimeItPhase.work ? 0.55 : 0.3,
                    stepSummary: 'Step 2 of 24 · 18:20 left',
                    onBg: onBg,
                  ),
                ),
                const SizedBox(height: TimeItSpace.insetSm),
                _RunUpNext(onBg: onBg),
                const SizedBox(height: TimeItSpace.insetSm),
                _RunControls(onBg: onBg, horizontal: landscape),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RunTimerPane extends StatelessWidget {
  const _RunTimerPane({
    required this.title,
    required this.phaseLabel,
    required this.digits,
    required this.progress,
    required this.stepSummary,
    required this.onBg,
  });

  final String title;
  final String phaseLabel;
  final String digits;
  final double progress;
  final String stepSummary;
  final Color onBg;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TimeItIconButton(
              onPressed: () => Navigator.pop(context),
              icon: TimeItIcons.close,
              color: onBg,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TimeItTypography.body.copyWith(
                  color: onBg.withValues(alpha: 0.9),
                  height: null,
                ),
              ),
            ),
            const SizedBox(width: TimeItSpace.s10),
          ],
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final digitSize =
                  (constraints.maxWidth / 3.8).clamp(40.0, 96.0).toDouble();
              final tight = constraints.maxHeight < 220;
              final gap = tight ? TimeItSpace.s1 + 2 : TimeItSpace.insetSm;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TimeItSpace.gapDefault,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth - TimeItSpace.insetMd,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          phaseLabel,
                          style: (tight
                                  ? TimeItTypography.phaseLabelTight
                                  : TimeItTypography.phaseLabel)
                              .copyWith(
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
                        SizedBox(
                          height: tight
                              ? TimeItSpace.gapDefault
                              : TimeItSpace.insetMd,
                        ),
                        SizedBox(
                          width: constraints.maxWidth - TimeItSpace.insetMd,
                          child: TimeItProgress(
                            value: progress,
                            onChrome: true,
                          ),
                        ),
                        SizedBox(height: gap),
                        Text(
                          stepSummary,
                          textAlign: TextAlign.center,
                          style: TimeItTypography.runMeta.copyWith(
                            color: onBg.withValues(alpha: 0.85),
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

class _RunUpNext extends StatelessWidget {
  const _RunUpNext({required this.onBg});

  final Color onBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: TimeItSpace.insetSm,
        vertical: TimeItSpace.insetSm,
      ),
      decoration: BoxDecoration(
        color: TimeItColorPrimitive.black.withValues(alpha: 0.18),
        borderRadius: TimeItRadius.control,
      ),
      child: Text(
        'Up next: Rest · 0:15',
        textAlign: TextAlign.center,
        style: TimeItTypography.runMeta.copyWith(
          color: onBg.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}

class _RunControls extends StatelessWidget {
  const _RunControls({required this.onBg, required this.horizontal});

  final Color onBg;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final primary = TimeItOnChromeButton(
      label: 'Pause',
      onChrome: onBg,
      height: horizontal
          ? TimeItSize.onChromeHeightWide
          : TimeItSize.onChromeHeight,
      expanded: true,
      onPressed: () {},
    );

    if (horizontal) {
      return Row(
        children: [
          Expanded(
            child: TimeItOnChromeButton(
              label: 'Reset',
              onChrome: onBg,
              variant: TimeItOnChromeButtonVariant.outlined,
              height: TimeItSize.onChromeHeightWide,
              onPressed: () {},
            ),
          ),
          const SizedBox(width: TimeItSize.onChromeGapWide),
          Expanded(flex: 2, child: primary),
          const SizedBox(width: TimeItSize.onChromeGapWide),
          Expanded(
            child: TimeItOnChromeButton(
              label: 'Skip',
              onChrome: onBg,
              variant: TimeItOnChromeButtonVariant.outlined,
              height: TimeItSize.onChromeHeightWide,
              onPressed: () {},
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        const SizedBox(height: TimeItSize.onChromeGap),
        Row(
          children: [
            Expanded(
              child: TimeItOnChromeButton(
                label: 'Reset',
                onChrome: onBg,
                variant: TimeItOnChromeButtonVariant.outlined,
                height: TimeItSize.onChromeSecondaryHeight,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: TimeItSize.onChromeGap),
            Expanded(
              child: TimeItOnChromeButton(
                label: 'Skip',
                onChrome: onBg,
                variant: TimeItOnChromeButtonVariant.outlined,
                height: TimeItSize.onChromeSecondaryHeight,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Settings (list row / slider / dropdown as shipped) ──────────────────────

class _SettingsPage extends StatefulWidget {
  const _SettingsPage();

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  bool _sounds = true;
  bool _vibrate = false;
  bool _keepScreenOn = false;
  bool _skipLastRest = true;
  double _startBeeps = 3;
  double _endBeeps = 1;
  String _startTone = 'Beep';
  String _endTone = 'Chime';

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    const tones = ['Beep', 'Chime', 'Silent'];

    return Scaffold(
      appBar: const TimeItAppBar(title: 'Settings'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          TimeItSpace.insetMd,
          TimeItSpace.s2,
          TimeItSpace.insetMd,
          TimeItSpace.s8 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            'Sound',
            style: TimeItTypography.title,
          ),
          const SizedBox(height: TimeItSpace.gapTight),
          TimeItListRow(
            title: 'Alert sounds',
            subtitle: 'Start beeps, end beeps, confirm, and workout complete',
            trailing: TimeItSwitch(
              value: _sounds,
              onChanged: (v) => setState(() => _sounds = v),
            ),
            onTap: () => setState(() => _sounds = !_sounds),
          ),
          TimeItListRow(
            title: 'Vibrate',
            subtitle: 'Haptic at phase changes',
            trailing: TimeItSwitch(
              value: _vibrate,
              onChanged: (v) => setState(() => _vibrate = v),
            ),
            onTap: () => setState(() => _vibrate = !_vibrate),
          ),
          const SizedBox(height: TimeItSpace.gapDefault),
          TimeItSlider(
            title: 'Start beeps',
            subtitle: 'One beep per second at the start of each phase',
            value: _startBeeps,
            min: 0,
            max: 5,
            enabled: _sounds,
            onChanged: (v) => setState(() => _startBeeps = v),
          ),
          const SizedBox(height: TimeItSpace.gapTight),
          TimeItDropdown<String>(
            title: 'Start sound',
            subtitle: 'Short soft “do” at the start of each phase',
            value: _startTone,
            items: tones,
            enabled: _sounds,
            onChanged: (v) => setState(() => _startTone = v),
          ),
          const SizedBox(height: TimeItSpace.s3),
          TimeItSlider(
            title: 'End beeps',
            subtitle: 'How many short “do”s leading into the end of each phase',
            value: _endBeeps,
            min: 0,
            max: 5,
            enabled: _sounds,
            onChanged: (v) => setState(() => _endBeeps = v),
          ),
          const SizedBox(height: TimeItSpace.gapTight),
          TimeItDropdown<String>(
            title: 'End sound',
            subtitle: 'Short soft “do” for the end-of-phase train',
            value: _endTone,
            items: tones,
            enabled: _sounds,
            onChanged: (v) => setState(() => _endTone = v),
          ),
          const SizedBox(height: TimeItSpace.s7),
          Text(
            'Timers',
            style: TimeItTypography.title,
          ),
          const SizedBox(height: TimeItSpace.gapTight),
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
          const SizedBox(height: TimeItSpace.s7),
          Text(
            'Loading',
            style: TimeItTypography.title,
          ),
          const SizedBox(height: TimeItSpace.s3),
          const Center(
            child: TimeItProgress(type: TimeItProgressType.circular),
          ),
          const SizedBox(height: TimeItSpace.s2),
          Text(
            'Home while timers load',
            textAlign: TextAlign.center,
            style: TimeItTypography.subtitle.copyWith(
              color: colors.mute,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Editor phase stack ──────────────────────────────────────────────────────

class _EditorPhasesPage extends StatefulWidget {
  const _EditorPhasesPage();

  @override
  State<_EditorPhasesPage> createState() => _EditorPhasesPageState();
}

class _EditorPhasesPageState extends State<_EditorPhasesPage> {
  /// Empty name → display “Round 1” (same fallback as the app).
  String _roundName = '';
  final _rows = <(TimeItPhase, String)>[
    (TimeItPhase.standby, '10s'),
    (TimeItPhase.work, '45s'),
    (TimeItPhase.rest, '15s'),
  ];

  String get _roundTitle {
    final trimmed = _roundName.trim();
    return trimmed.isEmpty ? 'Round 1' : trimmed;
  }

  Future<void> _renameRound() async {
    final next = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _GalleryRoundNameSheet(
        initialName: _roundName,
        placeholder: 'Round 1',
      ),
    );
    if (next == null || !mounted) return;
    setState(() => _roundName = next.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);

    return Scaffold(
      appBar: const TimeItAppBar(title: 'Edit timer'),
      body: ListView(
        padding: const EdgeInsets.all(TimeItSpace.insetScreen),
        children: [
          Text(
            'Advanced round — tap the name to rename',
            style: TimeItTypography.subtitle.copyWith(color: colors.mute),
          ),
          const SizedBox(height: TimeItSpace.gapDefault),
          TimeItCard(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: _renameRound,
                  borderRadius: TimeItRadius.control,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _roundTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TimeItTypography.header.copyWith(
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Icon(
                          TimeItIcons.edit,
                          size: 18,
                          color: colors.mute,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: TimeItSpace.gapDefault),
                Text(
                  'Phases',
                  style: TimeItTypography.title,
                ),
                const SizedBox(height: TimeItSpace.gapTight),
                TimeItCard(
                  padding: EdgeInsets.zero,
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _rows.length,
                    onReorderItem: (oldIndex, newIndex) {
                      setState(() {
                        final item = _rows.removeAt(oldIndex);
                        _rows.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final row = _rows[index];
                      return TimeItPhaseRow(
                        key: ValueKey('phase-$index-${row.$1.name}'),
                        phase: row.$1,
                        durationLabel: row.$2,
                        dragIndex: index,
                        showDividerBelow: index < _rows.length - 1,
                        onPhaseTap: () {},
                        onDurationTap: () {},
                        onDelete: () => setState(() => _rows.removeAt(index)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mirrors the app’s advanced round rename sheet (field + Save).
class _GalleryRoundNameSheet extends StatefulWidget {
  const _GalleryRoundNameSheet({
    required this.initialName,
    required this.placeholder,
  });

  final String initialName;
  final String placeholder;

  @override
  State<_GalleryRoundNameSheet> createState() => _GalleryRoundNameSheetState();
}

class _GalleryRoundNameSheetState extends State<_GalleryRoundNameSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final inset = MediaQuery.viewInsetsOf(context).bottom;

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
            TimeItTextField(
              controller: _controller,
              label: 'Name',
              hintText: widget.placeholder,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text(
              'Leave blank to use “${widget.placeholder}”.',
              style: TimeItTypography.subtitle.copyWith(color: colors.mute),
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
                  child: TimeItButton(
                    label: 'Save',
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dialog + snackbar ───────────────────────────────────────────────────────

class _OverlaysPage extends StatelessWidget {
  const _OverlaysPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TimeItAppBar(title: 'Overlays'),
      body: ListView(
        padding: const EdgeInsets.all(TimeItSpace.insetScreen),
        children: [
          TimeItButton(
            label: 'Delete timer?',
            onPressed: () {
              TimeItDialog.show(
                context: context,
                title: 'Delete timer?',
                body: 'Remove “Morning intervals”?',
                confirmLabel: 'Delete',
              );
            },
          ),
          const SizedBox(height: TimeItSpace.insetMd),
          TimeItButton(
            label: 'Show snackbar',
            variant: TimeItButtonVariant.outlined,
            onPressed: () {
              TimeItSnackbar.show(
                context: context,
                message: 'Add at least one phase.',
              );
            },
          ),
        ],
      ),
    );
  }
}
