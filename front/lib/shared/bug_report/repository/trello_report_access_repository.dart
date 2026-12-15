import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/trello_report_access.dart';

/// Reads the access to the Trello list from the access file bundled with
/// the app. Git ignores that file, so an app built on a machine without it
/// holds none, and the reading throws there.
class TrelloReportAccessRepository {
  static const String _accessFileAssetPath =
      'assets/data/trello_report_access.json';

  Future<TrelloReportAccess> readTrelloReportAccess() async {
    final accessFileText = await rootBundle.loadString(_accessFileAssetPath);
    return TrelloReportAccess.fromJson(
      jsonDecode(accessFileText) as Map<String, dynamic>,
    );
  }
}
