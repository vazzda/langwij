import '../model/bug_report_detail.dart';

/// Builds the text of a report as it is filed: the comment of the reporter,
/// then the labelled lines of what was reported, then the version of the
/// app. The text is Markdown. Its labels are English, since the makers of
/// the app read them where the reports are filed, not in the app.
class BugReportDescriptionBuilderService {
  BugReportDescriptionBuilderService._();

  static const String _commentLabel = 'Comment';
  static const String _appVersionLabel = 'App version';
  static const String _labelSeparator = ': ';

  /// The gap between the comment and the labelled lines.
  static const String _paragraphBreak = '\n\n';

  /// A break that keeps two lines apart in Markdown: two spaces before the
  /// end of the line.
  static const String _markdownLineBreak = '  \n';

  /// The Markdown mark around a text that must show exactly as written.
  static const String _markdownVerbatimMark = '`';

  static String buildBugReportDescription({
    required String reporterComment,
    required List<BugReportDetail> bugReportDetails,
    required String appVersion,
  }) {
    final commentLine = _buildLabelledLine(_commentLabel, reporterComment);
    final detailLines = [
      for (final detail in bugReportDetails) _buildLineOfDetail(detail),
      _buildLabelledLine(_appVersionLabel, appVersion),
    ];
    return '$commentLine'
        '$_paragraphBreak'
        '${detailLines.join(_markdownLineBreak)}';
  }

  static String _buildLineOfDetail(BugReportDetail detail) {
    final text = detail.isTextShownVerbatim
        ? _markAsVerbatim(detail.reportDetailText)
        : detail.reportDetailText;
    return _buildLabelledLine(detail.reportDetailLabel, text);
  }

  static String _markAsVerbatim(String text) =>
      '$_markdownVerbatimMark$text$_markdownVerbatimMark';

  static String _buildLabelledLine(String label, String text) =>
      '$label$_labelSeparator$text';
}
