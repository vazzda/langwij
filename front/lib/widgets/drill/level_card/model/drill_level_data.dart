import 'package:langwij/entities/group/group.dart';

import '../../group_card/model/drill_group_card_data.dart';

/// What the card of a drill level shows: the tool the level is, its name,
/// its groups and, while the vocabulary segment the level requires is not
/// studied, the name of that segment.
class DrillLevelData {
  DrillLevelData({
    required this.toolKind,
    required this.name,
    required this.groups,
    required this.nameOfRequiredSegmentNotStudied,
  });

  final DrillToolKind toolKind;
  final String name;
  final List<DrillGroupCardData> groups;

  /// The name of the vocabulary segment the level requires, while the
  /// learner has not studied the vocabulary through it; null for a level
  /// that requires no segment and for one whose segment is studied.
  final String? nameOfRequiredSegmentNotStudied;
}
