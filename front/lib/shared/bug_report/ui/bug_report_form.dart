import 'package:flessel/flessel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/l10n/app_localizations.dart';
import '../model/bug_report_subject.dart';
import '../services/bug_report_service.dart';
import 'bug_report_send_failure_note.dart';

/// The form of a report on [subject], the content of the report sheet: the
/// line that says what is reported, the comment of the reporter, and the
/// buttons that cancel and send.
///
/// While a report is being sent the comment and the buttons are disabled.
/// A report that was sent closes the sheet with true. A report that could
/// not be sent leaves the sheet open with the comment as typed and shows
/// the failure note; it can be sent again.
class LangwijBugReportForm extends ConsumerStatefulWidget {
  const LangwijBugReportForm({super.key, required this.subject});

  final BugReportSubject subject;

  @override
  ConsumerState<LangwijBugReportForm> createState() =>
      _LangwijBugReportFormState();
}

class _LangwijBugReportFormState extends ConsumerState<LangwijBugReportForm> {
  static const int _commentMinLines = 3;
  static const int _commentMaxLines = 4;

  final _commentController = TextEditingController();
  bool _isSending = false;
  bool _hasSendingFailed = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.subject.headingShownInForm,
          style: FlesselFonts.contentBodyAccent.copyWith(color: t.fg),
        ),
        const FlesselGap.m(),
        FlesselTextInput(
          controller: _commentController,
          hint: l10n.bugReport_messagePlaceholder,
          maxLines: _commentMaxLines,
          minLines: _commentMinLines,
          keyboardType: TextInputType.multiline,
          enabled: !_isSending,
        ),
        if (_hasSendingFailed) ...[
          const FlesselGap.m(),
          const LangwijBugReportSendFailureNote(),
        ],
        const FlesselGap.l(),
        Row(
          children: [
            Expanded(child: _buildCancelButton(l10n)),
            const FlesselGap.m(),
            Expanded(child: _buildSubmitButton(l10n)),
          ],
        ),
      ],
    );
  }

  /// The button that closes the sheet with nothing sent.
  Widget _buildCancelButton(AppLocalizations l10n) {
    return FlesselButton(
      label: l10n.cancel,
      onPressed: _isSending ? null : () => Navigator.of(context).pop(),
    );
  }

  /// The button that sends the report.
  Widget _buildSubmitButton(AppLocalizations l10n) {
    return FlesselButton(
      variant: FlesselVariant.accent,
      label: l10n.bugReport_submit,
      onPressed: _isSending ? null : _sendReportAndCloseSheetWhenSent,
    );
  }

  /// Sends the report with the comment as typed. A report that was sent
  /// closes the sheet with true; one that was not shows the failure note
  /// and leaves the form ready to send again.
  Future<void> _sendReportAndCloseSheetWhenSent() async {
    final navigator = Navigator.of(context);
    setState(() {
      _isSending = true;
      _hasSendingFailed = false;
    });

    final isReportSent = await ref.read(BugReportService.instance).sendBugReport(
          subject: widget.subject,
          reporterComment: _commentController.text.trim(),
        );
    if (!mounted) return;

    if (isReportSent) {
      navigator.pop(true);
      return;
    }
    setState(() {
      _isSending = false;
      _hasSendingFailed = true;
    });
  }
}
