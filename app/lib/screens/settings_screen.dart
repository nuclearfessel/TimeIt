import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/alert_tone.dart';
import '../services/cue_audio.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';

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
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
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
              SegmentedButton<AppAppearance>(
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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lower music during workout'),
                subtitle: Text(
                  'Other audio, especially music, stays quieter the whole time a workout is running',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: settings.lowerMusicDuringWorkout,
                onChanged: settings.setLowerMusicDuringWorkout,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Alert sounds'),
                subtitle: Text(
                  'Start beeps, end beeps, and workout complete',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
                subtitle: 'Lead-in beep at the start of each phase',
                value: settings.startTone,
                enabled: settings.alertSounds,
                onChanged: settings.setStartTone,
              ),
              const SizedBox(height: 12),
              _BeepCountSlider(
                title: 'End beeps',
                subtitle: 'How many beeps leading into the end of each phase',
                value: settings.endBeepCount,
                enabled: settings.alertSounds,
                onChanged: settings.setEndBeepCount,
              ),
              const SizedBox(height: 4),
              _ToneDropdown(
                title: 'End sound',
                subtitle: 'Lead-out beep into the end of each phase',
                value: settings.endTone,
                enabled: settings.alertSounds,
                onChanged: settings.setEndTone,
              ),
              const SizedBox(height: 12),
              _ToneDropdown(
                title: 'Finish sound',
                subtitle: 'Played when the workout completes',
                value: settings.finishTone,
                enabled: settings.alertSounds,
                onChanged: settings.setFinishTone,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Vibrate on alert'),
                subtitle: Text(
                  'Haptic pulse with start beeps, end beeps, and complete',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: settings.vibrateOnAlert,
                onChanged: settings.setVibrateOnAlert,
              ),
              const SizedBox(height: 28),
              _SectionLabel('Timers'),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Skip last rest'),
                subtitle: Text(
                  'End the workout after the last work — omit a trailing rest',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: settings.skipLastRest,
                onChanged: settings.setSkipLastRest,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Delete without confirmation'),
                subtitle: Text(
                  'Remove a timer immediately — skip the Delete timer? dialog',
                  style: TextStyle(
                    color: colors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: settings.deleteWithoutConfirmation,
                onChanged: settings.setDeleteWithoutConfirmation,
              ),
              const SizedBox(height: 28),
              _SectionLabel('About'),
              const SizedBox(height: 8),
              const _AboutCard(),
            ],
          ),
        );
      },
    );
  }
}

/// Brand + version + link to the public user guide.
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  static const _versionLabel = 'v1.1.1';
  static final _guideUri = Uri.parse(
    'https://nuclearfessel.github.io/TimeIt/guide.html',
  );

  Future<void> _openGuide(BuildContext context) async {
    final ok = await launchUrl(_guideUri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the user guide.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wordmark = dark
        ? 'assets/brand/timeit-horizontal-dark.png'
        : 'assets/brand/timeit-horizontal-light.png';

    return Material(
      color: colors.surface,
      shape: AppTheme.shape(side: BorderSide(color: colors.line)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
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
              child: TextButton.icon(
                onPressed: () => unawaited(_openGuide(context)),
                icon: const Icon(Icons.menu_book_outlined, size: 20),
                label: const Text('User guide'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ),
          ],
        ),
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
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final AlertTone value;
  final ValueChanged<AlertTone> onChanged;
  final bool enabled;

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
                    unawaited(_preview.playTone(next));
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
