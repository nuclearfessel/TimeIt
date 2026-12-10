enum PhaseType {
  standby,
  work,
  rest;

  String get label {
    switch (this) {
      case PhaseType.standby:
        return 'Standby';
      case PhaseType.work:
        return 'Work';
      case PhaseType.rest:
        return 'Rest';
    }
  }

  /// Duration given to a phase when the user adds it to a simple or advanced
  /// timer: standby 10s, work 30s, rest 30s.
  int get defaultSeconds {
    switch (this) {
      case PhaseType.standby:
        return 10;
      case PhaseType.work:
        return 30;
      case PhaseType.rest:
        return 30;
    }
  }

  static PhaseType fromName(String name) {
    return PhaseType.values.firstWhere(
      (v) => v.name == name,
      orElse: () => PhaseType.work,
    );
  }
}
