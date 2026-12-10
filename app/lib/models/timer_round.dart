import 'package:uuid/uuid.dart';

import 'interval_step.dart';
import 'phase_type.dart';

/// One round in an advanced timer, with its own phase stack.
class TimerRound {
  TimerRound({
    String? id,
    this.name = '',
    List<IntervalStep>? steps,
    int repeats = 1,
  })  : id = id ?? const Uuid().v4(),
        steps = steps ??
            [
              IntervalStep(
                type: PhaseType.work,
                seconds: PhaseType.work.defaultSeconds,
              ),
              IntervalStep(
                type: PhaseType.rest,
                seconds: PhaseType.rest.defaultSeconds,
              ),
            ],
        repeats = repeats.clamp(1, 99);

  final String id;

  /// Optional label. Empty → UI shows “Round N” from list order.
  String name;

  List<IntervalStep> steps;

  /// How many times this round's phase stack runs before the next round (1–99).
  int repeats;

  List<IntervalStep> activeSteps() =>
      steps.where((s) => s.seconds > 0).toList();

  /// Display title — custom name when set, otherwise “Round [number]”.
  String displayName(int number) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Round $number';
    return trimmed;
  }

  TimerRound copy() => TimerRound(
        id: id,
        name: name,
        steps: steps.map((s) => s.copy()).toList(),
        repeats: repeats,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'steps': steps.map((s) => s.toJson()).toList(),
        'repeats': repeats,
      };

  factory TimerRound.fromJson(Map<String, dynamic> json) {
    final stepsJson = json['steps'] as List<dynamic>?;
    final rawRepeats = (json['repeats'] as num?)?.toInt() ?? 1;
    return TimerRound(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      steps: stepsJson
          ?.map((e) => IntervalStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      repeats: rawRepeats < 1 ? 1 : rawRepeats.clamp(1, 99),
    );
  }
}
