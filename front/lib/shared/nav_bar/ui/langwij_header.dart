import 'package:flessel/flessel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/dev_section/ui/developer_gate_config_builder.dart';
import 'package:langwij/shared/nav_bar/model/main_nav_destination.dart';
import 'package:langwij/shared/nav_bar/ui/main_nav_bar.dart';

/// What stands at the end side of the header.
sealed class _HeaderEndSide {
  const _HeaderEndSide();
}

/// The progress button and the settings button.
final class _ProgressAndSettingsButtons extends _HeaderEndSide {
  const _ProgressAndSettingsButtons();
}

/// One button that leaves the screen.
final class _ExitButton extends _HeaderEndSide {
  const _ExitButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;
}

/// No button.
final class _NoButtons extends _HeaderEndSide {
  const _NoButtons();
}

/// Langwij's own top bar, handed to the scaffold in place of the library's
/// default one: a back button when the screen has a way back, the title,
/// an info icon after the title on the pages that have info, and the
/// buttons of the end side. The header draws its ground and its bottom
/// border from the theme's top-bar values and keeps clear of the status bar
/// itself. On those pages a tap on the title or the icon opens the info.
class LangwijHeader extends StatefulWidget implements PreferredSizeWidget {
  /// The header of a screen of the app proper: the progress and settings
  /// buttons stand at its end side.
  const LangwijHeader({
    super.key,
    required this.title,
    this.onBackPressed,
    this.uppercaseTitle = true,
  }) : _endSide = const _ProgressAndSettingsButtons();

  /// The header of a screen the learner leaves by an exit button: that
  /// button alone stands at its end side.
  LangwijHeader.withExitButton({
    super.key,
    required this.title,
    required String exitTooltip,
    required VoidCallback onExitPressed,
    this.uppercaseTitle = true,
  })  : onBackPressed = null,
        _endSide = _ExitButton(tooltip: exitTooltip, onPressed: onExitPressed);

  /// The header with the title alone.
  const LangwijHeader.withTitleAlone({
    super.key,
    required this.title,
    this.uppercaseTitle = true,
  })  : onBackPressed = null,
        _endSide = const _NoButtons();

  /// The size tier of the header: it sets the header's height and the size
  /// of its buttons.
  static const FlesselSize _size = FlesselLayout.defaultTopBarSize;

  /// The title of the screen; no title is drawn without it.
  final String? title;

  /// Leads back from the screen; without it no back button is drawn.
  final VoidCallback? onBackPressed;

  final bool uppercaseTitle;
  final _HeaderEndSide _endSide;

  @override
  Size get preferredSize => Size.fromHeight(FlesselLayout.topBarHeight(_size));

  @override
  State<LangwijHeader> createState() => _LangwijHeaderState();
}

class _LangwijHeaderState extends State<LangwijHeader> {
  /// PLACEHOLDER. One sample text for every page that has info, outside the
  /// translation files; each page is to get its own text.
  static const String _sampleInfoText =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do '
      'eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim '
      'ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut '
      'aliquip ex ea commodo consequat.';

  int _settingsDevTapCount = 0;

  void _handleSettingsDevTap() {
    _settingsDevTapCount++;
    if (_settingsDevTapCount >= FlesselDevGate.tapCount) {
      _settingsDevTapCount = 0;
      FlesselDevGate.show(
        context,
        DeveloperGateConfigBuilder.buildForContext(context),
      );
    }
  }

  /// The info of the page a destination shows, or null for a page that has
  /// none.
  String? _infoTextOf(MainNavDestination? destination) {
    return switch (destination) {
      MainNavDestination.vocabulary ||
      MainNavDestination.specialized ||
      MainNavDestination.tools =>
        _sampleInfoText,
      MainNavDestination.language || null => null,
    };
  }

