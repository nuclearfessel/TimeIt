import 'package:flutter_test/flutter_test.dart';
import 'package:timeit/models/interval_step.dart';
import 'package:timeit/models/phase_type.dart';
import 'package:timeit/models/timer_round.dart';
import 'package:timeit/models/workout_timer.dart';

void main() {
  test('simple timer expands standby, work, rest rounds', () {
    final timer = WorkoutTimer(
      name: 'Test',
      kind: TimerKind.simple,
      standbySeconds: 5,
      workSeconds: 10,
      restSeconds: 5,
      rounds: 2,
      simpleSteps: [
        IntervalStep(type: PhaseType.standby, seconds: 5),
        IntervalStep(type: PhaseType.work, seconds: 10),
        IntervalStep(type: PhaseType.rest, seconds: 5),
      ],
    );
    final steps = timer.expand();
    expect(steps.map((s) => s.type).toList(), [
      PhaseType.standby,
      PhaseType.work,
      PhaseType.rest,
      PhaseType.work,
    ]);
    expect(timer.totalSeconds(), 5 + 10 + 5 + 10);
    expect(
      timer.expand(skipLastRest: false).map((s) => s.type).toList(),
      [
        PhaseType.standby,
        PhaseType.work,
        PhaseType.rest,
        PhaseType.work,
        PhaseType.rest,
      ],
    );
  });

  test('simple timer can add extra phases in the stack', () {
    final timer = WorkoutTimer(
      name: 'Extra',
      kind: TimerKind.simple,
      rounds: 2,
      simpleSteps: [
        IntervalStep(type: PhaseType.work, seconds: 10),
        IntervalStep(type: PhaseType.rest, seconds: 5),
        IntervalStep(type: PhaseType.work, seconds: 8),
        IntervalStep(type: PhaseType.rest, seconds: 4),
      ],
    );
    final steps = timer.expand();
    expect(steps.map((s) => '${s.type.name}:${s.seconds}').toList(), [
      'work:10',
      'rest:5',
      'work:8',
      'rest:4',
      'work:10',
      'rest:5',
      'work:8',
    ]);
  });

  test('advanced timer runs each round stack in order', () {
    final timer = WorkoutTimer(
      name: 'Advanced',
      kind: TimerKind.advanced,
      advancedRounds: [
        TimerRound(
          steps: [
            IntervalStep(type: PhaseType.standby, seconds: 5),
            IntervalStep(type: PhaseType.work, seconds: 10),
          ],
        ),
        TimerRound(
          steps: [
            IntervalStep(type: PhaseType.work, seconds: 20),
            IntervalStep(type: PhaseType.rest, seconds: 8),
          ],
        ),
      ],
    );
    final steps = timer.expand();
    expect(steps.map((s) => s.type).toList(), [
      PhaseType.standby,
      PhaseType.work,
      PhaseType.work,
    ]);
    expect(timer.totalSeconds(), 5 + 10 + 20);
    expect(
      timer.expand(skipLastRest: false).map((s) => s.type).toList(),
      [
        PhaseType.standby,
        PhaseType.work,
        PhaseType.work,
        PhaseType.rest,
      ],
    );
    expect(timer.totalSeconds(skipLastRest: false), 5 + 10 + 20 + 8);
    expect(timer.advancedRoundCount, 2);
  });

  test('advanced round repeats run that stack before the next round', () {
    final timer = WorkoutTimer(
      name: 'Repeats',
      kind: TimerKind.advanced,
      advancedRounds: [
        TimerRound(
          steps: [IntervalStep(type: PhaseType.standby, seconds: 10)],
        ),
        TimerRound(
          repeats: 2,
          steps: [
            IntervalStep(type: PhaseType.work, seconds: 15),
            IntervalStep(type: PhaseType.rest, seconds: 30),
          ],
        ),
        TimerRound(
          steps: [
            IntervalStep(type: PhaseType.standby, seconds: 5),
            IntervalStep(type: PhaseType.work, seconds: 20),
            IntervalStep(type: PhaseType.rest, seconds: 10),
          ],
        ),
      ],
    );
    expect(
      timer.expand(skipLastRest: false).map((s) => '${s.type.name}:${s.seconds}').toList(),
      [
        'standby:10',
        'work:15',
        'rest:30',
        'work:15',
        'rest:30',
        'standby:5',
        'work:20',
        'rest:10',
      ],
    );
    expect(
      timer.expand().map((s) => '${s.type.name}:${s.seconds}').toList(),
      [
        'standby:10',
        'work:15',
        'rest:30',
        'work:15',
        'rest:30',
        'standby:5',
        'work:20',
      ],
    );
    final roundTrip = WorkoutTimer.fromJson(timer.toJson());
    expect(roundTrip.advancedRounds[1].repeats, 2);
    expect(roundTrip.advancedRounds[0].repeats, 1);
  });

  test('reordering advanced rounds changes run order and renumbers by index', () {
    final timer = WorkoutTimer.newAdvanced();
    expect(timer.advancedRounds.length, 3);
    final firstBefore = timer.advancedRounds.first.steps.first.type;
    final moved = timer.advancedRounds.removeAt(0);
    timer.advancedRounds.add(moved);
    final steps = timer.expand();
    expect(steps.first.type, isNot(firstBefore));
    expect(timer.advancedRounds.last.steps.first.type, firstBefore);
  });

  test('legacy steps and cycles migrate into identical rounds', () {
    final timer = WorkoutTimer.fromJson({
      'name': 'Legacy',
      'kind': 'advanced',
      'cycles': 2,
      'steps': [
        {'type': 'work', 'seconds': 30},
        {'type': 'rest', 'seconds': 10},
      ],
    });
    expect(timer.advancedRounds.length, 2);
    expect(timer.expand().length, 3);
    expect(timer.expand().map((s) => s.type).toList(), [
      PhaseType.work,
      PhaseType.rest,
      PhaseType.work,
    ]);
    expect(timer.expand(skipLastRest: false).length, 4);
  });
}
