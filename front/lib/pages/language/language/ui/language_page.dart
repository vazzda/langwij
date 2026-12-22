import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/l10n/app_localizations_ext.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/shared/app/layout/layout.dart';
import 'package:langwij/shared/flag/ui/flag.dart';
import 'package:langwij/shared/promo_icon_card/ui/promo_icon_card.dart';
import '../../picker/ui/lang_picker_page.dart';

class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key});

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  @override
  void initState() {
    super.initState();
    ConfigService.markLanguagesConfigured();
  }

  /// Every pair of two offered languages can be learned, so a picked pair
  /// is stored at once.
  void _storeLanguagePair(LanguageSettings languagePair) {
    ref.read(ConfigService.instance).setLanguagePair(
      targetLang: languagePair.targetLang,
      nativeLang: languagePair.nativeLang,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final asyncLangSettings = ref.watch(ConfigService.languageSettings);
    final asyncListedLanguageEntries =
        ref.watch(DictionaryService.listedLanguageEntries);
    final langSettings = asyncLangSettings.valueOrNull;

    if (langSettings == null) {
      return const Center(child: FlesselSpinner());
    }

    final nativeCode = langSettings.nativeLang;
    final targetCode = langSettings.targetLang;
    final courseNote = ref.watch(DictionaryService.courseNote).valueOrNull;
    final cardTermIds =
        ref.watch(DictionaryService.languageCardTermIds).valueOrNull ??
            const <String>[];
    final loadedPacksOfChosenLanguages = [
      ref.watch(DictionaryService.nativePack).valueOrNull,
      ref.watch(DictionaryService.targetPack).valueOrNull,
    ];

    return asyncListedLanguageEntries.when(
      loading: () => const Center(child: FlesselSpinner()),
      error: (_, _) => Center(child: Text(l10n.loadError)),
      data: (listedLanguageEntries) {
        final listedLanguageEntryByCode = {
          for (final languageEntry in listedLanguageEntries)
            languageEntry.code: languageEntry,
        };

        return ListView(
          padding: FlesselLayout.screenPaddingInsets(context).copyWith(
            bottom: FlesselLayout.screenPaddingInsets(context).bottom + LangwijScaffold.navbarSpacer(context),
          ),
          children: [
            _LangPairSelector(
              nativeCode: nativeCode,
              targetCode: targetCode,
              nativeName: _languageNameOf(
                nativeCode,
                listedLanguageEntryByCode,
                l10n,
              ),
              targetName: _languageNameOf(
                targetCode,
                listedLanguageEntryByCode,
                l10n,
              ),
              nativeDictionaryWords: _dictionaryWordsOf(
                nativeCode,
                listedLanguageEntryByCode,
                loadedPacksOfChosenLanguages,
                cardTermIds,
              ),
              targetDictionaryWords: _dictionaryWordsOf(
                targetCode,
                listedLanguageEntryByCode,
                loadedPacksOfChosenLanguages,
                cardTermIds,
              ),
              l10n: l10n,
              onNativeSelected: (code) => _storeLanguagePair(
                langSettings.withNativeLangPicked(code),
              ),
              onTargetSelected: (code) => _storeLanguagePair(
                langSettings.withTargetLangPicked(code),
              ),
            ),
            ..._buildLanguageNotes(
              listedLanguageEntryByCode: listedLanguageEntryByCode,
              nativeCode: nativeCode,
              targetCode: targetCode,
              courseNote: courseNote,
              l10n: l10n,
            ),
          ],
        );
      },
    );
  }
}

/// The name of a language in the interface language, or its code when the
/// language is not among the listed ones.
String _languageNameOf(
  String languageCode,
  Map<String, LanguageEntry> listedLanguageEntryByCode,
  AppLocalizations l10n,
) {
  final languageEntry = listedLanguageEntryByCode[languageCode];
  return languageEntry != null
      ? l10n.langLabel(languageEntry.labelKey)
      : languageCode;
}

/// How many words the card of a chosen language is given. The words listed
/// for the card repeat up to this count, so that its rows are full on the
/// widest screen.
const int _wordCountGivenToCard = 120;