  void _showPageInfo(String infoText) {
    showFlesselBottomSheet<void>(
      context: context,
      title: widget.title,
      builder: (sheetContext) => Text(
        infoText,
        style: FlesselFonts.contentBody.copyWith(
          color: FlesselThemes.of(sheetContext).fg,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final ground = t.appBarBackground;
    final screenPaddingH = FlesselLayout.screenPaddingH(context);
    final title = widget.title;
    final onBackPressed = widget.onBackPressed;
    final infoText = _infoTextOf(LangwijMainNavBar.currentDestination(context));

    // The ground is painted without insetting the content, so the bottom
    // border lies within the header's height, and the height is set here,
    // so the header is as tall with no button as with several.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ground.color,
        gradient: ground.gradient,
        border: Border(
          bottom: BorderSide(
            color: t.appBarBorderColor,
            width: t.appBarBorderWidth,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: FlesselLayout.topBarHeight(LangwijHeader._size),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenPaddingH),
            child: Row(
              children: [
                if (onBackPressed != null) ...[
                  _buildIconButton(
                    icon: PhosphorIconsRegular.arrowLeft,
                    tooltip: l10n.back,
                    onPressed: onBackPressed,
                  ),
                  const FlesselGap.s(),
                ],
                Expanded(
                  child: _buildTitleWithInfoIcon(
                    title: title,
                    infoText: infoText,
                    l10n: l10n,
                  ),
                ),
                ..._buildEndSide(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The title and, directly after it, the info icon of a page that has
  /// info. On such a page the two are one tap area that opens the info. They
  /// take the room between the back button and the end side; the title gives
  /// way to the icon when the room is short.
  Widget _buildTitleWithInfoIcon({
    required String? title,
    required String? infoText,
    required AppLocalizations l10n,
  }) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        onTap: infoText == null ? null : () => _showPageInfo(infoText),
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) Flexible(child: _buildTitle(title)),
            if (infoText != null) _buildInfoIcon(l10n),
          ],
        ),
      ),
    );
  }

  /// The info icon, with the space that sets it apart from the title.
  Widget _buildInfoIcon(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(FlesselLayout.navbarIconPadding),
      child: Icon(
        PhosphorIconsFill.info,
        size: FlesselLayout.iconM,
        color: FlesselThemes.of(context).appBarIconColor,
        semanticLabel: l10n.pageInfoTooltip,
      ),
    );
  }

  /// The title on one line; a title too long for its room is cut with an
  /// ellipsis.
  Widget _buildTitle(String title) {
    final t = FlesselThemes.of(context);

    return Text(
      widget.uppercaseTitle ? title.toUpperCase() : title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: FlesselFonts.displayL.copyWith(color: t.appBarTitleColor),
    );
  }

  List<Widget> _buildEndSide(AppLocalizations l10n) {
    return switch (widget._endSide) {
      _ProgressAndSettingsButtons() => _buildProgressAndSettingsButtons(l10n),
      _ExitButton(:final tooltip, :final onPressed) => [
          _buildIconButton(
            icon: PhosphorIconsRegular.x,
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        ],
      _NoButtons() => const [],
    };
  }

  /// The progress button and the settings button. The button of the screen
  /// shown is drawn filled and leads nowhere; taps on the settings button in
  /// that state are counted towards the developer gate.
  List<Widget> _buildProgressAndSettingsButtons(AppLocalizations l10n) {
    final path = GoRouterState.of(context).uri.path;
    final iconColor = FlesselThemes.of(context).appBarIconColor;
    final isOnProgress = path == AppRoutes.progress;
    final isOnSettings = path == AppRoutes.settings;

    return [
      FlesselNavBarIcon(
        icon: PhosphorIconsRegular.chartLine,
        activeIcon: PhosphorIconsFill.chartLine,
        tooltip: l10n.navProgress,
        isEnabled: !isOnProgress,
        enabledColor: iconColor,
        disabledColor: iconColor,
        navbarSize: LangwijHeader._size,
        onPressed: () => context.go(AppRoutes.progress),
      ),
      FlesselNavBarIcon(
        icon: PhosphorIconsRegular.gearSix,
        activeIcon: PhosphorIconsFill.gearSix,
        tooltip: l10n.navSettings,
        isEnabled: !isOnSettings,
        enabledColor: iconColor,
        disabledColor: iconColor,
        navbarSize: LangwijHeader._size,
        onPressed: () => context.go(AppRoutes.settings),
        onDisabledTap: _handleSettingsDevTap,
      ),
    ];
  }

  /// A button of the header that is always active: an icon that acts on a
  /// tap.
  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    final iconColor = FlesselThemes.of(context).appBarIconColor;

    return FlesselNavBarIcon(
      icon: icon,
      tooltip: tooltip,
      isEnabled: true,
      enabledColor: iconColor,
      disabledColor: iconColor,
      navbarSize: LangwijHeader._size,
      onPressed: onPressed,
    );
  }
}
