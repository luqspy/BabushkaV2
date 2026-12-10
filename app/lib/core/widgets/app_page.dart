import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_theme.dart';

/// A labelled button for the top row of a page, e.g. "Reminders".
typedef PageAction = ({IconData icon, String label, VoidCallback onPressed});

/// Standard page for senior and caregiver screens.
///
/// - "Back" and "Settings" are labelled buttons pinned at the top, so the
///   safe exit is always on screen (G5, G10). A Material AppBar is not used
///   because it has a fixed height and an icon-only back arrow.
/// - The title (with an optional muted [lead] line above it) scrolls with the
///   content, so very large text never squeezes the page.
/// - [band] puts the top row and title on a dark green header band (senior
///   home, after Grab). Other pages sit on plain warm paper.
/// - [bottom] (e.g. SOS) is pinned below the list, away from the edge (G7);
///   [bottomBar] (navigation) runs full width under it.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.lead,
    this.semanticTitle,
    this.subtitle,
    this.showSettings = true,
    this.actions = const [],
    this.band = false,
    this.hero,
    this.onBack,
    this.bottom,
    this.bottomBar,
  });

  /// Muted first line of a two-line title, e.g. "Hello".
  final String? lead;
  final String title;

  /// What screen readers announce for a two-line title, if joining
  /// [lead] and [title] with a full stop would read badly.
  final String? semanticTitle;

  /// One short line under the title (G17).
  final String? subtitle;
  final List<Widget> children;
  final bool showSettings;

  /// Extra labelled buttons shown before "Settings".
  final List<PageAction> actions;
  final bool band;

  /// An illustration shown above the title (onboarding, empty states).
  final Widget? hero;

  /// Replaces what "Back" does, e.g. the previous step of a form. When set,
  /// "Back" shows even on the first page.
  final VoidCallback? onBack;
  final Widget? bottom;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final canGoBack = onBack != null || GoRouter.of(context).canPop();
    final hasNavRow = canGoBack || showSettings || actions.isNotEmpty;
    final colors = BabushkaColors.of(context);
    final bandColor = colors.highContrast
        ? Theme.of(context).colorScheme.primary
        : AppTokens.band;

    Widget constrained(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTokens.readingWidth),
        child: child,
      ),
    );

    final navRow = hasNavRow
        ? _NavRow(
            showBack: canGoBack,
            onBack: onBack,
            showSettings: showSettings,
            actions: actions,
            onBand: band,
          )
        : null;

    final heading = _Heading(
      lead: lead,
      title: title,
      semanticTitle: semanticTitle,
      subtitle: subtitle,
      onBand: band,
    );

    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        band ? AppTokens.gap * 1.5 : 0,
        AppTokens.pagePadding,
        AppTokens.pagePadding * 1.5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!band) ...[
            if (hero != null) ...[
              Center(child: hero),
              const SizedBox(height: AppTokens.gap),
            ],
            heading,
            const SizedBox(height: AppTokens.gap * 1.5),
          ],
          ...children,
        ],
      ),
    );

    final Widget body;
    if (band) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: bandColor,
            child: SafeArea(
              bottom: false,
              child: navRow == null
                  ? const SizedBox(height: 8)
                  : constrained(navRow),
            ),
          ),
          Expanded(
            child: ListView(
              key: PageStorageKey<String>('page:$title'),
              padding: EdgeInsets.zero,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: bandColor,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppTokens.radius),
                    ),
                  ),
                  child: constrained(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.pagePadding,
                        8,
                        AppTokens.pagePadding,
                        AppTokens.gap * 1.5,
                      ),
                      child: heading,
                    ),
                  ),
                ),
                constrained(content),
              ],
            ),
          ),
        ],
      );
    } else {
      body = SafeArea(
        bottom: false,
        child: constrained(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?navRow,
              Expanded(
                child: ListView(
                  // Each page keeps its own scroll position instead of
                  // opening where the previous page was scrolled to.
                  key: PageStorageKey<String>('page:$title'),
                  padding: EdgeInsets.only(
                    top: hasNavRow ? 8 : AppTokens.pagePadding,
                  ),
                  children: [content],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final scaffold = Scaffold(
      backgroundColor: Colors.transparent,
      body: body,
      bottomNavigationBar: bottom == null && bottomBar == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bottom != null)
                  SafeArea(
                    top: false,
                    bottom: bottomBar == null,
                    minimum: EdgeInsets.fromLTRB(
                      AppTokens.pagePadding,
                      8,
                      AppTokens.pagePadding,
                      bottomBar == null ? AppTokens.pagePadding : 12,
                    ),
                    child: constrained(
                      SizedBox(width: double.infinity, child: bottom),
                    ),
                  ),
                ?bottomBar,
              ],
            ),
    );

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: scaffold,
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.lead,
    required this.title,
    required this.semanticTitle,
    required this.subtitle,
    required this.onBand,
  });

  final String? lead;
  final String title;
  final String? semanticTitle;
  final String? subtitle;
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final strong = onBand ? Colors.white : null;
    final muted = onBand ? AppTokens.onBandMuted : colors.muted;

    final Widget titleBlock = lead == null
        ? Semantics(
            header: true,
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(color: strong),
            ),
          )
        : Semantics(
            header: true,
            label: semanticTitle ?? '$lead. $title',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lead!,
                  style: text.headlineSmall
                      ?.weighted(FontWeight.w400)
                      .copyWith(color: muted),
                ),
                Text(
                  title,
                  style: text.headlineMedium?.copyWith(color: strong),
                ),
              ],
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleBlock,
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: text.bodyLarge?.copyWith(color: muted)),
        ],
      ],
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.showBack,
    this.onBack,
    required this.showSettings,
    required this.actions,
    required this.onBand,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final bool showSettings;
  final List<PageAction> actions;
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trailing = [
      ...actions,
      if (showSettings)
        (
          icon: Icons.settings_rounded,
          label: l10n.settings,
          onPressed: () => context.push('/settings'),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding - 8,
        8,
        AppTokens.pagePadding - 8,
        0,
      ),
      // Lays out in a row when it fits, stacks when text is large.
      child: OverflowBar(
        alignment: showBack
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.start,
        children: [
          if (showBack)
            _RoundIconButton(
              icon: Icons.arrow_back_rounded,
              label: l10n.back,
              onBand: onBand,
              onPressed: onBack ?? () => context.pop(),
            ),
          if (trailing.isNotEmpty)
            Wrap(
              children: [
                for (final a in trailing)
                  _RoundIconButton(
                    icon: a.icon,
                    label: a.label,
                    onBand: onBand,
                    onPressed: a.onPressed,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A round white icon button with its label kept beside it, so nobody has
/// to guess what the symbol means (G10, G16).
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.onBand,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: onBand ? Colors.white : scheme.onSurface,
        overlayColor: onBand ? Colors.white : null,
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppTokens.minSecondaryTarget,
            height: AppTokens.minSecondaryTarget,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
              border: onBand
                  ? null
                  : Border.all(color: colors.interactiveBorder, width: 2),
            ),
            child: Icon(
              icon,
              size: AppTokens.iconSize,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          // Wraps instead of overflowing at the largest text sizes.
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}