/// The words of the card of a chosen language as one text: the terms listed
/// for the card, each in the language's own word, repeated to fill the rows.
/// A term the language lacks is left out. Empty when the language is not
/// among the listed ones, and while its pack is not among the loaded packs
/// of the chosen languages yet.
String _dictionaryWordsOf(
  String languageCode,
  Map<String, LanguageEntry> listedLanguageEntryByCode,
  List<LanguagePack?> loadedPacksOfChosenLanguages,
  List<String> cardTermIds,
) {
  if (!listedLanguageEntryByCode.containsKey(languageCode)) return '';

  final pack = _findLoadedPackOfLanguage(
    languageCode,
    loadedPacksOfChosenLanguages,
  );
  if (pack == null) return '';

  final listedWords = [
    for (final termId in cardTermIds)
      if (pack.translations[termId] case final langEntry?) langEntry.headword,
  ];
  if (listedWords.isEmpty) return '';

  return Iterable.generate(
    _wordCountGivenToCard,
    (wordIndex) => listedWords[wordIndex % listedWords.length],
  ).join(' ');
}

/// The pack of the language [languageCode] among the loaded packs of the
/// chosen languages. None while the pack of a language picked a moment ago
/// is still being read: the pack that stands in its place until then is the
/// pack of another language.
LanguagePack? _findLoadedPackOfLanguage(
  String languageCode,
  List<LanguagePack?> loadedPacksOfChosenLanguages,
) {
  for (final loadedPack in loadedPacksOfChosenLanguages) {
    if (loadedPack != null && loadedPack.code == languageCode) {
      return loadedPack;
    }
  }
  return null;
}

/// The messages under the pair of chosen languages, in their order: the note
/// for those who speak the language spoken, the note of the course, and the
/// warning that a language of the pair is AI generated. A pair with none of
/// them gets no message.
List<Widget> _buildLanguageNotes({
  required Map<String, LanguageEntry> listedLanguageEntryByCode,
  required String nativeCode,
  required String targetCode,
  required PlanNote? courseNote,
  required AppLocalizations l10n,
}) {
  final nativeLanguageEntry = listedLanguageEntryByCode[nativeCode];
  final targetLanguageEntry = listedLanguageEntryByCode[targetCode];
  final isAnyLanguageAiGenerated = [nativeLanguageEntry, targetLanguageEntry]
      .any(
        (languageEntry) =>
            languageEntry != null && languageEntry.isAiGenerated,
      );

  final notes = <Widget>[
    if (nativeLanguageEntry?.nativeNote case final nativeNote?)
      _LanguageMessageCard(
        title: nativeNote.title,
        text: nativeNote.text,
        variant: FlesselVariant.regular,
        backgroundIcon: _MessageBackgroundIcons.speakerNote,
      ),
    if (courseNote != null)
      _LanguageMessageCard(
        title: courseNote.title,
        text: courseNote.text,
        variant: FlesselVariant.regular,
        backgroundIcon: _MessageBackgroundIcons.courseNote,
      ),
    if (isAnyLanguageAiGenerated)
      _LanguageMessageCard(
        title: l10n.language_aiWarningTitle,
        text: l10n.language_aiDictionaryWarning,
        variant: FlesselVariant.danger,
        backgroundIcon: _MessageBackgroundIcons.aiWarning,
      ),
  ];

  return [
    for (final note in notes) ...[
      const FlesselGap.l(),
      note,
    ],
  ];
}

/// The pair of chosen languages: the language spoken above, the language
/// being learned below, each in its card.
class _LangPairSelector extends StatelessWidget {
  const _LangPairSelector({
    required this.nativeCode,
    required this.targetCode,
    required this.nativeName,
    required this.targetName,
    required this.nativeDictionaryWords,
    required this.targetDictionaryWords,
    required this.l10n,
    required this.onNativeSelected,
    required this.onTargetSelected,
  });

  final String nativeCode;
  final String targetCode;
  final String nativeName;
  final String targetName;

  /// The dictionary words in the card of the language spoken.
  final String nativeDictionaryWords;

  /// The dictionary words in the card of the language being learned.
  final String targetDictionaryWords;
  final AppLocalizations l10n;
  final ValueChanged<String> onNativeSelected;
  final ValueChanged<String> onTargetSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChosenLanguageCard(
          title: l10n.language_iSpeakLanguage(nativeName),
          languageCode: nativeCode,
          dictionaryWords: nativeDictionaryWords,
          onTap: () => _openPickerAndReportPick(
            context,
            LangPickerMode.native,
            onNativeSelected,
          ),
        ),
        const FlesselGap.l(),
        _ChosenLanguageCard(
          title: l10n.language_iLearnLanguage(targetName),
          languageCode: targetCode,
          dictionaryWords: targetDictionaryWords,
          onTap: () => _openPickerAndReportPick(
            context,
            LangPickerMode.target,
            onTargetSelected,
          ),
        ),
      ],
    );
  }

  Future<void> _openPickerAndReportPick(
    BuildContext context,
    LangPickerMode pickerMode,
    ValueChanged<String> onLanguagePicked,
  ) async {
    final pickedLanguageCode = await context.push<String>(
      AppRoutes.langPicker,
      extra: pickerMode,
    );
    if (pickedLanguageCode != null) onLanguagePicked(pickedLanguageCode);
  }
}

