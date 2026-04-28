import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/blog/blog_page.dart';
import 'features/cases/cases_page.dart';
import 'features/data_catalog/data_catalog_page.dart';
import 'features/home/home_page.dart';
import 'features/info/info_page.dart';
import 'l10n/app_localizations.dart';
import 'shared/app_shell.dart';
import 'theme/app_theme.dart';

class OpenTransportDataApp extends StatefulWidget {
  const OpenTransportDataApp({super.key});

  @override
  State<OpenTransportDataApp> createState() => _OpenTransportDataAppState();
}

class _OpenTransportDataAppState extends State<OpenTransportDataApp> {
  Locale _locale = const Locale('pl');

  void _setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Otwarte Dane Transportowe',
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<void> _onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');
    final path = uri.path == '' ? '/' : uri.path;
    final page = _pageForPath(path);

    return PageRouteBuilder<void>(
      settings: RouteSettings(name: path, arguments: settings.arguments),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) => AppShell(
        locale: _locale,
        onLocaleChanged: _setLocale,
        currentSection: page.section,
        child: page.child,
      ),
    );
  }

  _RoutedPage _pageForPath(String path) {
    if (path == '/') {
      return const _RoutedPage(section: AppSection.home, child: HomePage());
    }
    if (path == '/blog') {
      return const _RoutedPage(section: AppSection.blog, child: BlogPage());
    }
    if (path.startsWith('/blog/')) {
      final id = int.tryParse(path.split('/').last);
      if (id != null) {
        return _RoutedPage(
          section: AppSection.blog,
          child: BlogDetailPage(postId: id),
        );
      }
    }
    if (path == '/cases') {
      return const _RoutedPage(section: AppSection.cases, child: CasesPage());
    }
    if (path.startsWith('/cases/organizations/')) {
      final id = int.tryParse(path.split('/').last);
      if (id != null) {
        return _RoutedPage(
          section: AppSection.cases,
          child: OrganizationDetailPage(organizationId: id),
        );
      }
    }
    if (path == '/data') {
      return const _RoutedPage(
        section: AppSection.data,
        child: DataCatalogPage(),
      );
    }
    if (path.startsWith('/data/feeds/')) {
      final id = int.tryParse(path.split('/').last);
      if (id != null) {
        return _RoutedPage(
          section: AppSection.data,
          child: FeedCatalogDetailPage(organizationId: id),
        );
      }
    }
    if (path == '/info') {
      return const _RoutedPage(section: AppSection.info, child: InfoPage());
    }

    return _RoutedPage(
      section: AppSection.home,
      child: const HomePage(),
    );
  }
}

class _RoutedPage {
  const _RoutedPage({required this.section, required this.child});

  final AppSection section;
  final Widget child;
}
