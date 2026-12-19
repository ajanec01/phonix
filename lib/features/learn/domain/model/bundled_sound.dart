part of 'sound.dart';

/// A [Sound] shipped inside the app bundle, so it plays with no network.
///
/// Every Phase 1 clip is one of these. The [path] is the asset key the audio
/// layer loads; the per-aspect maps in `data/repository/` are where those
/// paths are declared.
final class BundledSound extends Sound {
  const BundledSound({required this.path, super.attribution});

  /// The bundled asset path, e.g. `assets/sounds/aspect4/carfamily_car.mp3`.
  final String path;
}
