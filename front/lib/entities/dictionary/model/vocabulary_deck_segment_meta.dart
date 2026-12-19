/// The translated name of a vocabulary deck segment and, where the file
/// gives one, its intro, as listed under `meta.segments` in a translation
/// file.
class VocabularyDeckSegmentMeta {
  const VocabularyDeckSegmentMeta({required this.name, this.intro});

  final String name;

  /// A short sample of the speech the words of the segment allow, or none.
  final String? intro;

  factory VocabularyDeckSegmentMeta.fromJson(Map<String, dynamic> json) {
    return VocabularyDeckSegmentMeta(
      name: json['name'] as String,
      intro: json['intro'] as String?,
    );
  }
}
