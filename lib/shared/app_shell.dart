import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_localizations.dart';

enum AppSection { home, blog, cases, data, info }

class AppShell extends StatelessWidget {
  const AppShell({
    required this.locale,
    required this.onLocaleChanged,
    required this.currentSection,
    required this.child,
    super.key,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;
  final AppSection currentSection;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = _destinations(l10n);
    final selectedIndex = destinations.indexWhere(
      (destination) => destination.section == currentSection,
    );
    final isWide = MediaQuery.sizeOf(context).width >= 880;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: isWide ? 32 : 16,
        title: Row(
          children: [
            _BrandTitle(onTap: () => _openSection(context, AppSection.home)),
            if (isWide) ...[
              const SizedBox(width: 28),
              for (final destination in destinations.skip(1))
                _TopNavButton(
                  label: destination.label,
                  selected: destination.section == currentSection,
                  onPressed: () => _openSection(context, destination.section),
                ),
            ],
          ],
        ),
        actions: [
          const SizedBox(width: 8),
          _LanguageMenu(
            locale: locale,
            onLocaleChanged: onLocaleChanged,
          ),
          const SizedBox(width: 16),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      drawer: isWide
          ? null
          : NavigationDrawer(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                Navigator.of(context).pop();
                _openSection(context, destinations[index].section);
              },
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 16, 12),
                  child: Text(
                    l10n.t('appName'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                for (final destination in destinations)
                  NavigationDrawerDestination(
                    icon: Icon(destination.icon),
                    label: Text(destination.label),
                  ),
              ],
            ),
      body: SelectionArea(child: child),
    );
  }

  void _openSection(BuildContext context, AppSection section) {
    final route = routeForSection(section);
    if (ModalRoute.of(context)?.settings.name == route) {
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  List<_Destination> _destinations(AppLocalizations l10n) {
    return [
      _Destination(AppSection.home, l10n.t('appName'), Icons.home_outlined),
      _Destination(AppSection.blog, l10n.t('blog'), Icons.article_outlined),
      _Destination(AppSection.cases, l10n.t('cases'), Icons.rule_folder_outlined),
      _Destination(AppSection.data, l10n.t('data'), Icons.dataset_outlined),
      _Destination(AppSection.info, l10n.t('info'), Icons.info_outline),
    ];
  }
}

String routeForSection(AppSection section) {
  return switch (section) {
    AppSection.home => '/',
    AppSection.blog => '/blog',
    AppSection.cases => '/cases',
    AppSection.data => '/data',
    AppSection.info => '/info',
  };
}

class _Destination {
  const _Destination(this.section, this.label, this.icon);

  final AppSection section;
  final String label;
  final IconData icon;
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle({required this.onTap});

  static const _logoPath = 'assets/branding/odt_logo_filled.svg';

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: kToolbarHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                _logoPath,
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.primary,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.t('appName'),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopNavButton extends StatelessWidget {
  const _TopNavButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _HoverUnderlineNavButton(
      label: label,
      selected: selected,
      selectedColor: colorScheme.primary,
      hoverColor: colorScheme.primary.withValues(alpha: 0.55),
      textColor: selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
      onPressed: onPressed,
    );
  }
}

class _HoverUnderlineNavButton extends StatefulWidget {
  const _HoverUnderlineNavButton({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.hoverColor,
    required this.textColor,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final Color hoverColor;
  final Color textColor;
  final VoidCallback onPressed;

  @override
  State<_HoverUnderlineNavButton> createState() =>
      _HoverUnderlineNavButtonState();
}

class _HoverUnderlineNavButtonState extends State<_HoverUnderlineNavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final underlineColor = widget.selected
        ? widget.selectedColor
        : _hovered
            ? widget.hoverColor
            : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onPressed,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          height: kToolbarHeight,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: underlineColor, width: 2),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: widget.textColor,
                  fontWeight:
                      widget.selected ? FontWeight.w600 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({
    required this.locale,
    required this.onLocaleChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = switch (locale.languageCode) {
      'en' => 'English',
      _ => 'Polski',
    };

    return PopupMenuButton<String>(
      tooltip: label,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      onSelected: (languageCode) => onLocaleChanged(Locale(languageCode)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'pl', child: Text('Polski')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
      child: Container(
        width: 128,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, size: 20, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
