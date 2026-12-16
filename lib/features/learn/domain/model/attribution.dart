/// The credit a Creative Commons Attribution clip obliges the app to show.
///
/// `CLAUDE.md` → Audio licensing requires the credit to reach app users, not
/// only whoever reads the repository, and to name the sound, its author, the
/// licence and a link back to the source. Those four fields are exactly what
/// this model carries; the Freesound id and the ear-check date stay in
/// `AUDIO_CREDITS.md`, which nothing reads at runtime.
///
/// A CC0 clip needs no credit, so it carries no `Attribution` at all rather
/// than an empty one.
class Attribution {
  const Attribution({
    required this.soundName,
    required this.author,
    required this.licence,
    required this.url,
  });

  /// The name the source gives the clip, e.g. `car.wav`.
  final String soundName;

  /// The Freesound username the clip must be credited to.
  final String author;

  /// The readable licence name, e.g. `Attribution`, as spelled by
  /// `AUDIO_CREDITS.md`.
  final String licence;

  /// The clip's page on Freesound, which the credit must link to.
  final String url;
}
