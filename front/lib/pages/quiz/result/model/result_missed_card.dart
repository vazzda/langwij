import 'package:langwij/entities/group/group.dart';

/// A card of the round that was answered wrong at least once, with every
/// answer typed wrong for it, in the order typed. A round whose answers
/// are picked keeps no text of a wrong pick, so its missed cards hold no
/// typed answers.
class ResultMissedCard {
  const ResultMissedCard({
    required this.card,
    required this.typedAnswers,
  });

  final CardModel card;
  final List<String> typedAnswers;
}
