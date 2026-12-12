class ProgressConstants {
  ProgressConstants._();

  /// The points one term adds in a round when it is answered right at the
  /// first try: by picking among offered answers, and by typing. While its
  /// deck is being studied they go to the term's own studied value; once
  /// the deck is fully studied they go to the practice of the deck.
  static const int termPickIncrement = 10;
  static const int termWriteIncrement = 25;

  /// The share of those points a term adds when it was answered wrong at
  /// least once in the round.
  static const double wrongAnswerShareOfTermPoints = 0.5;

  /// How far picking can lift the studied value of a term.
  static const int coveragePickCap = 50;

  static const int coverageMax = 100;

  /// The studied value of a term no round has asked yet: it has no stored
  /// value and is not studied at all.
  static const double studiedValueOfTermNeverAsked = 0.0;

  static const int practiceMax = 100;
  static const double practiceDecayPerDay = 5.0;
  static const double practiceDecayFloor = 5.0;

  static const double capNativeShown = 20.0;
  static const double capTargetShown = 40.0;
  static const double capWrite = 80.0;
  static const double baseContribution = 10.0;
}
