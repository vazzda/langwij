/// How far one deck moved forward in a round, as the result of the round
/// shows it: the share the round counted for, where it stands now and by
/// how much it rose.
sealed class DeckProgressGain {
  const DeckProgressGain({
    required this.deckName,
    required this.endPercent,
    required this.gainedPercent,
  });

  /// The name the deck is shown under.
  final String deckName;

  /// Where the share stands after the round, 0 to 100.
  final double endPercent;

  /// How many whole points the round added to the share: at least one, and
  /// none only for a share that picking can lift no further.
  final int gainedPercent;
}

/// The gain of a deck that was being studied: its studied share rose.
final class StudiedShareGain extends DeckProgressGain {
  const StudiedShareGain({
    required super.deckName,
    required super.endPercent,
    required super.gainedPercent,
  });
}

/// A deck that was being studied by picking and whose studied share the
/// round did not move: every term the round asked stood already as high as
/// picking can lift a term. Its share can rise further by typing only.
final class StudiedShareHeldAtPickLimit extends DeckProgressGain {
  const StudiedShareHeldAtPickLimit({
    required super.deckName,
    required super.endPercent,
  }) : super(gainedPercent: 0);
}

/// The gain of a fully studied deck: its practice share rose. A round that
/// finishes the practice leaves the share full here, and the count below
/// holds the practice it finished.
final class PracticeShareGain extends DeckProgressGain {
  const PracticeShareGain({
    required super.deckName,
    required super.endPercent,
    required super.gainedPercent,
    required this.finishedPracticeCount,
  });

  /// How many practices the deck has finished, the round's own among them.
  final int finishedPracticeCount;
}
