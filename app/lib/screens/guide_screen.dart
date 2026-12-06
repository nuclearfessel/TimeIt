import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

/// In-app user guide — same sections as docs/guide.html.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final _scroll = ScrollController();

  final _startKey = GlobalKey();
  final _simpleKey = GlobalKey();
  final _advancedKey = GlobalKey();
  final _runKey = GlobalKey();
  final _soundsKey = GlobalKey();
  final _settingsKey = GlobalKey();
  final _installKey = GlobalKey();

  Future<void> _jumpTo(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  Future<void> _openUrl(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link.')),
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('User guide')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _JumpBar(
            onJump: (id) {
              final key = switch (id) {
                'start' => _startKey,
                'simple' => _simpleKey,
                'advanced' => _advancedKey,
                'run' => _runKey,
                'sounds' => _soundsKey,
                'settings' => _settingsKey,
                'install' => _installKey,
                _ => _startKey,
              };
              unawaited(_jumpTo(key));
            },
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Text(
                  'Using TimeIt',
                  style: TextStyle(
                    fontFamily: 'HeptaSlab',
                    fontWeight: FontWeight.w600,
                    fontSize: 28,
                    color: colors.fg,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your own workout timers — simple rounds or advanced '
                  'rounds with their own phase stacks — and run them with '
                  'full-screen phase colors and alert sounds.',
                  style: TextStyle(
                    color: colors.mute,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                const _PhaseLegend(),
                const SizedBox(height: 28),
                _GuideSection(
                  key: _startKey,
                  phase: 'Standby',
                  phaseColor: PhaseColors.standby,
                  title: 'Get started',
                  children: [
                    _numbered([
                      'Open TimeIt. Your saved timers appear on the home screen.',
                      'If the list is empty, create a simple or advanced timer — '
                          'the empty home shows both actions with equal weight.',
                      'Tap a timer to run it, or use edit / delete on the row.',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'TimeIt does not ship pre-built exercises. You create and '
                      'delete your own timers and sets.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/01-home.png',
                      caption: 'Home lists your timers. Tap one to run it.',
                    ),
                  ],
                ),
                _GuideSection(
                  key: _simpleKey,
                  phase: 'Work',
                  phaseColor: PhaseColors.work,
                  title: 'Simple timers',
                  children: [
                    const _Body(
                      'A simple timer is the classic interval shape:',
                    ),
                    const SizedBox(height: 10),
                    const _PhaseBullet(
                      color: PhaseColors.standby,
                      label: 'Standby',
                      detail: ' — optional get-ready time before the first work bout',
                    ),
                    const _PhaseBullet(
                      color: PhaseColors.work,
                      label: 'Work',
                      detail: ' — effort interval',
                    ),
                    const _PhaseBullet(
                      color: PhaseColors.rest,
                      label: 'Rest',
                      detail: ' — recovery between rounds',
                    ),
                    const _Bullet(
                      lead: 'Rounds',
                      detail: ' — how many work bouts to run',
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'Build the phase stack (standby / work / rest), then set '
                      'Rounds with − / + or by tapping the value for a short '
                      'scroll wheel (1–99). You can also type a number with the '
                      'normal keyboard in that sheet. Tap a phase duration for a '
                      'minutes + seconds wheel (up to 99 min and 60 sec), with an '
                      'optional “type total seconds” field. By default a trailing '
                      'rest after the last work is omitted (Skip last rest in '
                      'Settings). Save with a name you will recognize later.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/05-editor-simple.png',
                      caption:
                          'Simple editor — grouped phases, Add phase chips, and rounds −/+.',
                    ),
                  ],
                ),
                _GuideSection(
                  key: _advancedKey,
                  phase: 'Rest',
                  phaseColor: PhaseColors.rest,
                  title: 'Advanced timers',
                  children: [
                    const _Body(
                      'Advanced mode is a list of rounds. Each round has its own '
                      'phase stack:',
                    ),
                    const SizedBox(height: 10),
                    _bullets(const [
                      'Add rounds; each round can differ from the others',
                      'Set Times (1–99) so that round’s stack runs that many times before the next round',
                      'Inside a round, use Add phase chips (Standby / Work / Rest)',
                      'Set each phase duration with the same min/sec wheels (or typed total seconds)',
                      'Drag to reorder phases within a round',
                      'Drag rounds up or down to reorder them — Round 1, 2, 3… renumber automatically',
                      'Duplicate or delete a round; rounds run in order from first to last',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'Delete any phase you do not need. Keep at least one phase '
                      'with a duration greater than zero across your rounds.',
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'Example: Round 1 might be a short standby once; Round 2 '
                      'work → rest with Times set to 2; Round 3 a different '
                      'standby/work/rest stack. Same idea as Simple’s rounds, but '
                      'each round can have a different stack and its own repeat count.',
                    ),
                    const SizedBox(height: 14),
                    const _MiniStrip(),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/06-editor-advanced.png',
                      caption:
                          'Advanced editor — rounds with Times and Add phase chips.',
                    ),
                  ],
                ),
                _GuideSection(
                  key: _runKey,
                  phase: 'Work',
                  phaseColor: PhaseColors.work,
                  title: 'Running a workout',
                  children: [
                    _numbered(const [
                      'Open a timer from home.',
                      'Tap Start. The screen fills with the current phase color.',
                      'Use Pause / Resume, Skip to jump ahead, or Reset to return to the first phase.',
                      'When the sequence finishes, the screen shows Done and you can restart.',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'In both portrait and landscape, the run screen puts large '
                      'digits on top, then what’s up next and Start / Pause / Skip / '
                      'Reset underneath. There is no phase stack list on the run screen.',
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'In the editors, if phases or rounds run past the viewport, '
                      'drag toward the top or bottom edge to scroll while reordering.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/02-run-portrait.png',
                      caption: 'Portrait run screen.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/08-run-landscape.png',
                      caption:
                          'Landscape — same vertical layout as portrait: timer, then up next and controls.',
                      wide: true,
                    ),
                  ],
                ),
                _GuideSection(
                  key: _soundsKey,
                  phase: 'Standby',
                  phaseColor: PhaseColors.standby,
                  title: 'Sounds',
                  children: [
                    const _Body('By default TimeIt plays:'),
                    const SizedBox(height: 10),
                    _bullets(const [
                      'Start (lead-in) beeps when a phase begins — count 0–5, one per second, with a chosen start sound',
                      'End (lead-out) beeps leading into the end of each phase — count 0–5, with a chosen end sound',
                      'A finish sound when the workout completes — chosen separately',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'Each cue uses one of six tones: Blip, Pip, Chime, Buzz, '
                      'Chirp, or Pulse. Pick them in Settings; changing a dropdown '
                      'plays a preview. Turn Alert sounds off to silence all three. '
                      'Vibrate on alert adds a haptic pulse on the same cues and '
                      'still works if alert sounds are off. Lower music during '
                      'workout is for other audio, especially music — that stays '
                      'quieter the whole time a workout is running (pause/stop '
                      'restores full volume); leave it off and music/podcasts stay '
                      'at full volume.',
                    ),
                  ],
                ),
                _GuideSection(
                  key: _settingsKey,
                  phase: 'Rest',
                  phaseColor: PhaseColors.rest,
                  title: 'Settings',
                  children: [
                    const _Body(
                      'Open Settings from the gear on the home screen.',
                    ),
                    const SizedBox(height: 14),
                    const _Subhead('Appearance'),
                    const _Body(
                      'Choose Light or Dark. TimeIt does not follow the system '
                      'theme — the choice is yours and stays until you change it.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/04-settings.png',
                      caption:
                          'Settings — appearance, sound tones, and timer preferences.',
                    ),
                    const SizedBox(height: 14),
                    const _Subhead('Sound'),
                    _bullets(const [
                      'Lower music during workout — for other audio, especially music, that is quieter while a workout is running; off keeps full volume',
                      'Alert sounds — master on/off for start, end, and finish cues',
                      'Start beeps — count 0–5, plus Start sound dropdown (six tones)',
                      'End beeps — count 0–5, plus End sound dropdown',
                      'Finish sound — dropdown for workout complete',
                      'Vibrate on alert — haptic pulse with start / end / finish cues',
                    ]),
                    const SizedBox(height: 14),
                    const _Subhead('Timers'),
                    _bullets(const [
                      'Skip last rest — end after the last work; omit a trailing rest (on by default)',
                      'Delete without confirmation — trash removes a timer immediately',
                    ]),
                    const SizedBox(height: 14),
                    const _Subhead('About'),
                    const _Body(
                      'The About card shows the TimeIt wordmark and version. Tap '
                      'User guide to open this guide in the app.',
                    ),
                  ],
                ),
                _GuideSection(
                  key: _installKey,
                  phase: 'Work',
                  phaseColor: PhaseColors.work,
                  title: 'Install',
                  children: [
                    const _Body(
                      'Android release builds are on GitHub Releases (.apk for '
                      'direct install, .aab for Play upload), named '
                      'TimeIt-IntervalTimer-<version>.apk / .aab.',
                    ),
                    const SizedBox(height: 4),
                    _ExternalLink(
                      label: 'Open GitHub Releases',
                      onTap: () => unawaited(
                        _openUrl(
                          Uri.parse(
                            'https://github.com/nuclearfessel/TimeIt/releases',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'iOS builds go to TestFlight via GitHub Actions when a '
                      'release is published (App Store Connect). Apple still '
                      'processes each build after upload.',
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'Install or update: on both Android and iOS, installing '
                      'TimeIt checks whether the app is already on the device. If '
                      'it is, the package updates in place (same app id, data '
                      'kept). If it is not, it installs fresh. From this repo, run '
                      'scripts/install-device.ps1 (Windows) or '
                      'scripts/install-device.sh (macOS/Linux) with a connected '
                      'device — the script detects the existing install and chooses '
                      'update vs install automatically.',
                    ),
                    const SizedBox(height: 12),
                    const _Body(
                      'Source and issue tracking live in the TimeIt repository.',
                    ),
                    const SizedBox(height: 4),
                    _ExternalLink(
                      label: 'Open TimeIt on GitHub',
                      onTap: () => unawaited(
                        _openUrl(
                          Uri.parse(
                            'https://github.com/nuclearfessel/TimeIt',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JumpBar extends StatelessWidget {
  const _JumpBar({required this.onJump});

  final void Function(String id) onJump;

  static const _chips = <(String id, String label, Color color)>[
    ('start', 'Start', PhaseColors.standby),
    ('simple', 'Simple', PhaseColors.work),
    ('advanced', 'Advanced', PhaseColors.rest),
    ('run', 'Run', PhaseColors.work),
    ('sounds', 'Sounds', PhaseColors.standby),
    ('settings', 'Settings', PhaseColors.rest),
    ('install', 'Install', PhaseColors.work),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Material(
      color: colors.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _chips.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _JumpChip(
                  label: _chips[i].$2,
                  color: _chips[i].$3,
                  onTap: () => onJump(_chips[i].$1),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _JumpChip extends StatelessWidget {
  const _JumpChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Material(
      color: color.withValues(alpha: 0.14),
      shape: AppTheme.shape(side: BorderSide(color: color.withValues(alpha: 0.45))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: colors.fg,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseLegend extends StatelessWidget {
  const _PhaseLegend();

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final item in const [
          (PhaseColors.standby, 'Standby'),
          (PhaseColors.work, 'Work'),
          (PhaseColors.rest, 'Rest'),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: item.$1,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                item.$2,
                style: TextStyle(
                  color: colors.mute,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _GuideSection extends StatelessWidget {
  const _GuideSection({
    super.key,
    required this.phase,
    required this.phaseColor,
    required this.title,
    required this.children,
  });

  final String phase;
  final Color phaseColor;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: phaseColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            phase.toUpperCase(),
            style: TextStyle(
              color: phaseColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'HeptaSlab',
              fontWeight: FontWeight.w600,
              fontSize: 22,
              color: colors.fg,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _Subhead extends StatelessWidget {
  const _Subhead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'HeptaSlab',
          fontWeight: FontWeight.w600,
          fontSize: 17,
          color: colors.fg,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Text(
      text,
      style: TextStyle(
        color: colors.fg,
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.45,
      ),
    );
  }
}

class _ExternalLink extends StatelessWidget {
  const _ExternalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: PhaseColors.work,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        child: Text(label),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.lead, required this.detail});

  final String lead;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: colors.mute,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: lead,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: detail),
                ],
              ),
              style: TextStyle(
                color: colors.fg,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseBullet extends StatelessWidget {
  const _PhaseBullet({
    required this.color,
    required this.label,
    required this.detail,
  });

  final Color color;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: detail),
                ],
              ),
              style: TextStyle(
                color: colors.fg,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _numbered(List<String> items) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _NumberedRow(index: i + 1, text: items[i]),
        ),
    ],
  );
}

class _NumberedRow extends StatelessWidget {
  const _NumberedRow({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 22,
          child: Text(
            '$index.',
            style: TextStyle(
              color: colors.mute,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: colors.fg,
              fontWeight: FontWeight.w500,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

Widget _bullets(List<String> items) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in items)
        Builder(
          builder: (context) {
            final colors = TimeItColors.of(context);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: colors.mute,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: colors.fg,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
    ],
  );
}

class _MiniStrip extends StatelessWidget {
  const _MiniStrip();

  @override
  Widget build(BuildContext context) {
    const chips = <(String, Color)>[
      ('R1 Standby', PhaseColors.standby),
      ('R1 Work', PhaseColors.work),
      ('R1 Rest', PhaseColors.rest),
      ('R2 Work', PhaseColors.work),
      ('R2 Rest', PhaseColors.rest),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final chip in chips)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: chip.$2,
              borderRadius: AppTheme.corners,
            ),
            child: Text(
              chip.$1,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}

class _Shot extends StatelessWidget {
  const _Shot({
    required this.asset,
    required this.caption,
    this.wide = false,
  });

  final String asset;
  final String caption;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 560 : 280),
            child: Material(
              color: colors.surface,
              shape: AppTheme.shape(side: BorderSide(color: colors.line)),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                asset,
                fit: BoxFit.fitWidth,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          caption,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.mute,
            fontWeight: FontWeight.w500,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
