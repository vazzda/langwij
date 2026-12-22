import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/boot/main_screen.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/pages/language/language/ui/language_page.dart';
import 'package:langwij/pages/progress/ui/progress_page.dart';
import 'package:langwij/pages/settings/ui/settings_page.dart';
import 'package:langwij/pages/specialized/ui/specialized_vocab_page.dart';
import 'package:langwij/pages/tools/home/ui/tools_page.dart';
import 'package:langwij/pages/vocab/ui/vocab_deck_list_page.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';

/// Shows one main screen under the header and the navigation bar that all
/// main screens share, and keeps every main screen it has shown.
///
/// The router hands this host over on every main route, under one page key,
/// so the host lives on while the learner moves between main screens and
/// only learns which screen to show. A main screen is built when it is first
/// shown and then stays built, with its scroll position and its state; a
/// screen that is not shown is neither drawn nor tappable.
class LangwijMainScreensHost extends ConsumerStatefulWidget {
  const LangwijMainScreensHost({super.key, required this.shownMainScreen});

  final MainScreen shownMainScreen;

  @override
  ConsumerState<LangwijMainScreensHost> createState() =>
      _LangwijMainScreensHostState();
}

class _LangwijMainScreensHostState
    extends ConsumerState<LangwijMainScreensHost> {
  /// The main screens that stand built: every one shown so far.
  late final Set<MainScreen> _keptMainScreens = {widget.shownMainScreen};

  @override
  void didUpdateWidget(LangwijMainScreensHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _keptMainScreens.add(widget.shownMainScreen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _dropHiddenMainScreensWhenLanguagePairChanges();

    return LangwijScaffold(
      title: _titleOfMainScreen(widget.shownMainScreen, l10n),
      child: IndexedStack(
        index: widget.shownMainScreen.index,
        // Every screen is given the room the scaffold gives its content.
        sizing: StackFit.passthrough,
        children: [
          for (final mainScreen in MainScreen.values)
            _keptMainScreens.contains(mainScreen)
                ? _buildKeptMainScreen(mainScreen)
                : const SizedBox.shrink(),
        ],
      ),
    );
  }

  /// A main screen kept from another pair of languages would stand at that
  /// pair's place in its lists. So when the pair changes, only the shown
  /// screen stays kept, and every other is built anew when next shown.
  void _dropHiddenMainScreensWhenLanguagePairChanges() {
    ref.listen(
      ConfigService.languageSettings.select((asyncLanguageSettings) {
        final languageSettings = asyncLanguageSettings.valueOrNull;
        return (languageSettings?.targetLang, languageSettings?.nativeLang);
      }),
      (_, _) => setState(() {
        _keptMainScreens
          ..clear()
          ..add(widget.shownMainScreen);
      }),
    );
  }

  /// A kept main screen. No scroll controller is handed down to it, so a
  /// list of the screen that brings none makes its own, and the kept
  /// screens do not share the one controller of the route.
  Widget _buildKeptMainScreen(MainScreen mainScreen) {
    return PrimaryScrollController.none(
      child: switch (mainScreen) {
        MainScreen.vocabulary => const VocabDeckListPage(),
        MainScreen.specialized => const SpecializedVocabPage(),
        MainScreen.tools => const ToolsPage(),
        MainScreen.language => const LanguagePage(),
        MainScreen.progress => const ProgressPage(),
        MainScreen.settings => const SettingsPage(),
      },
    );
  }

  /// The title the header shows over [mainScreen]. Specialized bears the
  /// name its segment has in the language the learner speaks, and its
  /// fixed title while that name is not read or the language gives none.
  String _titleOfMainScreen(MainScreen mainScreen, AppLocalizations l10n) {
    return switch (mainScreen) {
      MainScreen.vocabulary => l10n.navVocabulary,
      MainScreen.specialized =>
        ref.watch(DictionaryService.nameOfSpecializedDeckSegment).valueOrNull ??
            l10n.navSpecialized,
      MainScreen.tools => l10n.navTools,
      MainScreen.language => l10n.navLanguage,
      MainScreen.progress => l10n.navProgress,
      MainScreen.settings => l10n.settingsTitle,
    };
  }
}
