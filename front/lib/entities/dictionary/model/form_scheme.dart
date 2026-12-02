import 'form_names.dart';
import 'part_of_speech.dart';

/// One group of the forms a type of word holds: a single form, or a row with
/// one form for each of its slots.
class FormGroupScheme {
  const FormGroupScheme({required this.name, required this.slots});

  static const String _nameJsonKey = 'group';
  static const String _slotsJsonKey = 'slots';

  final FormGroupName name;

  /// The slots of a row, in the order they are shown; empty for a group of
  /// one form.
  final List<FormSlotName> slots;

  bool get isRow => slots.isNotEmpty;

  factory FormGroupScheme.fromJson(Map<String, dynamic> json) =>
      FormGroupScheme(
        name: FormGroupName.values.byName(json[_nameJsonKey] as String),
        slots: [
          for (final slotName in json[_slotsJsonKey] as List<dynamic>? ?? const [])
            FormSlotName.values.byName(slotName as String),
        ],
      );
}

/// Names one form of a set: the form of a group of one form, or the form of
/// one slot of a row.
class FormReference {
  const FormReference({required this.groupName, this.slotName});

  /// Stands between the group and the slot where the file names both:
  /// "cases.gen".
  static const String _groupSlotSeparator = '.';

  final FormGroupName groupName;

  /// The slot of a row; null for the form of a group of one form.
  final FormSlotName? slotName;

  factory FormReference.parse(String text) {
    final separatorIndex = text.indexOf(_groupSlotSeparator);
    if (separatorIndex < 0) {
      return FormReference(groupName: FormGroupName.values.byName(text));
    }
    return FormReference(
      groupName: FormGroupName.values.byName(text.substring(0, separatorIndex)),
      slotName: FormSlotName.values.byName(
        text.substring(separatorIndex + _groupSlotSeparator.length),
      ),
    );
  }
}

/// The forms one type of word holds in one language, and which of them the
/// short line of the term card shows.
class WordFormScheme {
  const WordFormScheme({
    required this.keyForms,
    required this.groups,
    this.wordPrefixLeftOut,
  });

  static const String _keyFormsJsonKey = 'keyForms';
  static const String _wordPrefixLeftOutJsonKey = 'wordPrefixLeftOut';
  static const String _groupsJsonKey = 'groups';

  /// The forms the short line shows after the word itself, in their order.
  final List<FormReference> keyForms;

  /// What the word loses at its start on the short line, as the "to " of an
  /// English verb; null when it loses nothing.
  final String? wordPrefixLeftOut;

  /// The groups in the order they are shown.
  final List<FormGroupScheme> groups;

  factory WordFormScheme.fromJson(Map<String, dynamic> json) => WordFormScheme(
        keyForms: [
          for (final reference in json[_keyFormsJsonKey] as List<dynamic>)
            FormReference.parse(reference as String),
        ],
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
