## Langwij app Stack
- Language: Dart
- Framework: Flutter
- State management: Riverpod (flutter_riverpod)
- Persistence: SQLite via sqflite (structured data), SharedPreferences (lightweight key-value flags)
- Error reporting: Cresset (cressetRecordError) — not yet integrated, pending adoption
- Navigation: GoRouter (go_router). The six main screens (Vocabulary, Specialized, Tools, Language, Progress, Settings) are routes of one page: each main route hands the router the same page key with `LangwijMainScreensHost`, which holds the one header and the one navigation bar and keeps every main screen it has shown. A move between main screens updates that page in place; a screen outside them (round, result, language picker, term list) is a page of its own.
- Network: http (the one outgoing request of the app: the sending of a report, see "Reports of faults")
- Localization: Flutter gen-l10n (AppLocalizations)
- UI library: Flessel (internal design system)
- Static analysis: `flutter analyze`, not `dart analyze`

## Architecture
Classel — see [classel.md](classel.md)
Project structure: [fsd-map.md](fsd-map.md) — the exact current structure of the project. Read it before navigating the codebase. Any structural change (file move, slice add/remove, directory rename) must be reflected there immediately.
Coding princips: [ruleset.md](ruleset.md)
Core rules: [meta.md](meta.md)

## Database migration policy
Prototype stage — no user data to preserve. Schema changes are destructive: modify CREATE TABLE in _onCreate, bump version, drop-and-recreate in _onUpgrade. No ALTER TABLE migrations until production release.

## Error handling strategy
- Services catch and log via debugPrint (pending Cresset adoption)
- User-facing errors surfaced via return values (bool success) and snackbar messages
- No project-wide Result type -- errors use a mix of return values and try/catch

## Localization
Source: `lib/l10n/app_en.arb` is the template; one `app_<code>.arb` per further interface language (`ru`, `sr`, `de`, `fr`, `es`, `it`, `pt`) holds its translation. These are the only files to edit.
Rule: a new key goes into every `.arb` file in the same change. `test/l10n/arb_translation_key_parity_test.dart` fails when any file lacks or adds a key, or when a `plan.json` language has no `.arb` file.
Generated: `app_localizations.dart`, `app_localizations_<code>.dart` — same directory, never hand-edit.
Regeneration: automatic on build, hot reload, hot restart (`generate: true` in pubspec).
Access: `final l10n = AppLocalizations.of(context)!;`
Workflow: edit the `.arb` files → hot reload picks them up. No manual `flutter gen-l10n`. Never touch generated files.
Interface language: derived from the native ("I speak") language through `ConfigService.interfaceLocale`; there is no separate interface-language setting. Serbian is shown in Latin script (`sr_Latn`, see `LangCodes.interfaceScriptCodeForLanguageCode`). A native language without an `.arb` file falls back to English.

## Language system

Two-layer language config: target (being learned) and native (for definitions and for the interface language). Persisted in SQLite via `LanguageSettingsRepository`, exposed reactively through `ConfigService.languageSettings`.

Language packs loaded from `assets/data/translations/{code}.json`. Each pack contains translations as `LangEntry` — a sealed hierarchy: `SimpleEntry` (text + optional gender), `AspectPairEntry` (imperfective/perfective, Serbian only), `GenderFormsEntry` (one form per gender, for adjectives and for the pronouns and numerals that change by gender; an optional `default` field names the form that stands for the word, the masculine otherwise). Structure enforced per language by `LangGrammarProfile` (e.g. Serbian: hasNeuter + hasAspectPairs; German: hasNeuter only).

Forms of words. `assets/data/form_schemes.json` names, for each language and each type of word, the groups of forms a word holds beside itself (the cases of a noun, the present of a verb) and how they read as one line: whether the word itself leads it, and which groups skip a form the line shows already. The names of groups and slots are a closed list (`FormGroupName`, `FormSlotName`). An entry holds its forms under the optional `forms` field: one key for each group, a form being a text, a list of texts for two shapes of one form, or null where the word lacks it; `"forms": null` says the word has none; each verb of an aspect pair holds its own set. A word stored with its gender forms shows those and holds nothing more. The pack carries its language's schemes (`LanguagePack.formSchemesByPos`), the entry its `WordForms`; `WordFormLineBuilderService` turns both into the `WordFormLine` of a card: the line the term card shows under the word (the forms in the order of the set, six words at most), the mark that the line is cut (the card's link to the sheet then reads "more", otherwise "table"), the groups the sheet of forms shows as labelled tables (the gender forms of a word stored with them among these), and the forms the typing round takes as right answers. The forms are written by `tools/top1000/write-word-forms.js` and checked again by the app's validator at start, in debug builds.

