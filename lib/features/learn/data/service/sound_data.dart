import '../../domain/model/attribution.dart';

/// One sound exactly as a [SoundService] holds it: where the clip is, and the
/// credit its licence obliges the app to show, if there is one.
///
/// This is the whole of what a source knows about a sound, which is why
/// [SoundService] has a single method returning it rather than one method per
/// field: a source that can answer "where is this clip?" can always answer
/// "who must it credit?" in the same breath, and splitting the two only made
/// callers re-join what the source already had together.
///
/// A record, not a class: it carries no behaviour and is not a domain model.
/// Turning it into a [Sound] is `SoundRepository`'s job, and that is the only
/// form the rest of the app ever sees.
///
/// `attribution` is `null` for a CC0 clip, which needs no credit. It never
/// means "not known yet" — a source that has the clip knows whether it is
/// credited.
typedef SoundData = ({String path, Attribution? attribution});
