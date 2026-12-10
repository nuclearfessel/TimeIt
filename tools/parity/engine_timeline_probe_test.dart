// Oracle probe: prints the cue timeline of the shipping Flutter TimerEngine in
// real time (~6 s). To run, copy into app/test/ and run
//   flutter test test/engine_timeline_probe_test.dart
// then delete the copy. Output of the last run: engine-timeline-flutter.txt.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timeit/models/interval_step.dart';
import 'package:timeit/models/phase_type.dart';
import 'package:timeit/services/cue_audio.dart';
import 'package:timeit/services/settings_store.dart';
import 'package:timeit/services/timer_engine.dart';

/// Records cue kinds with elapsed ms; the real train pacing runs unchanged.
class _Rec extends CueAudio {
  _Rec(SettingsStore s, this.sw) : super(settings: s);
  final Stopwatch sw;
  final events = <String>[];

  @override
  Future<void> play(CueKind kind) async {
    events.add('${sw.elapsedMilliseconds}:${kind.name}');
  }

  @override
  Future<void> setWorkoutActive(bool active) async {
    events.add('${sw.elapsedMilliseconds}:duck:$active');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final channel in const [
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      MethodChannel(channel),
      (call) async => null,
    );
  }

  test('probe: engine cue timeline, default settings', () async {
    final settings = SettingsStore();
    final sw = Stopwatch()..start();
    final audio = _Rec(settings, sw);
    final engine = TimerEngine(settings: settings, audio: audio);
    engine.load([
      IntervalStep(type: PhaseType.work, seconds: 5),
      IntervalStep(type: PhaseType.rest, seconds: 4),
    ]);
    engine.start();
    await Future<void>.delayed(const Duration(milliseconds: 6100));
    // ignore: avoid_print
    print('TIMELINE ${audio.events.join(' ')}');
    engine.stop();
    engine.dispose();
  });
}
