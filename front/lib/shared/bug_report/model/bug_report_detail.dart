/// One labelled line of a report: what the value is and the value itself,
/// as "Word" and the word reported.
class BugReportDetail {
  const BugReportDetail({
    required this.reportDetailLabel,
    required this.reportDetailText,
    this.isTextShownVerbatim = false,
  });

  /// What the value is. It is read by the makers of the app where the
  /// reports are filed, not in the app.
  final String reportDetailLabel;

  /// The value itself.
  final String reportDetailText;

  /// Whether the value is an identifier that must be read exactly as it is
  /// written, sign for sign, wherever the report is shown.
  final bool isTextShownVerbatim;
}
