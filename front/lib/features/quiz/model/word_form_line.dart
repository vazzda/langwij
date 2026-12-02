import 'package:langwij/entities/dictionary/dictionary.dart';

/// One group of the forms of a word as it is shown in a table.
sealed class ShownFormGroup {
  const ShownFormGroup({required this.groupName});

  final FormGroupName groupName;

  /// Every text the group shows.
  Iterable<String> get texts;
}

/// A group of one form.
final class ShownSingleForm extends ShownFormGroup {
  const ShownSingleForm({required super.groupName, required this.text});

  final String text;

  @override
  Iterable<String> get texts => [text];
}

/// A group with a form for each of its slots, in the order of the slots. A
/// slot the word lacks is absent.
final class ShownFormRow extends ShownFormGroup {
  const ShownFormRow({required super.groupName, required this.textsBySlot});

  final Map<FormSlotName, String> textsBySlot;

  @override
  Iterable<String> get texts => textsBySlot.values;
}

/// The forms of one word, made ready for the term card, for the table of
/// its forms and for the check of a typed answer.
class WordFormLine {
  const WordFormLine({
    required this.keyTexts,
    required this.groups,
    required this.acceptedForms,
  });

  /// The short line: the word and its key forms, three texts at most. Empty
  /// when the word has nothing to show beside itself.
  final List<String> keyTexts;

  /// Every group of forms the word holds, in the order of its set; empty
  /// for a word whose short line shows all it has.
  final List<ShownFormGroup> groups;

  /// Every shape of every form of the word; each is taken as a right answer
  /// when the word is typed.
  final Set<String> acceptedForms;

  bool get isShown => keyTexts.isNotEmpty;

  /// Whether the word holds a form the short line does not show.
  bool get hasMoreThanKeyTexts =>
      isShown &&
      groups.any((group) => group.texts.any((text) => !keyTexts.contains(text)));
}