Validation at two stages:
- **Startup** (`StartupValidator`), in debug builds only: confirms target + native language files exist and parse. The data files are bundled and cannot change once the app is built, so a built app does not check them at launch.
- **On demand** (`ConfigValidator`): full structural audit — dictionary terms have `pos` field, translation keys match dictionary, entry structure matches grammar profile, plan.json integrity (no duplicate codes, all labelKeys present).

Extension: `app_localizations_ext.dart` — bridges data-driven label keys to gen-l10n. `plan.json` stores compact string keys (`"lang_english"`, `"groupEndingsImEAti"`); this extension resolves them to localized getters at runtime. `langLabel()` throws on unknown key (missing language = bug). `groupLabel()` returns raw key on miss (groups vary by language pack). New language or group: add ARB entry + case here.

## Progress

The studied value of a term, 0 to 100, is the one stored source of what is studied (table `term_coverage`). The studied share of a vocabulary deck is never stored: `ProgressService.allDeckProgress` works it out, and nothing else does, as the mean of the values of the deck's terms (`ProgressCalculator.calculateStudiedPercentOfDeck`), with the deck's list of terms taken from the dictionary. Every reader of a deck's share, the vocabulary list, the round, the result of a round, the progress page, receives it from there, so the count of studied decks and the count of studied terms cannot disagree. A deck is fully studied when each of its terms stands at 100; terms never fall, so it stays so. The deck's stored record (table `deck_progress`) holds what belongs to the deck alone: its practice, its finished practices and its dates. A round lifts the terms of a deck that is being studied and raises the practice of a deck that was fully studied before it. A passed test sets every term of its deck to 100; a test not passed stores nothing. The drills of the tools have no terms; their share alone is stored with their record.

## Rounds

A round is described once, when it starts, and its shared code obeys the description. `RoundKind` (sealed) names the kinds: `DeckTrainingRound`, `DeckTestRound`, `TrainingOverDecksRound`, `ConjugationRound`, `AgreementRound`. Each kind states its rules (`asksWrongCardAgain`, `showsAnswerCards`) and carries the data only it needs. `RoundState` holds the kind, the title, the mode and the queue; `QuizRoundStateNotifierService` has a starter for each kind and two answer methods for all of them. Nothing in the round asks which kind it runs: the notifier and `RoundPage` read the rules by name, and `QuizService.persistRound` stores the result through one exhaustive `switch` over the kinds, so a new kind does not compile until its storing is written. The mode decides only how an answer is given: `RoundPage` shows `RoundTypedAnswerArea` or `RoundPickAnswerArea`; each judges its answer and hands the page one `AnswerFeedback`, and the page alone decides whether its card is shown before it is recorded. Changing how one kind of round behaves is an edit to that kind's description.

## Reports of faults

A report of a fault in a term is sent from the app and stored nowhere in it. `BugReportService.sendBugReport` files it as a card in a list of a Trello board through Trello's API and answers true or false. The filing stands behind the `BugReportRepository` interface, with `TrelloBugReportRepository` as its one class, so another way of filing replaces that class alone. A report that could not be sent is not kept: the sheet stays open with the comment and a failure note, and the report can be sent again.

The slice `shared/bug_report` knows nothing of terms. Whatever reports builds a `BugReportSubject`: the title the report is filed under, the line the form shows, and labelled lines. For a term that is done by `TermBugReportSubjectBuilderService` in `widgets/term`. The service adds the comment and the app version. The labels are English, since they are read on Trello and not in the app.

Access. The key and the token of the Trello account and the id of the list (`TrelloReportAccess`) lie in `front/assets/data/trello_report_access.json`, which git ignores and which holds `TRELLO_REPORT_API_KEY`, `TRELLO_REPORT_API_TOKEN` and `TRELLO_REPORT_LIST_ID`. The file is bundled with the app as every file of `assets/data/` is, and `TrelloReportAccessRepository` reads it when a report is sent, so the app is run and built by the usual commands with nothing added. An app built on a machine without the file runs, and its reports fail with the failure note. The values travel inside the app, so such a build is for the makers of the app and their team only.

