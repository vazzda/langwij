import 'plan_note.dart';

class LanguageEntry {
  const LanguageEntry({
    required this.code,
    required this.labelKey,
    required this.isPublic,
    required this.humanVerified,
    required this.isAiGenerated,
    this.nativeNote,
  });

  final String code;
  final String labelKey;

  /// Whether the language is offered to every learner; a language that is
  /// not public is listed only while developer mode is on.
  final bool isPublic;
  final int humanVerified;

  /// Whether the language is listed among the AI generated ones, apart from
  /// the languages offered without that warning.
  final bool isAiGenerated;

  /// The note for those who speak this language, or none.
  final PlanNote? nativeNote;
}
