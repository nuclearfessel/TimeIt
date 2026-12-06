/// Shared palette of alert beep sounds for start, end, confirm, and finish cues.
enum AlertTone {
  blip,
  pip,
  chime,
  buzz,
  chirp,
  pulse;

  String get label => switch (this) {
        AlertTone.blip => 'Blip',
        AlertTone.pip => 'Pip',
        AlertTone.chime => 'Chime',
        AlertTone.buzz => 'Buzz',
        AlertTone.chirp => 'Chirp',
        AlertTone.pulse => 'Pulse',
      };

  /// Short soft asset for start/end beep trains ("do").
  String get assetPath => switch (this) {
        AlertTone.blip => 'sounds/tone_blip.wav',
        AlertTone.pip => 'sounds/tone_pip.wav',
        AlertTone.chime => 'sounds/tone_chime.wav',
        AlertTone.buzz => 'sounds/tone_buzz.wav',
        AlertTone.chirp => 'sounds/tone_chirp.wav',
        AlertTone.pulse => 'sounds/tone_pulse.wav',
      };

  /// Longer louder asset for confirm/finish ("DOOOO").
  String get emphasisAssetPath => switch (this) {
        AlertTone.blip => 'sounds/tone_blip_emphasis.wav',
        AlertTone.pip => 'sounds/tone_pip_emphasis.wav',
        AlertTone.chime => 'sounds/tone_chime_emphasis.wav',
        AlertTone.buzz => 'sounds/tone_buzz_emphasis.wav',
        AlertTone.chirp => 'sounds/tone_chirp_emphasis.wav',
        AlertTone.pulse => 'sounds/tone_pulse_emphasis.wav',
      };

  String assetPathFor({required bool emphasis}) =>
      emphasis ? emphasisAssetPath : assetPath;

  static AlertTone fromName(String? name, {required AlertTone fallback}) {
    return AlertTone.values.firstWhere(
      (v) => v.name == name,
      orElse: () => fallback,
    );
  }
}
