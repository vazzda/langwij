import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/bug_report_subject.dart';
import 'bug_report_description_builder_service.dart';
import 'bug_report_internal_service.dart';

/// Sends reports of faults to the makers of the app. Nothing is stored in
/// the app: a report that could not be sent is lost unless it is sent again.
class BugReportService {
  BugReportService(this._ref);
  final Ref _ref;

  static final instance = Provider((ref) => BugReportService(ref));

  /// Sends a report on [subject] with [reporterComment]. True when the
  /// report was filed; false when it was not, whatever the reason: no
  /// network, a refusal, or an app built without the access file.
  Future<bool> sendBugReport({
    required BugReportSubject subject,
    required String reporterComment,
  }) async {
    try {
      final appVersion = await _ref
          .read(BugReportInternalService.appVersionRepository)
          .readVersionWithBuildNumber();
      final bugReportRepository =
          await _ref.read(BugReportInternalService.bugReportRepository.future);
      await bugReportRepository.fileBugReport(
        bugReportTitle: subject.bugReportTitle,
        bugReportDescription:
            BugReportDescriptionBuilderService.buildBugReportDescription(
          reporterComment: reporterComment,
          bugReportDetails: subject.bugReportDetails,
          appVersion: appVersion,
        ),
      );
      return true;
    } catch (error) {
      debugPrint('BugReportService.sendBugReport failed: $error');
      return false;
    }
  }
}
