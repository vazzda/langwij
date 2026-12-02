import 'form_names.dart';
import 'form_scheme.dart';

/// One group of the forms a word holds.
sealed class FormGroup {
  const FormGroup();

  /// Every shape the group holds, over all its forms.
  Iterable<String> get allShapes;
}

/// A group of one form. A form has one shape, or several when the word has
/// more than one shape for it.
final class SingleForm extends FormGroup {
  const SingleForm(this.shapes);

  final List<String> shapes;

  @override
  Iterable<String> get allShapes => shapes;
}

/// A group with one form for each of its slots. A slot the word lacks is
/// absent.
final class FormRow extends FormGroup {
  const FormRow(this.shapesBySlot);

  final Map<FormSlotName, List<String>> shapesBySlot;

  @override
  Iterable<String> get allShapes => shapesBySlot.values.expand((s) => s);
}

/// The forms a word holds beside itself, by their group. A group the word
/// lacks is absent.
class WordForms {
  const WordForms(this.groupsByName);

  final Map<FormGroupName, FormGroup> groupsByName;

  /// Every shape of every form of the word.
  Iterable<String> get allShapes =>
      groupsByName.values.expand((group) => group.allShapes);

  /// The shapes of the form [reference] names; null when the word lacks it.
  List<String>? shapesOf(FormReference reference) {
    final slotName = reference.slotName;
    return switch (groupsByName[reference.groupName]) {
      SingleForm(:final shapes) when slotName == null => shapes,
      FormRow(:final shapesBySlot) when slotName != null =>
        shapesBySlot[slotName],
      _ => null,
    };
  }

  /// The forms as an entry of the translation files holds them: an object
  /// with one key for each group, where a form is a text, a list of texts or
  /// null. Null for a word that holds no forms.
  static WordForms? fromJsonOrNull(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    return WordForms({
      for (final groupEntry in json.entries)
        if (_parseGroupOrNull(groupEntry.value) case final group?)
          FormGroupName.values.byName(groupEntry.key): group,
    });
  }

  static FormGroup? _parseGroupOrNull(Object? groupJson) {
    if (groupJson is Map<String, dynamic>) {
      return FormRow({
        for (final slotEntry in groupJson.entries)
          if (_parseShapesOrNull(slotEntry.value) case final shapes?)
            FormSlotName.values.byName(slotEntry.key): shapes,
      });
    }
    final shapes = _parseShapesOrNull(groupJson);
    return shapes == null ? null : SingleForm(shapes);
  }

  static List<String>? _parseShapesOrNull(Object? formJson) {
    return switch (formJson) {
      final String shape => [shape],
      final List<dynamic> shapes => shapes.cast<String>(),
      _ => null,
    };
  }
}
