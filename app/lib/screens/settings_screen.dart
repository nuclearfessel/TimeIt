import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
              const SizedBox(height: TimeItSpace.gapDefault),
              Text(
                'Theme',
                style: TimeItTypography.sheetTitle.copyWith(color: colors.fg),
              ),
              const SizedBox(height: TimeItSpace.gapTight),
              Text(
                'Light and Dark are set here. TimeIt does not follow the system theme.',
                style: TimeItTypography.subtitle.copyWith(color: colors.mute),
              ),
              const SizedBox(height: TimeItSpace.insetSm),
              TimeItSegmented<AppAppearance>(
                segments: const [
                  ButtonSegment(
                    value: AppAppearance.light,
                    label: Text('Light'),
                    icon: Icon(TimeItIcons.lightMode),
                  ),
                  ButtonSegment(
                    value: AppAppearance.dark,
                    label: Text('Dark'),
                    icon: Icon(TimeItIcons.darkMode),
                  ),
                ],
                selected: {settings.appearance},
                onSelectionChanged: (next) {
                  if (next.isNotEmpty) {
                    settings.setAppearance(next.first);
                  }
                },
              ),
              const SizedBox(height: TimeItSpace.s7 + 4),
              _SectionLabel('Sound'),
              const SizedBox(height: TimeItSpace.gapTight),
              TimeItListRow(
                title: 'Lower music during workout',
                subtitle:
                    'Other audio, especially music, stays quieter the whole time a workout is running',
                trailing: TimeItSwitch(
                  value: settings.lowerMusicDuringWorkout,
                  onChanged: settings.setLowerMusicDuringWorkout,
                ),
                onTap: () => settings.setLowerMusicDuringWorkout(
                  !settings.lowerMusicDuringWorkout,
                ),
              ),
              TimeItListRow(
                title: 'Alert sounds',
                subtitle:
                    'Start beeps, end beeps, confirm, and workout complete',
                trailing: TimeItSwitch(
                  value: settings.alertSounds,
                  onChanged: settings.setAlertSounds,
                ),
                onTap: () => settings.setAlertSounds(!settings.alertSounds),
              ),
              const SizedBox(height: TimeItSpace.gapDefault),
              TimeItSlider(
                title: 'Start beeps',
                subtitle: 'One beep per second at the start of each phase',
                value: settings.startBeepCount.toDouble(),
                min: 0,
                max: SettingsStore.maxBeepCount.toDouble(),
                enabled: settings.alertSounds,
                onChanged: (v) => settings.setStartBeepCount(v.round()),
              ),
              const SizedBox(height: TimeItSpace.gapTight),
              _ToneDropdown(
                title: 'Start sound',
                subtitle: 'Short soft “do” at the start of each phase',
                value: settings.startTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.phase,
                onChanged: settings.setStartTone,
              ),
              const SizedBox(height: TimeItSpace.insetSm),
              TimeItSlider(
                title: 'End beeps',
                subtitle:
                    'How many short “do”s leading into the end of each phase',
                value: settings.endBeepCount.toDouble(),
                min: 0,
                max: SettingsStore.maxBeepCount.toDouble(),
                enabled: settings.alertSounds,
                onChanged: (v) => settings.setEndBeepCount(v.round()),
              ),
              const SizedBox(height: TimeItSpace.gapTight),
              _ToneDropdown(
                title: 'End sound',
                subtitle: 'Short soft “do” for the end-of-phase train',
                value: settings.endTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.countdown,
                onChanged: settings.setEndTone,
              ),
              const SizedBox(height: TimeItSpace.insetSm),
              _ToneDropdown(
                title: 'Confirm sound',
                subtitle:
                    '“DOOOO” after start beeps and after end beeps each phase',
                value: settings.confirmTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.confirm,
                onChanged: settings.setConfirmTone,
              ),
              const SizedBox(height: TimeItSpace.insetSm),
              _ToneDropdown(
                title: 'Finish sound',
                subtitle:
                    'Final cue after the last phase confirm (all rounds done)',
                value: settings.finishTone,
                enabled: settings.alertSounds,
                previewKind: CueKind.complete,
                onChanged: settings.setFinishTone,
              ),
              const SizedBox(height: TimeItSpace.gapDefault),
              TimeItListRow(
                title: 'Vibrate on alert',
                subtitle:
                    'Haptic pulse with start beeps, end beeps, confirm, and complete',
                trailing: TimeItSwitch(
                  value: settings.vibrateOnAlert,
                  onChanged: settings.setVibrateOnAlert,
                ),
                onTap: () =>
                    settings.setVibrateOnAlert(!settings.vibrateOnAlert),
              ),
              const SizedBox(height: TimeItSpace.s7 + 4),
              _SectionLabel('Timers'),
              const SizedBox(height: TimeItSpace.gapTight),
              TimeItListRow(
                title: 'Keep screen on',
                subtitle:
                    'While a workout is running or paused, don’t let the phone sleep',
                trailing: TimeItSwitch(
                  value: settings.keepScreenOnDuringWorkout,
                  onChanged: settings.setKeepScreenOnDuringWorkout,
                ),
                onTap: () => settings.setKeepScreenOnDuringWorkout(
                  !settings.keepScreenOnDuringWorkout,
                ),
              ),
              TimeItListRow(
                title: 'Skip last rest',
                subtitle:
                    'End the workout after the last work — omit a trailing rest',
                trailing: TimeItSwitch(
                  value: settings.skipLastRest,
                  onChanged: settings.setSkipLastRest,
                ),
                onTap: () => settings.setSkipLastRest(!settings.skipLastRest),
              ),
              TimeItListRow(
                title: 'Delete without confirmation',
                subtitle:
                    'Remove a timer immediately — skip the Delete timer? dialog',
                trailing: TimeItSwitch(
                  value: settings.deleteWithoutConfirmation,
                  onChanged: settings.setDeleteWithoutConfirmation,
                ),
                onTap: () => settings.setDeleteWithoutConfirmation(
                  !settings.deleteWithoutConfirmation,
                ),
              ),
              const SizedBox(height: TimeItSpace.s7 + 4),
              _SectionLabel('About'),
              const SizedBox(height: TimeItSpace.gapDefault),
              const _AboutCard(),
              const SizedBox(height: TimeItSpace.s7),
            ],
          ),
        );
      },
    );
  }
}

