import 'package:langwij/entities/dictionary/dictionary.dart';
import '../model/vocab_card.dart';
import 'word_form_line_builder_service.dart';

class CardGenerationService {
  List<VocabCard> buildCards({
    required VocabDeckModel deck,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required Map<String, Term> terms,
  }) {
    final cards = <VocabCard>[];

    for (final termId in deck.termIds) {
      final targetEntry = targetPack.translations[termId];
      final nativeEntry = nativePack.translations[termId];
      if (targetEntry == null || nativeEntry == null) continue;

      final nativeText = _nativeText(nativeEntry);
      final nativeNote = nativeEntry.note;
      final term = terms[termId];
      final pos = term?.pos;
      final coca = term?.coca;
      // The set of forms the learned language gives words of this type;
      // none for a type without forms and for a word outside the dictionary.
      final formScheme = pos == null ? null : targetPack.formSchemesByPos[pos];

      switch (targetEntry) {
        case AspectPairEntry(
            :final imperfective,
            :final perfective,
            :final imperfectiveForms,
            :final perfectiveForms,
            :final note,
          ):
          cards.add(PairVocabCard(
            termId: termId,
            nativeText: nativeText,
            pos: pos,
            coca: coca,
            imperfectiveText: imperfective,
            perfectiveText: perfective,
            nativeNote: nativeNote,
            targetNote: note,
            imperfectiveFormLine: WordFormLineBuilderService.buildLineOfForms(
              word: imperfective,
              forms: imperfectiveForms,
              scheme: formScheme,
            ),
            perfectiveFormLine: WordFormLineBuilderService.buildLineOfForms(
              word: perfective,
              forms: perfectiveForms,
              scheme: formScheme,
            ),
          ));

        case SimpleEntry(
            :final text,
            :final note,
            :final gender,
            :final article,
            :final aspect,
            :final forms,
          ):
          cards.add(SimpleVocabCard(
            termId: termId,
            nativeText: nativeText,
            pos: pos,
            coca: coca,
            targetText: text,
            nativeNote: nativeNote,
            targetNote: note,
            gender: gender,
            article: article,
            aspect: aspect,
            formLine: WordFormLineBuilderService.buildLineOfForms(
              word: text,
              forms: forms,
              scheme: formScheme,
            ),
          ));

        case GenderFormsEntry(:final headword, :final forms, :final note):
          cards.add(SimpleVocabCard(
            termId: termId,
            nativeText: nativeText,
            pos: pos,
            coca: coca,
            targetText: headword,
            nativeNote: nativeNote,
            targetNote: note,
            formLine: WordFormLineBuilderService.buildLineOfGenderForms(forms),
          ));
      }
    }

    return cards;
  }

  String _nativeText(LangEntry entry) => switch (entry) {
        SimpleEntry(:final text) => text,
        AspectPairEntry(:final imperfective, :final perfective) =>
          '$imperfective / $perfective',
        GenderFormsEntry(:final headword) => headword,
      };
}
