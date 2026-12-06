import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timeit_ds/timeit_ds.dart';

import '../models/alert_tone.dart';
import '../services/cue_audio.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';
import 'guide_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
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
              _SectionLabel('Appearance'),
              const SizedBox(height: 8),
              Text(
                'Theme',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.fg,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Light and Dark are set here. TimeIt does not follow the system theme.',
                style: TextStyle(
                  color: colors.mute,
                  fontSize: 13,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              TimeItSegmented<AppAppearance>(
                segments: const [
                  ButtonSegment(
                    value: AppAppearance.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: AppAppearance.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {settings.appearance},
                onSelectionChanged: (next) {
                  if (next.isNotEmpty) {
                    settings.setAppearance(next.first);
                  }
                },
              ),
              const SizedBox(height: 28),
              _SectionLabel('Sound'),
              const SizedBox(height: 4),
              _PrefSwitch(
                title: 'Lower music during workout',
                subtitle:
                    'Other audio, especially music, stays quieter the whole time a workout is running',
                value: settings.lowerMusicDuringWorkout,
                onChanged: settings.setLowerMusicDuringWorkout,
              ),
              _PrefSwitch(
                title: 'Alert sounds',
                subtitle:
                    'Start beeps, end beeps, confirm, and workout complete',
                value: settings.alertSounds,
                onChanged: settings.setAlertSounds,
              ),
              const SizedBox(height: 8),
              _BeepCountSlider(
                title: 'Start beeps',
                subtitle: 'One beep per second at the start of each phase',
                value: settings.startBeepCount,
                enabled: settings.alertSounds,
                onChanged: settings.setStartBeepCount,
              ),
              const SizedBox(height: 4),
              _ToneDropdown(
                title: 'Start sound',
                subtitle: 'Short soft “do” at the start of each phase',
                value: settings.startTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.phase,
                onChanged: settings.setStartTone,
              ),
              const SizedBox(height: 12),
              _BeepCountSlider(
                title: 'End beeps',
                subtitle: 'How many short “do”s leading into the end of each phase',
                value: settings.endBeepCount,
                enabled: settings.alertSounds,
                onChanged: settings.setEndBeepCount,
              ),
              const SizedBox(height: 4),
              _ToneDropdown(
                title: 'End sound',
                subtitle: 'Short soft “do” for the end-of-phase train',
                value: settings.endTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.countdown,
                onChanged: settings.setEndTone,
              ),
              const SizedBox(height: 12),
              _ToneDropdown(
                title: 'Confirm sound',
                subtitle:
                    '“DOOOO” after start beeps and after end beeps each phase',
                value: settings.confirmTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.confirm,
                onChanged: settings.setConfirmTone,
              ),
              const SizedBox(height: 12),
              _ToneDropdown(
                title: 'Finish sound',
                subtitle: 'Final cue after the last phase confirm (all rounds done)',
                value: settings.finishTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.complete,
                onChanged: settings.setFinishTone,
              ),
              const SizedBox(height: 8),
              _PrefSwitch(
                title: 'Vibrate on alert',
                subtitle:
                    'Haptic pulse with start beeps, end beeps, confirm, and complete',
                value: settings.vibrateOnAlert,
                onChanged: settings.setVibrateOnAlert,
              ),
              const SizedBox(height: 28),
              _SectionLabel('Timers'),
              const SizedBox(height: 4),
              _PrefSwitch(
                title: 'Skip last rest',
                subtitle:
                    'End the workout after the last work — omit a trailing rest',
                value: settings.skipLastRest,
                onChanged: settings.setSkipLastRest,
              ),
              _PrefSwitch(
                title: 'Delete without confirmation',
                subtitle:
                    'Remove a timer immediately — skip the Delete timer? dialog',
                value: settings.deleteWithoutConfirmation,
                onChanged: settings.setDeleteWithoutConfirmation,
              ),
              const SizedBox(height: 28),
              _SectionLabel('About'),
              const SizedBox(height: 8),
              const _AboutCard(),
              // Keep the card clear of the scroll edge / home indicator.
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

/// Brand + version + in-app user guide.
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  static const _versionLabel = 'v1.1.3';

  void _openGuide(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wordmark = dark
        ? 'assets/brand/timeit-horizontal-dark.png'
        : 'assets/brand/timeit-horizontal-light.png';

    return TimeItCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              wordmark,
              height: 36,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Workout interval timer · $_versionLabel',
            style: TextStyle(
              color: colors.mute,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Simple and advanced rounds — create and delete your own timers.',
            style: TextStyle(
              color: colors.mute,
              fontWeight: FontWeight.w500,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TimeItButton(
              label: 'User guide',
              variant: TimeItButtonVariant.text,
              compact: true,
              icon: const Icon(Icons.menu_book_outlined, size: 20),
              onPressed: () => _openGuide(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefSwitch extends StatelessWidget {
  const _PrefSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: colors.mute,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: TimeItSwitch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.header.copyWith(
        fontSize: 18,
        color: TimeItColors.of(context).fg,
      ),
    );
  }
}

class _BeepCountSlider extends StatelessWidget {
  const _BeepCountSlider({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final int value;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final titleColor = enabled ? colors.fg : colors.mute;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.mute,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$value',
                style: AppTheme.header.copyWith(
                  fontSize: 20,
                  color: titleColor,
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: 0,
            max: SettingsStore.maxBeepCount.toDouble(),
            divisions: SettingsStore.maxBeepCount,
            label: '$value',
            onChanged: enabled ? (v) => onChanged(v.round()) : null,
          ),
        ],
      ),
    );
  }
}

class _ToneDropdown extends StatefulWidget {
  const _ToneDropdown({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.previewKind,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final AlertTone value;
  final ValueChanged<AlertTone> onChanged;
  final bool enabled;
  /// Preview uses this cue’s volume + short vs emphasis take.
  final CueKind previewKind;

  @override
  State<_ToneDropdown> createState() => _ToneDropdownState();
}

class _ToneDropdownState extends State<_ToneDropdown> {
  late final CueAudio _preview = CueAudio();

  @override
  void dispose() {
    unawaited(_preview.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final titleColor = widget.enabled ? colors.fg : colors.mute;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.subtitle,
            style: TextStyle(
              color: colors.mute,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          DropdownMenu<AlertTone>(
            key: ValueKey('${widget.title}-${widget.value.name}'),
            initialSelection: widget.value,
            enabled: widget.enabled,
            expandedInsets: EdgeInsets.zero,
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: AppTheme.corners),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            dropdownMenuEntries: [
              for (final tone in AlertTone.values)
                DropdownMenuEntry(value: tone, label: tone.label),
            ],
            onSelected: widget.enabled
                ? (next) {
                    if (next == null) return;
                    widget.onChanged(next);
                    unawaited(
                      _preview.playTone(
                        next,
                        volume: CueAudio.volumeFor(widget.previewKind),
                        emphasis: CueAudio.emphasisFor(widget.previewKind),
                      ),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