/// A chosen language of the pair, in a card across the page: on the first
/// row its title, and under it three columns, the flag, rows of the
/// language's dictionary words, and the button that changes the language.
/// The count of those rows is fixed. A tap on the card or on the button
/// opens the picker.
class _ChosenLanguageCard extends StatelessWidget {
  const _ChosenLanguageCard({
    required this.title,
    required this.languageCode,
    required this.dictionaryWords,
    required this.onTap,
  });

  /// What the language is to the learner, with its name: "I speak English".
  final String title;
  final String languageCode;

  /// The dictionary words of the language as one text. The card shows as
  /// many of them as its rows hold.
  final String dictionaryWords;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final countryCode = LangCodes.flagCountryCode(languageCode);
    const flagSize = LangwijFlagSize.large;

    final flag = SizedBox(
      width: flagSize.width,
      height: flagSize.height,
      child: countryCode != null
          ? LangwijFlag(countryCode: countryCode, size: flagSize)
          : null,
    );
    final words = Expanded(
      child: ExcludeSemantics(
        child: Text(
          dictionaryWords,
          style: FlesselFonts.contentXs.copyWith(color: t.fgSecondary),
          textAlign: TextAlign.justify,
          maxLines: LangwijLayout.langChosenCardWordRowCount,
          overflow: TextOverflow.clip,
        ),
      ),
    );

    return FlesselCard(
      padding: FlesselSize.xs,
      margin: FlesselSize.none,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: FlesselFonts.displayL.copyWith(color: t.fg),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const FlesselGap.s(),
          Row(
            children: [
              flag,
              const FlesselGap.m(),
              words,
              const FlesselGap.m(),
              FlesselButton(
                surface: FlesselSurface.s21,
                icon: PhosphorIconsRegular.arrowsDownUp,
                onPressed: onTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The icons the messages of the Language page carry as their background,
/// each with all that sets its look: its size, how much of its colour is
/// seen over the card, how far it lies past the card's bottom corner at the
/// end side, and the room the text keeps beside it. Each value is set by
/// hand and nothing scales it.
abstract final class _MessageBackgroundIcons {
  /// Behind the warning that a language of the pair is AI generated.
  static const PromoCardBackgroundIcon aiWarning = PromoCardBackgroundIcon(
    iconData: PhosphorIconsRegular.robot,
    size: 120.0,
    opacity: 0.25,
    shiftPastSideEdge: 10.0,
    shiftVertical: 28.0,
    contentClearance: FlesselLayout.gapL,
  );

  /// Behind the note for those who speak the language spoken.
  static const PromoCardBackgroundIcon speakerNote = PromoCardBackgroundIcon(
    iconData: PhosphorIconsFill.heart,
    size: 120.0,
    opacity: 0.65,
    shiftPastSideEdge: 10.0,
    shiftVertical: 34.0,
    contentClearance: FlesselLayout.gapL,
  );

  /// Behind the note of the course.
  static const PromoCardBackgroundIcon courseNote = PromoCardBackgroundIcon(
    iconData: PhosphorIconsRegular.tractor,
    size: 120.0,
    opacity: 0.4,
    shiftPastSideEdge: 0.0,
    shiftVertical: -6.0,
    contentClearance: FlesselLayout.gapL,
  );
}

/// A message under the pair of chosen languages: a title over its text, in
/// a promo card whose [variant] tells its weight: regular for a note, danger
/// for a warning. The message may carry an icon as its background, in the
/// corner where the text ends.
class _LanguageMessageCard extends StatelessWidget {
  const _LanguageMessageCard({
    required this.title,
    required this.text,
    required this.variant,
    this.backgroundIcon,
  });

  final String title;
  final String text;
  final FlesselVariant variant;

  /// The icon drawn behind the text; none when the message has no icon.
  final PromoCardBackgroundIcon? backgroundIcon;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final textColor = t.surface21.resolve(variant).fg;

    return LangwijPromoIconCard(
      variant: variant,
      margin: FlesselSize.none,
      endIcon: backgroundIcon,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FlesselFonts.displayL.copyWith(color: textColor),
          ),
          const FlesselGap.s(),
          Text(
            text,
            style: FlesselFonts.contentBodyAccent.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