/// Brand + version + in-app user guide.
///
/// Version comes from [PackageInfo] (Flutter marketing version in
/// `app/pubspec.yaml`), not a hardcoded string — so About stays in sync
/// with GitHub Releases after each bump.
class _AboutCard extends StatefulWidget {
  const _AboutCard();

  @override
  State<_AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<_AboutCard> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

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
          const SizedBox(height: TimeItSpace.insetSm),
          FutureBuilder<PackageInfo>(
            future: _packageInfo,
            builder: (context, snapshot) {
              final version = snapshot.data?.version;
              final label = version == null || version.isEmpty
                  ? 'Workout interval timer'
                  : 'Workout interval timer · v$version';
              return Text(
                label,
                style: TimeItTypography.subtitle.copyWith(color: colors.mute),
              );
            },
          ),
          const SizedBox(height: TimeItSpace.gapTight),
          Text(
            'Simple and advanced rounds — create and delete your own timers.',
            style: TimeItTypography.subtitle.copyWith(color: colors.mute),
          ),
          const SizedBox(height: TimeItSpace.gapDefault),
          Align(
            alignment: Alignment.centerLeft,
            child: TimeItButton(
              label: 'User guide',
              variant: TimeItButtonVariant.text,
              compact: true,
              icon: const Icon(TimeItIcons.guide, size: 20),
              onPressed: () => _openGuide(context),
            ),
          ),
        ],
      ),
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
      style: TimeItTypography.section.copyWith(
        color: TimeItColors.of(context).fg,
      ),
    );
  }
}

/// Tone picker on [TimeItDropdown] — keeps Settings preview-play behavior.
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
    return TimeItDropdown<AlertTone>(
      title: widget.title,
      subtitle: widget.subtitle,
      value: widget.value,
      items: AlertTone.values,
      itemLabel: (tone) => tone.label,
      enabled: widget.enabled,
      onChanged: (next) {
        widget.onChanged(next);
        final kind = widget.previewKind;
        final volume = switch (kind) {
          CueKind.phase || CueKind.countdown => 0.55,
          CueKind.confirm || CueKind.complete => 1.0,
        };
        final emphasis =
            kind == CueKind.confirm || kind == CueKind.complete;
        unawaited(
          _preview.playTone(next, volume: volume, emphasis: emphasis),
        );
      },
    );
  }
}
