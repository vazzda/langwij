import 'bug_report_detail.dart';

/// What a report of a fault is about: the title it is filed under, the
/// line the form shows to the reporter, and the labelled lines that tell
/// the makers of the app what exactly was reported.
class BugReportSubject {
  const BugReportSubject({
    required this.bugReportTitle,
    required this.headingShownInForm,
    required this.bugReportDetails,
  });

  /// The title the report is filed under.
  final String bugReportTitle;

  /// The line the form shows above the comment, so the reporter sees what
  /// the report is about.
  final String headingShownInForm;

  /// The labelled lines of the report, in the order they are filed in.
  final List<BugReportDetail> bugReportDetails;
}
