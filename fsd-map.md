# FSD Map — Langwij Front

Structural map of `lib/`. Every level, every slice, every file.
Generated from actual filesystem + import analysis.

## Structure

```
lib/
├── boot/                                        — app-level wiring, no domain
│   ├── initialization.dart                        AppInitialization: DB open, config load, the check of the bundled data files (debug builds only), splash, dev gate
│   ├── main_screen.dart                           MainScreen enum (the six main screens: the four of the navigation bar, Progress and Settings)
│   ├── main_screens_host.dart                     LangwijMainScreensHost (the one header and navigation bar of the main screens over a stack of them: a screen is built when first shown and kept, with a scroll controller of its own; the title of the shown screen; the kept screens that are not shown are dropped when the pair of languages changes)
│   └── router.dart                                GoRouter route table; the six main routes hand over one page key with the host of the main screens
│
├── main.dart                                    — entry point: ProviderScope + runApp
│
├── entities/                                    — domain core: models, repos, services
│   ├── activity/                                  daily learning activity tracking
│   │   ├── model/
│   │   │   └── daily_activity_stats.dart             DailyActivityStats data class
│   │   ├── repository/
│   │   │   └── daily_activity_repository.dart         daily_activity table CRUD
│   │   ├── services/
│   │   │   ├── activity_internal_service.dart        revision signal, internal providers
│   │   │   └── activity_service.dart                 mutations + public providers
│   │   └── activity.dart                            barrel
│   │
│   ├── dictionary/                                language packs, decks, terms
│   │   ├── @x/
│   │   │   ├── progress.dart                        cross-entity API for progress consumers
│   │   │   └── saved_term.dart                      cross-entity API for the saved terms (the deck model)
│   │   ├── model/
│   │   │   ├── deck_meta.dart                       DeckMeta
│   │   │   ├── dictionary.dart                      Dictionary data class
│   │   │   ├── form_names.dart                      FormGroupName + FormSlotName enums (the names a group and a slot of forms may bear)
│   │   │   ├── form_scheme.dart                     WordFormScheme + FormGroupScheme (the forms a type of word holds in a language, and how they read as a line)
│   │   │   ├── grammatical_gender.dart              GrammaticalGender enum (gender of a noun)
│   │   │   ├── lang_entry.dart                      LangEntry
│   │   │   ├── language_entry.dart                   LanguageEntry (what plan.json states about a language: its code, its label key, whether it is public, its verified share, whether it is AI generated, the note for its speakers)
│   │   │   ├── language_pack.dart                    LanguagePack (per-language asset data; the name of a vocabulary deck segment in the language, the segment's id where it has none)
│   │   │   ├── part_of_speech.dart                  PartOfSpeech enum (type of a word)
│   │   │   ├── plan_note.dart                       PlanNote (title and text of a note of plan.json)
│   │   │   ├── term.dart                            Term data class
│   │   │   ├── translation_entry.dart               TranslationEntry
│   │   │   ├── verb_aspect.dart                     VerbAspect enum (aspect of a verb that stands alone)
│   │   │   ├── vocab_deck_model.dart                VocabDeckModel
│   │   │   ├── vocabulary_deck_segment.dart         VocabularyDeckSegment (segment id + its deck ids)
│   │   │   ├── vocabulary_deck_segment_meta.dart    VocabularyDeckSegmentMeta (segment name + intro)
│   │   │   ├── vocabulary_deck_segment_tier.dart    VocabularyDeckSegmentTier enum
│   │   │   └── word_forms.dart                      WordForms + FormGroup (the forms a word holds beside itself, by group)
│   │   ├── repository/
│   │   │   ├── dictionary_repository.dart            JSON asset loading: every file is read and decoded once, callers that arrive together share the one load, and the text of a file is not kept
│   │   │   └── plan_repository.dart                  learning plan persistence
│   │   ├── services/
│   │   │   ├── dictionary_internal_service.dart      revision signal, internal providers
│   │   │   └── dictionary_service.dart               public reads: the dictionary, the packs of the two chosen languages, the listed languages of the plan (the public ones; every language in developer mode), the packs of the languages in development for the developer section, the name of the Specialized segment in the spoken language
│   │   └── dictionary.dart                          barrel
│   │
│   ├── group/                                     card groups: vocab decks + conjugation tables
│   │   ├── model/
│   │   │   ├── adjective_card.dart                  AdjectiveCard implements CardModel
│   │   │   ├── card_model.dart                      CardModel interface
│   │   │   ├── drill_tool_kind.dart                 DrillToolKind enum (the tools of the drills: conjugations, agreement; the drills file names a tool by the name of its value)
│   │   │   ├── ending_card.dart                     EndingCard implements CardModel
│   │   │   ├── group_model.dart                     GroupModel, GroupType, GroupCategory enums
│   │   │   ├── language_drill_catalog.dart          LanguageDrillCatalog (the drills of one language as its file holds them: the drill groups and, by tool, the id of the vocabulary segment the tool requires; which drill groups each tool is built from)
│   │   │   ├── noun_card.dart                       NounCard implements CardModel
│   │   │   ├── phrase_card.dart                     PhraseCard implements CardModel
│   │   │   ├── test_result.dart                     TestResult data class
│   │   │   └── word_card.dart                       WordCard implements CardModel
│   │   ├── repository/
│   │   │   ├── group_repository.dart                the drills of a language (its groups and the segments its tools require), read from its file assets/data/drills_<code>.json; the empty catalog where the bundle holds no such file
│   │   │   └── test_result_repository.dart           test score persistence (SQLite)
│   │   ├── services/
│   │   │   ├── group_internal_service.dart           revision signal, internal providers
│   │   │   └── group_service.dart                    public reads + writes; the drills of the language being learned (its drill groups and the segments its tools require), read anew only when the learned language changes
│   │   └── group.dart                               barrel
│   │
│   ├── progress/                                  per-deck progress + retention tracking
│   │   ├── model/
│   │   │   ├── deck_progress.dart                   DeckProgress data class
│   │   │   ├── progress_calculator.dart             practice decay; the points of a term in a round (by mode, halved for a wrong answer); a term's studied value after a round; the studied share of a deck from its terms; whether a deck with a given studied share is fully studied; how many of given terms are not studied to the full yet; the practice raise of a round (the terms' points counted by the practice factor)
│   │   │   ├── progress_constants.dart              term points by mode, how much practice a term point gives, the share of a wrong answer, caps, thresholds, the studied value of a term never asked, base contribution
│   │   │   ├── quiz_mode.dart                       QuizMode enum (targetShown, nativeShown, write)
│   │   │   ├── retention_level.dart                 RetentionLevel enum
│   │   │   └── round_record.dart                    RoundRecord data class
│   │   ├── repository/
│   │   │   ├── deck_progress_repository.dart         deck_progress (practice, finished practices, dates; a stored share only for the tools' drills) + term_coverage (the studied value of each term) tables
│   │   │   └── language_stats_repository.dart        aggregate stats across languages
│   │   ├── services/
│   │   │   ├── progress_internal_service.dart        revision signal, internal providers
│   │   │   └── progress_service.dart                 public reads + writes; works out the studied share of each vocabulary deck from its terms (never stored); gives the ids of the general segments studied without a gap from the first; gives the studied value of the terms of one deck, and of every term of the language by term id
│   │   └── progress.dart                            barrel
│   │
│   └── saved_term/                                the terms a learner saved to the deck of their own
│       ├── repository/
│       │   └── saved_term_repository.dart            saved_term table (the saved terms of each learned language, with the time each was saved at)
│       ├── services/
│       │   ├── saved_term_internal_service.dart      revision signal, internal providers
│       │   └── saved_term_service.dart               SavedTermService (the saved terms as a deck, the last saved first; saves and removes a term)
│       └── saved_term.dart                          barrel
│
├── features/                                    — cross-cutting product features
│   ├── dev_tools/                                 dev infrastructure
│   │   ├── dev_tools.dart                         barrel
│   │   ├── model/
│   │   │   └── progress_seed.dart                   ProgressSeed (typed developer seed; coverage of each deck's terms)
│   │   └── services/
│   │       ├── seed_loader_service.dart              SeedLoaderService (seed asset → progress tables)
│   │       └── dev_data_service.dart                 DevDataService (wipe + seed + revision orchestration)
│   │
│   ├── pronunciation/                             term audio + web lookup cascade
│   │   ├── model/
│   │   │   ├── pronunciation_config.dart            per-language speech locales + define queries
│   │   │   └── pronunciation_route.dart             PronunciationRoute enum (voice → define → translate)
│   │   ├── services/
│   │   │   └── pronunciation_service.dart           PronunciationService (3-tier cascade owner)
│   │   └── pronunciation.dart                       barrel
│   │
│   └── quiz/                                      quiz round lifecycle
│       ├── model/
│       │   ├── deck_progress_gain.dart              DeckProgressGain, sealed: StudiedShareGain, StudiedShareHeldAtPickLimit, PracticeShareGain (how far a deck moved forward in a round: the share's end state and the points gained; none for a share picking can lift no further)
│       │   ├── missed_entry.dart                    MissedEntry (card + user typed answer)
│       │   ├── mode_selection.dart                  ModeSelection (mode + isTest)
│       │   ├── round_kind.dart                      RoundKind, sealed: DeckTrainingRound, DeckTestRound, TrainingOverDecksRound, SavedTermsRound, ConjugationRound, AgreementRound (the rules a round goes by and the data of its kind)
│       │   ├── round_state.dart                     RoundState (kind, title, mode, queue, scores, origin route)
│       │   ├── vocab_card.dart                      VocabCard extends CardModel
│       │   └── word_form_line.dart                  WordFormLine + ShownFormGroup (the forms of a word as a line of up to six words, as groups for tables and as accepted answers)
│       ├── services/
│       │   ├── agreement_round_builder_service.dart  AgreementRoundBuilderService (agreement queue builder)
│       │   ├── card_generation_service.dart          CardGenerationService (vocab card building)
│       │   ├── deck_progress_gain_builder_service.dart DeckProgressGainBuilderService (a deck's gain from its progress before a round and after it)
│       │   ├── quiz_options_service.dart             QuizOptionsService (multiple choice options)
│       │   ├── quiz_round_state_notifier_service.dart QuizRoundStateNotifierService (round state Notifier: a starter for each kind of round, the two answer methods, restart)
│       │   ├── quiz_service.dart                     QuizService (round provider, persist by the round's kind, the last round's deck progress gains, the stored studied values of the round's terms, how many of the terms a deck's training can ask are not studied to the full yet, whether the last round was a test not passed, end, nav state)
│       │   ├── quiz_utils_service.dart               QuizUtilsService (answer normalization/comparison, typed answers with word forms)
│       │   └── word_form_line_builder_service.dart   WordFormLineBuilderService (a word's line and groups of forms from its forms and its type's scheme)
│       ├── ui/
│       │   ├── answer_grid.dart                     LangwijAnswerGrid (the offered answers in two columns on one shared ground)
│       │   ├── answer_tile.dart                     LangwijAnswerTile (one answer, painting its part of the shared ground)
│       │   ├── display_english.dart                  English text display widget
│       │   └── mode_selection_sheet.dart             quiz mode picker bottom sheet; showLangwijQuestionCountSheet (the sheet of how many terms a round takes: the fixed counts, then the whole round, which is every term or, for a deck studied in part, only the terms left to study)
│       └── quiz.dart                                barrel
│
├── pages/                                       — screen-level slices
│   ├── deck_terms/                                the terms of one deck
│   │   └── ui/
│   │       └── deck_terms_page.dart                 DeckTermsPage (the one list of terms, for a deck of the dictionary and for the deck of saved terms: a title with the deck's name and the count of terms; under it the terms of the deck in one card, each with how far it is studied; what the deck of saved terms is where it holds none; opened by the list button of the deck's sheet)
│   │
│   ├── language/                                  language management (subslices)
│   │   ├── language/                                language settings subslice
│   │   │   └── ui/
│   │   │       └── language_page.dart                  language selection screen
│   │   └── picker/                                  language picker subslice
│   │       └── ui/
│   │           └── lang_picker_page.dart               language picker screen
│   │
│   ├── progress/                                  progress overview
│   │   ├── service/
│   │   │   └── progress_page_service.dart           ProgressPageService (reset language progress)
│   │   └── ui/
│   │       └── progress_page.dart                   progress stats + language progression screen
│   │
│   ├── quiz/                                      quiz screens (subslices)
│   │   ├── result/                                  quiz result subslice
│   │   │   ├── model/
│   │   │   │   └── result_missed_card.dart             ResultMissedCard (a card of the round answered wrong at least once, with every answer typed wrong for it)
│   │   │   ├── service/
│   │   │   │   └── result_missed_card_builder_service.dart ResultMissedCardBuilderService (the missed cards of a round, each once, in the order of their first wrong answer)
│   │   │   └── ui/
│   │   │       ├── result_cards_limit_note.dart        ResultCardsLimitNote widget (the danger note under a deck that cards can take no further)
│   │   │       ├── result_deck_progress_gain_block.dart ResultDeckProgressGainBlock widget (inside the score card: a deck's title with its practice box, the share's end state as a percent and as a bar, and the points gained)
│   │   │       ├── result_page.dart                    quiz result screen
│   │   │       ├── result_score_card.dart              ResultScoreCard widget (one card of two grounds: the counts of right and wrong answers on one line on the promo ground, and the progress of every deck of the round on the card ground)
│   │   │       └── result_term_list.dart               ResultTermList widget (a title and one card with a row for every term)
│   │   └── round/                                   quiz round subslice
│   │       └── ui/
│   │           ├── round_page.dart                     quiz round screen (the one path of every answer: card or no card, then record; the back button steps through the cards of the answers recorded)
│   │           ├── round_pick_answer_area.dart         RoundPickAnswerArea widget (the grid of offered answers; judges the picked one)
│   │           ├── round_question_card.dart            RoundQuestionCard widget (the word asked, its note, the hint for a pair of verbs)
│   │           ├── round_settings_sheet.dart           showRoundSettingsSheet (the sheet with the round's settings as toggles: skip correct cards, ask perfective too)
│   │           ├── round_typed_answer_area.dart        RoundTypedAnswerArea widget (one field for a word; for a pair of verbs two fields, or the imperfective one alone by the setting; judges what is typed; holds again what was typed once a card shown over it goes)
│   │           ├── term_example.dart                   TermExample widget (a term's example behind its label, its marked word in bold)
│   │           ├── term_forms_line.dart                TermFormsLine widget (a term's forms behind their label, in bold on two rows at most, with an icon button that opens the sheet of tables; of a pair of verbs, the imperfective's forms)
│   │           ├── term_forms_sheet.dart               showTermFormsSheet (the sheet with every form of a term's word in labelled tables)
│   │           ├── term_info_section.dart              TermInfoSection widget (a term's rank, type and specifics as one line with commas)
│   │           ├── term_labelled_line.dart             TermLabelledLine widget (a line of the term card behind its label: the label in italic, then its text in runs, accented or italic)
│   │           └── term_title.dart                     TermTitle widget (the word of a card as its title, capitalised)
│   │
│   ├── settings/                                  app settings
│   │   └── ui/
│   │       └── settings_page.dart                   settings screen
│   │
│   ├── tools/                                     tools — the drill levels of the learned language: conjugations + agreement
│   │   └── home/                                    tools page subslice
│   │       ├── service/
│   │       │   └── tools_page_service.dart             ToolsPageService (which tools stand unfolded, from the stored fold states, and the folding of a tool; the levels of the tools with their groups, each level with the name of its required segment while the vocabulary is not studied through it)
│   │       └── ui/
│   │           └── tools_page.dart                     tools page: the foldable drill levels of the learned language as a list, the localized names of the tools and of their groups, the start of a round from a group; for a language without tools, the danger note that says so
│   │
│   ├── specialized/                               specialized vocabulary
│   │   └── ui/
│   │       └── specialized_vocab_page.dart            the special page: groups of decks, each one card of two grounds with the name of the group on the promo ground and its decks as a list on the card ground; "My decks" first (the deck of saved terms: its way into a round, or what the deck is while it is empty), then the Specialized decks "In progress", then those "Available"
│   │
│   └── vocab/                                     main vocabulary screen
│       ├── model/
│       │   └── vocab_fold_state.dart                VocabFoldState (unfolded segment)
│       ├── service/
│       │   ├── vocab_fold_state_notifier_service.dart VocabFoldStateNotifierService (fold state for one app run, started from the training history)
│       │   └── vocab_page_service.dart              VocabPageService (fold state provider, segment sections)
│       └── ui/
│           └── vocab_deck_list_page.dart             foldable segments with their decks
│
├── widgets/                                     — reusable composed widgets
│   ├── drill/                                     drill practice display widgets (subslices)
│   │   ├── group_card/                              drill group card subslice
│   │   │   ├── model/
│   │   │   │   └── drill_group_card_data.dart           DrillGroupCardData (what the row of a drill group shows: name, count of words, preview, the stored record for the date of the last round)
│   │   │   ├── ui/
│   │   │   │   └── drill_group_card.dart                LangwijDrillGroupCard widget (one drill group as a row in the look of a deck, without icon and progress: name, count of words with preview, last round, chevron; the gap between rows as a margin the level turns on)
│   │   │   └── group_card.dart                        barrel (exports model/)
│   │   ├── level_card/                              drill level card subslice
│   │   │   ├── model/
│   │   │   │   └── drill_level_data.dart                DrillLevelData (what the card of a drill level shows: the tool it is, its name, its groups and, while the vocabulary segment it requires is not studied, the name of that segment)
│   │   │   ├── ui/
│   │   │   │   └── drill_level_card.dart               LangwijDrillLevelCard widget (one level as a card of two grounds: on the promo ground, where a tap folds it, its name in capitals, a caret and, between the two, the notice of its required vocabulary segment while that segment is not studied; under that row, while the level is unfolded and the segment not studied, a paragraph that recommends learning the decks up to it first; its groups as rows on the card ground while unfolded)
│   │   │   └── level_card.dart                        barrel (exports model/)
│   │   └── drill.dart                               slice barrel (re-exports group_card and level_card)
│   ├── term/                                      term display widgets
│   │   ├── service/
│   │   │   └── term_bug_report_subject_builder_service.dart  TermBugReportSubjectBuilderService (builds what a report says about the term of a card, from the card and the pair of languages: a term of the dictionary is filed under its id and the pair, with word, meaning, examples and id; a card of a drill of the tools under its word and meaning, with those two alone)
│   │   └── ui/
│   │       ├── term_actions_sheet.dart              showLangwijTermActionsSheet (the sheet of one term: saves it to the learner's own deck or removes it from there, and reports a fault in it)
│   │       ├── term_bug_report_sheet.dart           showLangwijTermBugReportSheet (opens the report sheet for one term, with the report form of that term once the pair of languages is read; opened from the sheet of a term)
│   │       └── term_row.dart                        LangwijTermRow widget (the row of a term on every screen that lists terms: word and meaning or every typed answer of the term on one line with the right answer, the studied percent with its thin bar where given, the gap between rows as a margin under the row that the list turns on; always with three dots at the end side that open the sheet of the term)
│   └── vocab/                                     vocabulary display widgets (subslices)
│       ├── daily_activity_card/                     activity card subslice
│       │   └── ui/
│       │       └── vocab_daily_activity_card.dart      daily activity card widget
│       ├── deck_card/                               deck card subslice
│       │   ├── model/
│       │   │   ├── vocab_deck_card_data.dart            VocabDeckCardData (the display data of a deck; for an empty deck of the learner's own, the text that stands in place of its names)
│       │   │   └── vocab_deck_study_phase.dart          VocabDeckStudyPhase enum (not started, studying, training)
│       │   ├── service/
│       │   │   └── vocab_deck_card_data_builder_service.dart VocabDeckCardDataBuilderService (display data of the decks of a segment; the display data of the deck of saved terms, with what the deck says of itself while it is empty)
│       │   ├── ui/
│       │   │   ├── vocab_deck_card.dart                 LangwijVocabDeckCard widget (one deck: icon, title, the count of terms with their names or the text its data carries in their place, progress, last round)
│       │   │   ├── vocab_deck_icon.dart                 LangwijVocabDeckIcon widget (deck glyph in a box on the controls surface)
│       │   │   └── vocab_deck_list.dart                 LangwijVocabDeckList widget (decks one under the other on a shared ground, as a segment joins them, with the gap between decks and none after the last)
│       │   └── deck_card.dart                         barrel (exports model/ + service/)
│       ├── elements/                                elements shared by the vocab widgets
│       │   └── ui/
│       │       ├── vocab_counted_name_list.dart         LangwijVocabCountedNameList widget (count of terms or decks + names; preview or full)
│       │       ├── vocab_deck_title_with_mastery_stars.dart LangwijVocabDeckTitleWithMasteryStars widget (a deck's title with the practice box at the end of its line for a fully studied deck)
│       │       ├── vocab_mastery_star.dart              LangwijVocabMasteryStar widget (one star of the practice box, by kind)
│       │       └── vocab_mastery_stars.dart             LangwijVocabMasteryStars widget (practice box: finished practices as stars; collapsed or expanded)
│       ├── refresh_choice/                          refresh choice subslice
│       │   ├── model/
│       │   │   └── vocab_refresh_deck_order.dart        VocabRefreshDeckOrder + VocabRefreshSortDirection (what the offered decks are sorted by, and in which direction)
│       │   ├── service/
│       │   │   └── vocab_refresh_deck_picker_service.dart VocabRefreshDeckPickerService (picks the decks offered for refreshing; draws the decks of a mix)
│       │   └── ui/
│       │       └── vocab_refresh_choice.dart            LangwijVocabRefreshChoice widget (what to train when a segment is refreshed: a mix and a few fully studied decks; the mix line and the sorting texts are still placeholders)
│       ├── segment_section/                         segment section subslice
│       │   ├── model/
│       │   │   └── vocab_segment_section_data.dart      VocabSegmentSectionData
│       │   ├── ui/
│       │   │   └── vocab_segment_section.dart           LangwijVocabSegmentSection widget (a segment as one card of two grounds: its header on the promo ground and, while unfolded, its decks on the card ground)
│       │   └── segment_section.dart                   barrel (exports model/)
│       ├── training_summary/                        training summary subslice
│       │   └── ui/
│       │       ├── vocab_mix_summary.dart               LangwijVocabMixSummary widget (the decks a mix is about to train, in the mode sheet: title + counted deck names + the shuffle button that asks for a new draw)
│       │       ├── vocab_saved_terms_summary.dart       LangwijVocabSavedTermsSummary widget (the deck of saved terms in the mode sheet: title, count with a preview of the names, list button; no progress)
│       │       └── vocab_training_summary.dart          LangwijVocabTrainingSummary widget (the deck the mode sheet is about to train: title, counted names, studied and mastery bars, practice box, list and test buttons)
│       └── vocab.dart                               slice barrel (re-exports deck_card, segment_section)
│
├── shared/                                      — infrastructure, no domain
│   ├── app/                                       app-infrastructure subslice group
│   │   ├── config/                                  app + language settings
│   │   │   ├── model/
│   │   │   │   ├── app_settings.dart                    AppSettings data class
│   │   │   │   ├── decay_formula.dart                   DecayFormula enum
│   │   │   │   ├── lang_codes.dart                      LangCodes (language code constants, flag + interface script lookups)
│   │   │   │   ├── lang_grammar_profile.dart            LangGrammarProfile (per-language grammar rules)
│   │   │   │   └── language_settings.dart               LanguageSettings data class
│   │   │   ├── repository/
│   │   │   │   ├── app_settings_repository.dart          app_settings table CRUD
│   │   │   │   └── language_settings_repository.dart     language_settings table CRUD
│   │   │   ├── services/
│   │   │   │   ├── config_internal_service.dart          revision signal of the settings, revision signal of the fold states of levels, DB + repo providers
│   │   │   │   └── config_service.dart                   public reads + mutations
│   │   │   └── config.dart                              barrel
│   │   │
│   │   ├── database/                                  SQLite infrastructure
│   │   │   ├── model/
│   │   │   │   └── db_schema.dart                       DbSchema (table + column name constants)
│   │   │   ├── services/
│   │   │   │   └── database_service.dart                DatabaseService (open, migration, provider)
│   │   │   └── database.dart                            barrel
│   │   │
│   │   ├── layout/                                    product layout constants
│   │   │   ├── model/
│   │   │   │   └── langwij_layout.dart                  LangwijLayout (product-specific dimensions)
│   │   │   └── layout.dart                              barrel
│   │   │
│   │   ├── routing/                                   route path constants
│   │   │   ├── model/
│   │   │   │   ├── app_routes.dart                      AppRoutes (route path strings)
│   │   │   │   └── deck_terms_route_args.dart           DeckTermsRouteArgs, sealed: DictionaryDeckTermsRouteArgs (the deck id and name), SavedDeckTermsRouteArgs (what the route of a deck's terms is opened with)
│   │   │   └── routing.dart                             barrel
│   │   │
│   │   ├── validators/                                startup validation
│   │   │   ├── model/
│   │   │   │   ├── config_validation_error.dart          ConfigValidationError
│   │   │   │   └── core_validation_ids.dart              CoreValidationIds
│   │   │   ├── services/
│   │   │   │   ├── config_validation_service.dart        ConfigValidationService (settings consistency checks)
│   │   │   │   └── startup_validation_service.dart       StartupValidationService (language pack validation)
│   │   │   └── validators.dart                          barrel
│   │   │
│   │   └── app.dart                                   barrel (re-exports all subslice barrels)
│   │
│   ├── bug_report/                                reports of faults, sent from the app to a list of a Trello board; nothing is stored in the app
│   │   ├── model/
│   │   │   ├── bug_report_detail.dart               BugReportDetail (one labelled line of a report; a line may be marked as read exactly as written)
│   │   │   ├── bug_report_subject.dart              BugReportSubject (what a report is about: the title it is filed under, the line the form shows, the labelled lines)
│   │   │   └── trello_report_access.dart            TrelloReportAccess (the key, the token and the list id of the Trello list, as the access file holds them; a value the file lacks is empty)
│   │   ├── repository/
│   │   │   ├── app_version_repository.dart          AppVersionRepository (the version of the installed app with its build number)
│   │   │   ├── bug_report_repository.dart           BugReportRepository interface (files one report by title and text)
│   │   │   ├── trello_bug_report_repository.dart    TrelloBugReportRepository (files a report as a card through Trello's API)
│   │   │   └── trello_report_access_repository.dart TrelloReportAccessRepository (reads the access from assets/data/trello_report_access.json, a bundled file git ignores; throws in an app built without it)
│   │   ├── services/
│   │   │   ├── bug_report_description_builder_service.dart  BugReportDescriptionBuilderService (the text of a report: comment, labelled lines, app version)
│   │   │   ├── bug_report_internal_service.dart     internal providers (the repositories)
│   │   │   └── bug_report_service.dart              BugReportService (sends a report; true when filed, false when not)
│   │   ├── ui/
│   │   │   ├── bug_report_form.dart                 LangwijBugReportForm widget (the content of the report sheet: what is reported, the comment, cancel and send; disabled while sending, closes the sheet when sent, stays open with the failure note when not)
│   │   │   ├── bug_report_send_failure_note.dart    LangwijBugReportSendFailureNote widget (the note of a report that could not be sent)
│   │   │   └── bug_report_sheet.dart                showLangwijBugReportSheet (opens the report sheet with the form its opener builds; says so after a report was sent)
│   │   └── bug_report.dart                          barrel (exports the two subject models and BugReportService)
│   │
│   ├── danger_note/                               a note in the danger mood
│   │   └── ui/
│   │       └── danger_note.dart                     LangwijDangerNote widget (a text on the promo surface in its danger variant, without a margin of its own; the limit note of the result page and the note of a language without tools take their look from it)
│   │
│   ├── date_format/                               date formatting utilities
│   │   ├── model/
│   │   │   └── relative_date.dart                   RelativeDate helper
│   │   └── date_format.dart                         barrel
│   │
│   ├── deck_icons/                                deck icon mappings
│   │   ├── model/
│   │   │   └── deck_icons.dart                      DeckIcons (deck ID → icon mapping)
│   │   └── deck_icons.dart                          barrel
│   │
│   ├── dev_section/                               dev mode gate + tools
│   │   ├── services/
│   │   │   ├── dev_section_gate_notifier_service.dart DevSectionGateNotifierService
│   │   │   └── dev_section_service.dart             DevSectionService (FlesselDevGate init)
│   │   ├── ui/
│   │   │   └── developer_gate_config_builder.dart   DeveloperGateConfigBuilder (password-gate config for the developer section)
│   │   └── dev_section.dart                         barrel
│   │
│   ├── flag/                                      country flag in a border
│   │   └── ui/
│   │       └── flag.dart                            LangwijFlag widget + LangwijFlagSize (the three sizes a flag is drawn at)
│   │
│   ├── keep_in_view/                              scroll-into-view for unfolded items
│   │   └── ui/
│   │       └── keep_unfolded_in_view.dart           LangwijKeepUnfoldedInView (keeps a newly unfolded item's top on screen)
│   │
│   ├── last_trained_row/                          the line on when something was last trained
│   │   └── ui/
│   │       └── last_trained_row.dart                LangwijLastTrainedRow widget (the label, a mark coloured by how fresh the last round is, and the date of that round told from today; the deck card and the row of a drill group show it)
│   │
│   ├── nav_bar/                                   bottom navigation bar
│   │   ├── model/
│   │   │   └── main_nav_destination.dart            MainNavDestination enum (bottom-bar destinations + route paths)
│   │   └── ui/
│   │       ├── langwij_header.dart                   LangwijHeader (the app's own top bar: back button, title, info icon of the main pages, end-side buttons; developer taps on settings)
│   │       ├── langwij_scaffold.dart                 LangwijScaffold (app scaffold with shared navbar + the app's header)
│   │       └── main_nav_bar.dart                    LangwijMainNavBar (navbar items + index resolver)
│   │
│   ├── promo_headed_card/                         one card of two parts, the promo ground over the card ground
│   │   └── ui/
│   │       └── promo_headed_card.dart               LangwijPromoHeadedCard widget (what is given for the promo ground on top, the smallest gap, what is given for the card ground under it, each part inside its own border and rounded only at the outer end of the card; the promo part alone when nothing is given for the card ground; brings the grounds, the borders, the radius, the shadow, the gap, the paddings and the margin, nothing else)
│   │
│   ├── promo_icon_card/                           promo card with icons behind its content
│   │   └── ui/
│   │       └── promo_icon_card.dart                 LangwijPromoIconCard widget + PromoCardBackgroundIcon (one background icon and its look)
│   │
│   └── text_case/                                 letter-case changes of texts
│       └── model/
│           └── text_case.dart                       LangwijTextCase (capital first letter)
│
└── l10n/                                        — localization (outside FSD — Flutter convention)
    ├── app_en.arb                                 English strings (template, source of truth for keys)
    ├── app_<code>.arb                             translations: ru, sr, de, fr, es, it, pt
    ├── app_localizations.dart                     generated l10n
    ├── app_localizations_<code>.dart              generated per language: en, ru, sr, de, fr, es, it, pt
    └── app_localizations_ext.dart                 hand-written extension methods
```

---

## Known Accepted Deviations

### Naming: `services/` plural (10 instances)

All service segment folders use plural `services/` instead of classel-standard singular `service/`. Accepted as-is — not scheduled for rename. Affects: entities (4), features/quiz (1), shared slices (5).
