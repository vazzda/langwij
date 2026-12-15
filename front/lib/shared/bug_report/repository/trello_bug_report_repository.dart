import 'package:http/http.dart' as http;

import '../model/trello_report_access.dart';
import 'bug_report_repository.dart';

/// Files a report as a card in a list of a Trello board, through Trello's
/// API: the title of the report is the name of the card, its text is the
/// description of the card.
class TrelloBugReportRepository implements BugReportRepository {
  TrelloBugReportRepository({required TrelloReportAccess access})
      : _access = access;

  static const String _trelloApiHost = 'api.trello.com';
  static const String _cardCreationPath = '/1/cards';
  static const String _authorizationHeaderName = 'Authorization';
  static const String _listIdFieldName = 'idList';
  static const String _cardNameFieldName = 'name';
  static const String _cardDescriptionFieldName = 'desc';
  static const int _cardCreatedStatusCode = 200;

  /// How long Trello is waited for before the report counts as not filed.
  static const Duration _requestTimeout = Duration(seconds: 15);

  static final Uri _cardCreationUri = Uri.https(_trelloApiHost, _cardCreationPath);

  final TrelloReportAccess _access;

  @override
  Future<void> fileBugReport({
    required String bugReportTitle,
    required String bugReportDescription,
  }) async {
    if (!_access.isEveryValueGiven) {
      throw StateError('This build was given no access to the Trello list.');
    }

    final response = await http
        .post(
          _cardCreationUri,
          headers: {_authorizationHeaderName: _buildAuthorizationHeaderValue()},
          body: {
            _listIdFieldName: _access.trelloReportListId,
            _cardNameFieldName: bugReportTitle,
            _cardDescriptionFieldName: bugReportDescription,
          },
        )
        .timeout(_requestTimeout);

    if (response.statusCode != _cardCreatedStatusCode) {
      throw http.ClientException(
        'Trello refused the report with status ${response.statusCode}.',
        _cardCreationUri,
      );
    }
  }

  /// The key and the token in the form Trello reads them from the header.
  String _buildAuthorizationHeaderValue() {
    return 'OAuth oauth_consumer_key="${_access.trelloApiKey}", '
        'oauth_token="${_access.trelloApiToken}"';
  }
}
