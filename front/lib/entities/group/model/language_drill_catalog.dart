import 'drill_tool_kind.dart';
import 'group_model.dart';

/// The drills of one language, as its drills file holds them: the drill
/// groups and, for each tool that has one, the vocabulary segment the tool
/// requires: the one the learner is to study before the tool.
class LanguageDrillCatalog {
  const LanguageDrillCatalog({
    required this.groups,
    required this.requiredSegmentIdByToolKind,
  });

  /// The catalog of a language that has no drills.
  static const LanguageDrillCatalog empty = LanguageDrillCatalog(
    groups: [],
    requiredSegmentIdByToolKind: {},
  );

  static const String _groupsJsonKey = 'groups';
  static const String _requiredSegmentByToolJsonKey = 'requiredSegmentByTool';

  /// The drill groups of the language, in the order of its file.
  final List<GroupModel> groups;

  /// The id of the vocabulary segment each tool requires, by the tool. A
  /// tool that requires none has no entry.
  final Map<DrillToolKind, String> requiredSegmentIdByToolKind;

  /// The drill groups the tool [toolKind] is built from, in the order of
  /// the file: the groups of endings for the conjugations, the groups of
  /// adjectives for the agreement.
  List<GroupModel> groupsOfToolKind(DrillToolKind toolKind) {
    return switch (toolKind) {
      DrillToolKind.conjugations =>
        groups.where((group) => group.type == GroupType.endings).toList(),
      DrillToolKind.agreement => groups
          .where((group) => group.category == GroupCategory.adjective)
          .toList(),
    };
  }

  factory LanguageDrillCatalog.fromJson(Map<String, dynamic> json) {
    return LanguageDrillCatalog(
      groups: _parseGroups(json),
      requiredSegmentIdByToolKind: _parseRequiredSegmentIdByToolKind(json),
    );
  }

  static List<GroupModel> _parseGroups(Map<String, dynamic> json) {
    final groupsJson = json[_groupsJsonKey] as List<dynamic>;
    return groupsJson
        .map(
          (groupJson) => GroupModel.fromJson(groupJson as Map<String, dynamic>),
        )
        .toList();
  }

  /// A file that names no required segments gives none.
  static Map<DrillToolKind, String> _parseRequiredSegmentIdByToolKind(
    Map<String, dynamic> json,
  ) {
    final requiredSegmentByToolJson =
        json[_requiredSegmentByToolJsonKey] as Map<String, dynamic>? ??
            const {};
    return requiredSegmentByToolJson.map(
      (toolKindName, segmentId) => MapEntry(
        DrillToolKind.values.byName(toolKindName),
        segmentId as String,
      ),
    );
  }
}
