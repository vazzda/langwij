import 'package:flessel/flessel.dart';
import 'package:flutter/material.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_header.dart';
import 'package:langwij/shared/nav_bar/ui/main_nav_bar.dart';

class LangwijScaffold extends StatelessWidget {
  static const FlesselSize _navBarSize = FlesselSize.s;

  final Widget child;
  final String? title;
  final VoidCallback? onBackPressed;
  final bool uppercaseTitle;

  const LangwijScaffold({
    super.key,
    required this.child,
    this.title,
    this.onBackPressed,
    this.uppercaseTitle = true,
  });

  static double navbarSpacer(BuildContext context) =>
      FlesselLayout.navbarSpacer(context, size: _navBarSize);

  @override
  Widget build(BuildContext context) {
    return FlesselScaffold(
      topBar: LangwijHeader(
        title: title,
        onBackPressed: onBackPressed,
        uppercaseTitle: uppercaseTitle,
      ),
      navBarItems: LangwijMainNavBar.items(context),
      navBarCurrentIndex: LangwijMainNavBar.currentIndex(context),
      navBarSize: _navBarSize,
      child: child,
    );
  }
}
