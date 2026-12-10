import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timeit_ds/timeit_ds.dart';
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
  bool _showBackToTop = false;

  final _startKey = GlobalKey();
  final _simpleKey = GlobalKey();
  final _advancedKey = GlobalKey();
  final _runKey = GlobalKey();
  final _soundsKey = GlobalKey();
  final _settingsKey = GlobalKey();
  final _installKey = GlobalKey();

  static const _showBackAfter = 120.0;

  GlobalKey _keyFor(String id) => switch (id) {
        'start' => _startKey,
        'simple' => _simpleKey,
        'advanced' => _advancedKey,
        'run' => _runKey,
        'sounds' => _soundsKey,
        'settings' => _settingsKey,
        'install' => _installKey,
        _ => _startKey,
      };

  Future<void> _jumpTo(GlobalKey key) async {
    // Wait a frame so the target exists (SingleChildScrollView builds all kids).
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final ctx = key.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  Future<void> _scrollToTop() async {
    if (!_scroll.hasClients) return;
    await _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final next = _scroll.offset >= _showBackAfter;
    if (next != _showBackToTop) {
      setState(() => _showBackToTop = next);
    }
  }

  Future<void> _openUrl(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      TimeItSnackbar.show(
        context: context,
        message: 'Could not open link.',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: const TimeItAppBar(title: 'User guide'),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sticky like docs `.jump-sticky` — sits above the scrolling body.
              _JumpSelect(
                onJump: (id) => _jumpTo(_keyFor(id)),
              ),
              Expanded(
                // Not a lazy ListView — section GlobalKeys must stay mounted
                // so the sticky dropdown can jump to any section.
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    32 + bottomInset + (_showBackToTop ? 64 : 0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      'Tap a timer to run it. Use the More (⋮) button on a timer '
                          'for its menu, or long-press the timer.',
                      'Drag a timer by its handle (≡, left side) to rearrange '
                          'your list.',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'TimeIt does not ship pre-built exercises. You create and '
                      'delete your own timers and sets.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/01-home',
                      themed: true,
                      caption:
                          'Home lists your timers. Tap one to run it; drag the handle to reorder.',
                    ),
                    const SizedBox(height: 14),
                    const _Subhead('Timer menu'),
                    const _Body(
                      'Press the More (⋮) button on a timer, or long-press the '
                      'timer, to open a menu right on top of it:',
                    ),
                    const SizedBox(height: 10),
                    _bullets(const [
                      'Edit timer — open the editor',
                      'Rename timer — change just the name (a blank name keeps the old one)',
                      'Duplicate timer — make a copy named “… copy”, placed directly under the original',
                      'Delete timer — remove it (asks first unless Delete without confirmation is on)',
                    ]),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/09-home-menu',
                      themed: true,
                      caption: 'The timer menu — Edit, Rename, Duplicate, Delete.',
                    ),
                    const SizedBox(height: 14),
                    const _Subhead('Rearranging timers'),
                    const _Body(
                      'Press and drag the handle on the left of a timer to move '
                      'it up or down. Your order is saved and kept: new timers '
                      'are added at the top, editing a timer leaves it where it '
                      'is, and a duplicate lands under its original.',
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
                    const SizedBox(height: 12),
                    const _Body(
                      'New phases start with sensible defaults: Standby 10 s, '
                      'Work 30 s and Rest 30 s. Change any of them with the '
                      'duration wheel. A new simple timer starts with that '
                      'stack and 8 rounds.',
                    ),
                    const SizedBox(height: 16),
                    const _Shot(
                      asset: 'assets/guide/05-editor-simple',
                      themed: true,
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
                      'Add rounds with the Add round button at the bottom right (the same floating button spot as New timer on Home); each round can differ from the others',
                      'Set Times (1–99) so that round’s stack runs that many times before the next round',
                      'Inside a round, use Add phase chips (Standby / Work / Rest)',
                      'Set each phase duration with the same min/sec wheels (or typed total seconds)',
                      'Drag to reorder phases within a round',
                      'Tap a round’s name to rename it (empty name falls back to Round 1, 2, 3…)',
                      'Drag rounds up or down to reorder them — untitled rounds renumber automatically',
                      'Duplicate or delete a round; rounds run in order from first to last',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'New rounds and phases use the same defaults as simple '
                      'timers (Standby 10 s, Work 30 s, Rest 30 s); a new '
                      'advanced timer starts with three rounds.',
                    ),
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
                      asset: 'assets/guide/06-editor-advanced',
                      themed: true,
                      caption:
                          'Advanced editor — rounds with Times, Add phase chips, and the Add round button.',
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
                      'Start of each phase — soft “do” beeps (0–5), then a louder longer confirm (do do do DOOOO)',
                      'End of each phase — the same pattern with end beeps + confirm',
                      'All rounds done — after the last phase confirm, a separate finish sound',
                    ]),
                    const SizedBox(height: 12),
                    const _Body(
                      'Each cue uses one of six tones: Blip, Pip, Chime, Buzz, '
                      'Chirp, or Pulse. Start/end use the short soft take; '
                      'confirm/finish use a longer, higher-intensity take. Pick '
                      'tones in Settings; changing a dropdown plays a preview '
                      'at that cue’s intensity. Turn Alert sounds off to '
                      'silence them. Vibrate on alert adds a haptic pulse on '
                      'the same cues and still works if alert sounds are off. '
                      'Lower music during workout is for other audio, '
                      'especially music — that stays quieter the whole time a '
                      'workout is running (pause/stop restores full volume); '
                      'leave it off and music/podcasts stay at full volume.',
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
                      asset: 'assets/guide/04-settings',
                      themed: true,
                      caption:
                          'Settings — appearance, sound tones, and timer preferences.',
                    ),
                    const SizedBox(height: 14),
                    const _Subhead('Sound'),
                    _bullets(const [
                      'Lower music during workout — for other audio, especially music, that is quieter while a workout is running; off keeps full volume',
                      'Alert sounds — master on/off for start, end, confirm, and finish cues',
                      'Start beeps — count 0–5, plus Start sound dropdown (six tones)',
                      'End beeps — count 0–5, plus End sound dropdown',
                      'Confirm sound — louder, longer cue after the beep train',
                      'Finish sound — louder, longer cue when the workout completes',
                      'Vibrate on alert — haptic pulse with start / end / confirm / finish cues',
                    ]),
                    const SizedBox(height: 14),
                    const _Subhead('Timers'),
                    _bullets(const [
                      'Keep screen on — while a workout is running or paused, don’t let the phone sleep (off by default)',
                      'Skip last rest — end after the last work; omit a trailing rest (on by default)',
                      'Delete without confirmation — Delete timer in the timer menu removes a timer immediately, without asking',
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
                ),
            ],
          ),
          if (_showBackToTop)
            Positioned(
              right: 20,
              bottom: 20 + bottomInset,
              child: _BackToTopButton(
                onPressed: () => unawaited(_scrollToTop()),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sticky “On this page” control — matches docs guide dropdown on narrow screens.
class _JumpSelect extends StatefulWidget {
  const _JumpSelect({required this.onJump});

  final Future<void> Function(String id) onJump;

  @override
  State<_JumpSelect> createState() => _JumpSelectState();
}

class _JumpSelectState extends State<_JumpSelect> {
  static const _sections = <(String id, String label)>[
    ('start', 'Start'),
    ('simple', 'Simple'),
    ('advanced', 'Advanced'),
    ('run', 'Run'),
    ('sounds', 'Sounds'),
    ('settings', 'Settings'),
    ('install', 'Install'),
  ];

  /// Bump to clear selection after jump (same as docs `selectedIndex = 0`).
  int _menuKey = 0;

  Future<void> _handleChange(String? id) async {
    if (id == null) return;
    await widget.onJump(id);
    if (!mounted) return;
    setState(() => _menuKey += 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);

    return Material(
      color: colors.surface,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            Text(
              'On this page',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: colors.mute,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey(_menuKey),
                isExpanded: true,
                initialValue: null,
                hint: Text(
                  'Jump to section',
                  style: TextStyle(
                    color: colors.fg,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: Color.lerp(colors.bg, colors.surface, 0.12),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppTheme.corners,
                    borderSide: BorderSide(color: colors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppTheme.corners,
                    borderSide: BorderSide(color: colors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppTheme.corners,
                    borderSide: BorderSide(
                      color: PhaseColors.work.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                ),
                icon: Icon(TimeItIcons.expandMore, color: colors.mute),
                dropdownColor: colors.surface,
                items: [
                  for (final s in _sections)
                    DropdownMenuItem(
                      value: s.$1,
                      child: Text(
                        s.$2,
                        style: TextStyle(
                          color: colors.fg,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                ],
                onChanged: (id) => unawaited(_handleChange(id)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches docs `.back-to-top` (fixed bottom-right).
///
/// Ink fill + white label + work border in **both** themes — same as the site.
/// Do not use theme `fg` for the fill (in Dark that is light text color).
class _BackToTopButton extends StatelessWidget {
  const _BackToTopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final semantic = TimeItColorSemantic.of(Theme.of(context).brightness);
    // Docs `--ink` / Foundations light fg — stable dark chrome, not theme fg.
    final ink = TimeItColorSemantic.light.fg;
    final label = TimeItColorSemantic.onChrome;
    final border = semantic.phaseWork;

    return Material(
      color: ink,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.28),
      shape: RoundedRectangleBorder(
        borderRadius: TimeItRadius.control,
        side: BorderSide(color: border, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        splashColor: semantic.pressOnAccent,
        highlightColor: semantic.hoverOnAccent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text(
            'Back to top',
            style: TimeItTypography.button.copyWith(
              color: label,
              fontWeight: TimeItTypography.weightBold,
              fontSize: 14,
              letterSpacing: 0.3,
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
    return TimeItTextLink(label: label, onPressed: onTap);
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
    this.themed = false,
  });

  /// Full asset path, or — when [themed] — the path without extension.
  final String asset;
  final String caption;
  final bool wide;

  /// Screens that change with the app theme ship as `<asset>-dark.png` and
  /// `<asset>-light.png`; the one matching the current theme is shown. Run
  /// screens use phase colors in both themes, so they stay a single file.
  final bool themed;

  /// Guide PNG pixel sizes (must match assets under assets/guide/).
  static const _portraitAspect = 1272 / 2752;
  static const _landscapeAspect = 2772 / 1272;

  /// Portrait phone short side (display width cap).
  static const _phoneShortSide = 280.0;

  /// Landscape max width — same idea as docs `.shot-wide` (~46rem).
  static const _wideMaxWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColors.of(context);
    final aspect = wide ? _landscapeAspect : _portraitAspect;
    final maxWidth = wide ? _wideMaxWidth : _phoneShortSide;
    final path = themed
        ? '$asset-${Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light'}.png'
        : asset;

    // Fit full frame in the available width (height from aspect) — like
    // docs `width: 100%; height: auto`. No horizontal clip on the right.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: AspectRatio(
              aspectRatio: aspect,
              child: Material(
                color: colors.surface,
                shape: AppTheme.shape(side: BorderSide(color: colors.line)),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  path,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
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
