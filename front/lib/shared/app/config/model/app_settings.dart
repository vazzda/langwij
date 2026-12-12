class AppSettings {
  const AppSettings({
    this.skipsCorrectAnswerCard = false,
    this.asksPerfectiveVerbOfPair = true,
  });

  /// Whether a round goes straight to its next term after a correct answer,
  /// without showing the card that says so. It holds for every round.
  final bool skipsCorrectAnswerCard;

  /// Whether a round that has a pair of verbs typed asks for both of them,
  /// the imperfective and the perfective. When it does not, the
  /// imperfective verb alone is asked.
  final bool asksPerfectiveVerbOfPair;
}
