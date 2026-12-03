import 'package:langwij/entities/dictionary/dictionary.dart';

import '../model/word_form_line.dart';

/// Builds the forms of a word as a card shows them, from the forms its entry
/// holds and the scheme of its type.
class WordFormLineBuilderService {
  WordFormLineBuilderService._();

  /// How many words the line of forms shows at most.
  static const int _maxTextsOnLine = 6;

  /// Stands between the shapes of one form: "njim/njime".
  static const String _shapeSeparator = '/';

  /// Parts two words that share one entry: "to stay / to remain".
  static const String _wordAlternativeSeparator = ' / ';

  /// The forms of a word stored with its gender forms. [genderForms] holds
  /// them in the order of the genders, the masculine first; the line shows
  /// them all.
  static WordFormLine buildLineOfGenderForms(List<String> genderForms) {
    return WordFormLine(
      lineTexts: genderForms,
      isCut: false,
      groups: [
        ShownGenderForms(
          textsByGender: {
            for (final (formIndex, form) in genderForms.indexed)
              GrammaticalGender.values[formIndex]: form,
          },
        ),
      ],
      acceptedForms: genderForms.toSet(),
    );
  }

  /// The forms of a word that holds [forms] of the set [scheme]; null when
  /// the word holds no forms or its type has no set.
  ///
  /// The line lists the forms in the order of the groups and their slots,
  /// with the word itself in front where the scheme says so. A group that
  /// drops repeats leaves out a form the line shows already. The line is
  /// cut after [_maxTextsOnLine] words. A line that would hold the word
  /// alone is empty.
  static WordFormLine? buildLineOfForms({
    required String word,
    required WordForms? forms,
    required WordFormScheme? scheme,
  }) {
    if (forms == null || scheme == null) return null;

    final wordOnLine = _buildWordOnLine(word, scheme.wordPrefixLeftOut);
    final allTexts = <String>[if (scheme.leadsWithWord) wordOnLine];
    final shownGroups = <ShownFormGroup>[];
    for (final group in scheme.groups) {
      final shownGroup = _buildShownGroup(group, forms.groupsByName[group.name]);
      if (shownGroup == null) continue;
      shownGroups.add(shownGroup);
      for (final text in _textsOf(shownGroup)) {
        if (group.dropsRepeats && allTexts.contains(text)) continue;
        allTexts.add(text);
      }
    }

    final holdsWordAlone = allTexts.isEmpty ||
        (allTexts.length == 1 && allTexts.single == wordOnLine);
    return WordFormLine(
      lineTexts:
          holdsWordAlone ? const [] : allTexts.take(_maxTextsOnLine).toList(),
      isCut: !holdsWordAlone && allTexts.length > _maxTextsOnLine,
      groups: shownGroups,
      acceptedForms: forms.allShapes.toSet(),
    );
  }

  /// One group of the set as a table shows it, each form as one text; null
  /// for a group the word lacks.
  static ShownFormGroup? _buildShownGroup(
    FormGroupScheme group,
    FormGroup? heldGroup,
  ) {
    return switch (heldGroup) {
      SingleForm(:final shapes) => ShownSingleForm(
          groupName: group.name,
          text: _joinShapes(shapes),
        ),
      FormRow(:final shapesBySlot) => ShownFormRow(
          groupName: group.name,
          textsBySlot: {
            for (final slot in group.slots)
              if (shapesBySlot[slot] case final shapes?)
                slot: _joinShapes(shapes),
          },
        ),
      null => null,
    };
  }

  static Iterable<String> _textsOf(ShownFormGroup shownGroup) {
    return switch (shownGroup) {
      ShownSingleForm(:final text) => [text],
      ShownFormRow(:final textsBySlot) => textsBySlot.values,
      ShownGenderForms(:final textsByGender) => textsByGender.values,
    };
  }

  static String _joinShapes(List<String> shapes) =>
      shapes.join(_shapeSeparator);

  /// The word as the line shows it: each of the words of the entry without
  /// the prefix the scheme leaves out.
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
