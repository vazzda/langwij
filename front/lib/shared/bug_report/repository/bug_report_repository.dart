/// Files reports of faults where the makers of the app read them.
abstract interface class BugReportRepository {
  /// Files one report under [bugReportTitle] with the text
  /// [bugReportDescription], which is Markdown. Throws when the report
  /// could not be filed.
  Future<void> fileBugReport({
    required String bugReportTitle,
    required String bugReportDescription,
  });
}
