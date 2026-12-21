import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';

/// What the row of a drill group shows: the group, its name, the count of
/// its words, a preview of them and the stored record of the group, read
/// for the date of its last round.
class DrillGroupCardData {
  DrillGroupCardData({
    required this.group,
    required this.name,
    required this.cardCount,
    required this.words,
    this.progress,
  });

  final GroupModel group;
  final String name;
  final int cardCount;
  final List<String> words;
  final DeckProgress? progress;
}
