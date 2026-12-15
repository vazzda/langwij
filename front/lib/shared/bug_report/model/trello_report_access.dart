/// The access to the Trello list that reports are filed in: the key and
/// the token of the Trello account, and the id of the list.
class TrelloReportAccess {
  const TrelloReportAccess({
    required this.trelloApiKey,
    required this.trelloApiToken,
    required this.trelloReportListId,
  });

  /// The access as the access file holds it. A value the file lacks is
  /// empty.
  factory TrelloReportAccess.fromJson(Map<String, dynamic> json) {
    return TrelloReportAccess(
      trelloApiKey: _readValueOrEmpty(json, _apiKeyJsonName),
      trelloApiToken: _readValueOrEmpty(json, _apiTokenJsonName),
      trelloReportListId: _readValueOrEmpty(json, _reportListIdJsonName),
    );
  }

  static const String _apiKeyJsonName = 'TRELLO_REPORT_API_KEY';
  static const String _apiTokenJsonName = 'TRELLO_REPORT_API_TOKEN';
  static const String _reportListIdJsonName = 'TRELLO_REPORT_LIST_ID';

  final String trelloApiKey;
  final String trelloApiToken;
  final String trelloReportListId;

  /// Whether every value is given; a report can be filed only then.
  bool get isEveryValueGiven =>
      trelloApiKey.isNotEmpty &&
      trelloApiToken.isNotEmpty &&
      trelloReportListId.isNotEmpty;

  static String _readValueOrEmpty(Map<String, dynamic> json, String name) =>
      json[name] as String? ?? '';
}
