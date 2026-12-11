# Parity tools

Kept for reference after the Flutter app (`app/`) was removed at the native cutover.

- `gen_vectors.dart` and `engine_timeline_probe_test.dart` generate the golden vectors from the
  Dart models. They need the Flutter source, which now lives only at git tag `flutter-final`
  (branch `flutter-legacy`): check it out into a worktree and run them there. The generated
  output (`ParityVectors.kt`, `engine-timeline-flutter.txt`) is committed, so the native tests
  do not need Flutter.
- `compare_android.py` builds Flutter | native Android | diff sheets from emulator captures.
- `compare_ios.py` builds Flutter | native Android | native iOS sheets from the CI artifact
  `ios-simulator-screenshots`.