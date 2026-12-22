import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/boot/main_screen.dart';
import 'package:langwij/boot/main_screens_host.dart';
import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/pages/deck_terms/ui/deck_terms_page.dart';
import 'package:langwij/pages/language/picker/ui/lang_picker_page.dart';
import 'package:langwij/pages/quiz/result/ui/result_page.dart';
import 'package:langwij/pages/quiz/round/ui/round_page.dart';

/// The key of the one page that holds the main screens.
const ValueKey<String> _keyOfMainScreensPage = ValueKey<String>('main_screens');

/// The page of a main route. Every main route hands the router a page under
/// the same key, so that a move between main screens updates the one page
/// in place: its host lives on and is only told which screen to show.
Page<void> _mainScreensPage(MainScreen shownMainScreen) {
  return NoTransitionPage<void>(
    key: _keyOfMainScreensPage,
    child: LangwijMainScreensHost(shownMainScreen: shownMainScreen),
  );
}

Page<void> _slidePage(BuildContext context, Widget child, GoRouterState state) {
  final scaffoldBg = FlesselThemes.of(context).scaffoldBackground;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: Container(
      color: scaffoldBg.colorValue,
      child: child,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      final slideTween = Tween(begin: begin, end: end).chain(
        CurveTween(curve: Curves.easeInOut),
      );
      final fadeTween = Tween(begin: 0.5, end: 1.0).chain(
        CurveTween(curve: Curves.easeIn),
      );
      return SlideTransition(
        position: animation.drive(slideTween),
        child: FadeTransition(
          opacity: animation.drive(fadeTween),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 150),
    reverseTransitionDuration: const Duration(milliseconds: 150),
  );
}

GoRouter createAppRouter({required bool isLanguageConfigured}) {
  return GoRouter(
    initialLocation: isLanguageConfigured ? AppRoutes.home : AppRoutes.language,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            _mainScreensPage(MainScreen.vocabulary),
      ),
      GoRoute(
        path: AppRoutes.language,
        pageBuilder: (context, state) =>
            _mainScreensPage(MainScreen.language),
      ),
      GoRoute(
        path: AppRoutes.progress,
        pageBuilder: (context, state) =>
            _mainScreensPage(MainScreen.progress),
      ),
      GoRoute(
        path: AppRoutes.tools,
        pageBuilder: (context, state) => _mainScreensPage(MainScreen.tools),
      ),
      GoRoute(
        path: AppRoutes.specialized,
        pageBuilder: (context, state) =>
            _mainScreensPage(MainScreen.specialized),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) =>
            _mainScreensPage(MainScreen.settings),
      ),
GoRoute(
        path: AppRoutes.langPicker,
        pageBuilder: (context, state) => _slidePage(
          context,
          LangPickerPage(mode: state.extra as LangPickerMode),
          state,
        ),
      ),
      GoRoute(
        path: AppRoutes.deckTerms,
        pageBuilder: (context, state) => _slidePage(
          context,
          DeckTermsPage(args: state.extra as DeckTermsRouteArgs),
          state,
        ),
      ),
      GoRoute(
        path: AppRoutes.round,
        pageBuilder: (context, state) => _slidePage(
          context,
          const RoundPage(),
          state,
        ),
      ),
      GoRoute(
        path: AppRoutes.result,
        pageBuilder: (context, state) => _slidePage(
          context,
          const ResultPage(),
          state,
        ),
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      final message = state.error != null ? '${state.error}' : (l10n?.pageNotFound ?? '');
      return Scaffold(
        body: Center(
          child: Text(message),
        ),
      );
    },
  );
}
