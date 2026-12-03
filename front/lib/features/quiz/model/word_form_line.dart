import 'package:langwij/entities/dictionary/dictionary.dart';

/// One group of the forms of a word as it is shown in a table.
sealed class ShownFormGroup {
  const ShownFormGroup();
}

/// A group of one form.
final class ShownSingleForm extends ShownFormGroup {
  const ShownSingleForm({required this.groupName, required this.text});

  final FormGroupName groupName;
  final String text;
}

/// A group with a form for each of its slots, in the order of the slots. A
/// slot the word lacks is absent.
final class ShownFormRow extends ShownFormGroup {
  const ShownFormRow({required this.groupName, required this.textsBySlot});

  final FormGroupName groupName;
  final Map<FormSlotName, String> textsBySlot;
}

/// The gender forms of a word stored with them, by gender, the masculine
/// first.
final class ShownGenderForms extends ShownFormGroup {
  const ShownGenderForms({required this.textsByGender});

  final Map<GrammaticalGender, String> textsByGender;
}

/// The forms of one word, made ready for the term card, for the tables of
/// its forms and for the check of a typed answer.
class WordFormLine {
  const WordFormLine({
    required this.lineTexts,
    required this.isCut,
    required this.groups,
    required this.acceptedForms,
  });

  /// The line of forms as the term card shows it: the first forms of the
  /// word in the order of its set, a few at most. Empty when the word has
  /// nothing to show beside itself.
  final List<String> lineTexts;

  /// Whether the word holds more forms than [lineTexts] shows.
  final bool isCut;

  /// Every group of forms the word holds, in the order of its set; the
  /// sheet of forms shows each as a table.
  final List<ShownFormGroup> groups;

  /// Every shape of every form of the word; each is taken as a right answer
  /// when the word is typed.
  final Set<String> acceptedForms;

  bool get isShown => lineTexts.isNotEmpty;
}
