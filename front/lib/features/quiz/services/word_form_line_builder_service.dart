import 'package:langwij/entities/dictionary/dictionary.dart';

import '../model/word_form_line.dart';

/// Builds the forms of a word as a card shows them, from the forms its entry
/// holds and the scheme of its type.
class WordFormLineBuilderService {
  WordFormLineBuilderService._();

  /// Stands between the shapes of one form: "njim/njime".
  static const String _shapeSeparator = '/';

  /// Parts two words that share one entry: "to stay / to remain".
  static const String _wordAlternativeSeparator = ' / ';

  /// The forms of a word stored with its gender forms: the short line shows
  /// them all, in the order the entry gives them.
  static WordFormLine buildLineOfGenderForms(List<String> genderForms) {
    return WordFormLine(
      keyTexts: genderForms,
      groups: const [],
      acceptedForms: genderForms.toSet(),
    );
  }

  /// The forms of a word that holds [forms] of the set [scheme]; null when
  /// the word holds no forms or its type has no set.
  ///
  /// The short line is the word and, after it, the key forms of its type. A
  /// key form the word lacks is passed over, and so is one spelled like the
  /// word. A line that would hold the word alone is empty.
  static WordFormLine? buildLineOfForms({
    required String word,
    required WordForms? forms,
    required WordFormScheme? scheme,
  }) {
    if (forms == null || scheme == null) return null;

    final wordOnLine = _buildWordOnLine(word, scheme.wordPrefixLeftOut);
    final keyFormTexts = [
      for (final keyForm in scheme.keyForms)
        if (forms.shapesOf(keyForm) case final shapes?) _joinShapes(shapes),
    ].where((text) => text != wordOnLine).toList();

    return WordFormLine(
      keyTexts: keyFormTexts.isEmpty ? const [] : [wordOnLine, ...keyFormTexts],
      groups: _buildShownGroups(forms, scheme),
      acceptedForms: forms.allShapes.toSet(),
    );
  }

  /// The groups the word holds, in the order of the set, each form as one
  /// text.
  static List<ShownFormGroup> _buildShownGroups(
    WordForms forms,
    WordFormScheme scheme,
  ) {
    final shownGroups = <ShownFormGroup>[];
    for (final group in scheme.groups) {
      switch (forms.groupsByName[group.name]) {
        case SingleForm(:final shapes):
          shownGroups.add(
            ShownSingleForm(groupName: group.name, text: _joinShapes(shapes)),
          );
        case FormRow(:final shapesBySlot):
          shownGroups.add(
            ShownFormRow(
              groupName: group.name,
              textsBySlot: {
                for (final slot in group.slots)
                  if (shapesBySlot[slot] case final shapes?)
                    slot: _joinShapes(shapes),
              },
            ),
          );
        case null:
          break;
      }
    }
    return shownGroups;
  }

  static String _joinShapes(List<String> shapes) =>
      shapes.join(_shapeSeparator);

  /// The word as the short line shows it: each of the words of the entry
  /// without the prefix the scheme leaves out.
  static String _buildWordOnLine(String word, String? prefixLeftOut) {
    return word
        .split(_wordAlternativeSeparator)
        .map(
          (singleWord) =>
              prefixLeftOut != null && singleWord.startsWith(prefixLeftOut)
                  ? singleWord.substring(prefixLeftOut.length)
                  : singleWord,
        )
        .join(_shapeSeparator);
  }
}
