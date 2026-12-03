import 'form_names.dart';
import 'part_of_speech.dart';

/// One group of the forms a type of word holds: a single form, or a row with
/// one form for each of its slots.
class FormGroupScheme {
  const FormGroupScheme({
    required this.name,
    required this.slots,
    required this.dropsRepeats,
  });

  static const String _nameJsonKey = 'group';
  static const String _slotsJsonKey = 'slots';
  static const String _dropsRepeatsJsonKey = 'dropsRepeats';

  final FormGroupName name;

  /// The slots of a row, in the order they are shown; empty for a group of
  /// one form.
  final List<FormSlotName> slots;

  /// Whether the group leaves out, on the line of forms, a form the line
  /// shows already.
  final bool dropsRepeats;

  bool get isRow => slots.isNotEmpty;

  factory FormGroupScheme.fromJson(Map<String, dynamic> json) =>
      FormGroupScheme(
        name: FormGroupName.values.byName(json[_nameJsonKey] as String),
        slots: [
          for (final slotName in json[_slotsJsonKey] as List<dynamic>? ?? const [])
            FormSlotName.values.byName(slotName as String),
        ],
        dropsRepeats: json[_dropsRepeatsJsonKey] as bool? ?? false,
      );
}

/// The forms one type of word holds in one language, and how they read as
/// the line of forms.
class WordFormScheme {
  const WordFormScheme({
    required this.leadsWithWord,
    required this.groups,
    this.wordPrefixLeftOut,
  });

  static const String _leadsWithWordJsonKey = 'leadsWithWord';
  static const String _wordPrefixLeftOutJsonKey = 'wordPrefixLeftOut';
  static const String _groupsJsonKey = 'groups';

  /// Whether the line of forms begins with the word itself.
  final bool leadsWithWord;

  /// What the word loses at its start when it leads the line, as the "to "
  /// of an English verb; null when it loses nothing.
  final String? wordPrefixLeftOut;

  /// The groups in the order they are shown.
  final List<FormGroupScheme> groups;

  factory WordFormScheme.fromJson(Map<String, dynamic> json) => WordFormScheme(
        leadsWithWord: json[_leadsWithWordJsonKey] as bool,
        wordPrefixLeftOut: json[_wordPrefixLeftOutJsonKey] as String?,
        groups: [
          for (final groupJson in json[_groupsJsonKey] as List<dynamic>)
            FormGroupScheme.fromJson(groupJson as Map<String, dynamic>),
        ],
      );

  /// The schemes of one language by type of word, read from that language's
  /// block of the file of sets.
  static Map<PartOfSpeech, WordFormScheme> schemesByPosFromJson(
    Map<String, dynamic> languageJson,
  ) {
    return {
      for (final typeEntry in languageJson.entries)
        PartOfSpeech.values.byName(typeEntry.key): WordFormScheme.fromJson(
          typeEntry.value as Map<String, dynamic>,
        ),
    };
  }
}
