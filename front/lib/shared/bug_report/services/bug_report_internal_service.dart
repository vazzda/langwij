import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repository/app_version_repository.dart';
import '../repository/bug_report_repository.dart';
import '../repository/trello_bug_report_repository.dart';
import '../repository/trello_report_access_repository.dart';

class BugReportInternalService {
  static final trelloReportAccessRepository =
      Provider<TrelloReportAccessRepository>(
    (_) => TrelloReportAccessRepository(),
  );

  /// Where reports are filed: a list of a Trello board, reached with the
  /// access read from the access file bundled with the app.
  static final bugReportRepository =
      FutureProvider<BugReportRepository>((ref) async {
    final access = await ref
        .watch(trelloReportAccessRepository)
        .readTrelloReportAccess();
    return TrelloBugReportRepository(access: access);
  });

  static final appVersionRepository =
      Provider<AppVersionRepository>((_) => AppVersionRepository());
}
