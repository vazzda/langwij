import 'grammatical_gender.dart';
import 'verb_aspect.dart';
import 'word_forms.dart';

sealed class LangEntry {
  const LangEntry({this.note});

  /// The field of an entry that holds the forms of its word.
  static const String _formsJsonKey = 'forms';

  final String? note;

  /// The one word that stands for the entry where a single word is shown:
  /// the text of a simple entry, the imperfective of an aspect pair, the
  /// default form of a word stored with its gender forms.
  String get headword;

  factory LangEntry.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('imperfective')) return AspectPairEntry.fromJson(json);
    if (json.containsKey('m')) return GenderFormsEntry.fromJson(json);
    return SimpleEntry.fromJson(json);
  }
}

class SimpleEntry extends LangEntry {
  const SimpleEntry({
    required this.text,
    this.gender,
    this.article,
    this.aspect,
    this.forms,
    super.note,
  });

  final String text;

  /// The forms the word holds beside itself; null when it holds none, or
  /// none yet.
  final WordForms? forms;

  /// The gender of a noun, in the languages whose nouns have one.
  final GrammaticalGender? gender;

  /// The article of a noun, in the languages that store it beside the gender.
  final String? article;

  /// The aspect of a verb that stands alone, where the files mark it.
  final VerbAspect? aspect;

  @override
  String get headword => text;

  factory SimpleEntry.fromJson(Map<String, dynamic> json) {
    final genderCode = json['gender'] as String?;
    final aspectCode = json['aspect'] as String?;

    return SimpleEntry(
      text: json['text'] as String,
      gender: genderCode == null ? null : GrammaticalGender.fromCode(genderCode),
      article: json['article'] as String?,
      aspect: aspectCode == null ? null : VerbAspect.values.byName(aspectCode),
      forms: WordForms.fromJsonOrNull(json[LangEntry._formsJsonKey]),
      note: json['note'] as String?,
    );
  }
}

class AspectPairEntry extends LangEntry {
  const AspectPairEntry({
    required this.imperfective,
    required this.perfective,
    this.imperfectiveForms,
    this.perfectiveForms,
    super.note,
  });

  static const String _imperfectiveJsonKey = 'imperfective';
  static const String _perfectiveJsonKey = 'perfective';

  final String imperfective;
  final String perfective;

  /// The forms of the imperfective verb; null when it holds none, or none
  /// yet.
  final WordForms? imperfectiveForms;

  /// The forms of the perfective verb; null when it holds none, or none
  /// yet.
  final WordForms? perfectiveForms;

  @override
  String get headword => imperfective;

  /// The forms of a pair stand under the names of its two verbs, each verb
  /// with its own set.
  factory AspectPairEntry.fromJson(Map<String, dynamic> json) {
    final formsJson = json[LangEntry._formsJsonKey];
    final formsByVerb =
        formsJson is Map<String, dynamic> ? formsJson : const <String, dynamic>{};

    return AspectPairEntry(
      imperfective: json[_imperfectiveJsonKey] as String,
      perfective: json[_perfectiveJsonKey] as String,
      imperfectiveForms:
          WordForms.fromJsonOrNull(formsByVerb[_imperfectiveJsonKey]),
      perfectiveForms: WordForms.fromJsonOrNull(formsByVerb[_perfectiveJsonKey]),
      note: json['note'] as String?,
    );
  }
}

/// A word that changes by gender, stored with one form for each gender: an
/// adjective, and the pronouns and numerals that change in the same way.
class GenderFormsEntry extends LangEntry {
  const GenderFormsEntry({
    required this.m,
    required this.f,
    this.n,
    this.defaultGender = GrammaticalGender.masculine,
    super.note,
  });

  final String m;
  final String f;
  final String? n;

  /// The gender whose form stands for the word. It is the masculine unless
  /// the `default` field of the translation files names another; the app's
  /// validator sees to it that the named form is one the entry holds.
  final GrammaticalGender defaultGender;

  /// Every form the entry holds, the masculine first.
  List<String> get forms {
    final neuterForm = n;
    return [m, f, if (neuterForm != null) neuterForm];
  }

  @override
  String get headword => switch (defaultGender) {
        GrammaticalGender.masculine => m,
        GrammaticalGender.feminine => f,
        GrammaticalGender.neuter => n!,
      };

  factory GenderFormsEntry.fromJson(Map<String, dynamic> json) {
    final defaultGenderCode = json['default'] as String?;

    return GenderFormsEntry(
      m: json['m'] as String,
      f: json['f'] as String,
      n: json['n'] as String?,
      defaultGender: defaultGenderCode == null
          ? GrammaticalGender.masculine
          : GrammaticalGender.fromCode(defaultGenderCode),
      note: json['note'] as String?,
    );
  }
}
