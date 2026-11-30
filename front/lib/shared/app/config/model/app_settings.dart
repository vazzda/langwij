class AppSettings {
  const AppSettings({this.skipsCorrectAnswerCard = false});

  /// Whether a round goes straight to its next term after a correct answer,
  /// without showing the card that says so. It holds for every round.
  final bool skipsCorrectAnswerCard;
}
