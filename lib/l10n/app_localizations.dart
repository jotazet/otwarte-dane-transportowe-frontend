import 'package:flutter/widgets.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('pl'), Locale('en')];

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations not found in context');
    return localizations!;
  }

  static const _values = <String, Map<String, String>>{
    'pl': {
      'appName': 'Otwarte Dane Transportowe',
      'appNameEn': 'Open Transport Data',
      'blog': 'Blog',
      'cases': 'Sprawy',
      'data': 'Dane',
      'info': 'Informacje',
      'language': 'Język',
      'heroEyebrow': 'GTFS, GTFS-RT, SIRI i GBFS dla każdego',
      'heroTitle': 'Otwarty katalog danych transportu publicznego',
      'heroBody':
          'Publikuj, śledź i pobieraj dane transportowe w jednym miejscu. Aplikacja łączy publiczny katalog feedów, sprawy organizacji, blog oraz materiały informacyjne.',
      'browseData': 'Przeglądaj dane',
      'learnMore': 'Dowiedz się więcej',
      'sectionOverview': 'Główne obszary',
      'blogIntro':
          'Aktualności, poradniki i komunikaty o nowych źródłach danych.',
      'casesIntro':
          'Statusy spraw i historia kontaktu z organizatorami transportu.',
      'dataIntro':
          'Publiczny katalog opublikowanych feedów statycznych i realtime.',
      'infoIntro':
          'Opis projektu, standardów danych i zasad współpracy.',
      'apiReady': 'Gotowe pod API',
      'publicEndpoint': 'Publiczny endpoint',
      'requiresLogin': 'Wymaga logowania',
      'blogTitle': 'Blog projektu',
      'blogSubtitle':
          'Aktualności, poradniki i komunikaty pobierane bezpośrednio z API bloga.',
      'casesTitle': 'Sprawy i organizacje',
      'casesSubtitle':
          'Widok dla organizacji transportowych, dostawców danych i statusów spraw.',
      'dataTitle': 'Katalog danych',
      'dataSubtitle':
          'Publiczne feedy z linkami do pobrania danych statycznych i realtime.',
      'infoTitle': 'Informacje o projekcie',
      'infoSubtitle':
          'Statyczna część aplikacji bez API: misja, standardy i kontakt.',
      'plannedFeatures': 'Planowane elementy',
      'emptyState':
          'To jest szkielet widoku. Kolejny krok to podłączenie klienta API.',
      'staticFeeds': 'Feedy statyczne',
      'realtimeFeeds': 'Feedy realtime',
      'organizations': 'Organizacje',
      'providers': 'Dostawcy danych',
      'caseStatuses': 'Statusy spraw',
      'authHint':
          'Panele edycji będą widoczne zależnie od roli po dodaniu endpointu profilu użytkownika.',
      'footer':
          'Otwarte Dane Transportowe pomaga udostępniać dane transportu publicznego w spójny i otwarty sposób.',
      'postList': 'Lista wpisów',
      'postDetails': 'Szczegóły wpisu',
      'reactions': 'Reakcje',
      'blogEditor': 'Edytor Blogger/Admin',
      'organizationsDesc':
          'Region, strona internetowa, kontakt, dostawcy danych i najnowszy status.',
      'providersDesc':
          'Rekordy DataProvider zarządzane przez role Helper/Admin.',
      'caseStatusesDesc':
          'Historia statusów: wysłano prośbę, odmowa, otrzymano, przypomnienie i więcej.',
      'staticFeedsDesc':
          'GTFS, NeTEx i inne opublikowane feedy statyczne z licencją i datą cache.',
      'realtimeFeedsDesc':
          'Endpointy GTFS-RT, SIRI i GBFS pogrupowane według organizacji transportowej.',
      'openDataTitle': 'Otwarte dane',
      'openDataDesc':
          'Dlaczego otwarte feedy transportu publicznego są ważne dla pasażerów, miast i deweloperów.',
      'standardsTitle': 'Standardy',
      'standardsDesc':
          'Standardy statyczne i realtime: GTFS, GTFS-RT, NeTEx, SIRI i GBFS.',
      'collaborationTitle': 'Współpraca',
      'collaborationDesc':
          'Jak organizacje i dostawcy danych mogą dołączyć do katalogu.',
      'apiErrorTitle': 'Nie udało się pobrać danych',
      'apiErrorBody':
          'Serwer nie odpowiada!',
      'emptyListTitle': 'Brak danych',
      'emptyListBody': 'Brak danych',
      'latestStatus': 'Najnowszy status',
      'region': 'Region',
      'website': 'Strona',
      'contact': 'Kontakt',
      'updated': 'Zaktualizowano',
      'author': 'Autor',
      'tags': 'Tagi',
      'feedTypes': 'Typy danych',
      'feedGroups': 'Grupy feedów',
      'publicOrganization': 'Publiczna',
      'original': 'Oryginalny',
      'interval': 'Interwał',
      'actions': 'Akcje',
      'downloadFile': 'Pobierz plik',
      'copyLink': 'Kopiuj link',
      'openLinkError': 'Nie udało się otworzyć linku',
      'phone': 'Telefon',
      'name': 'Nazwa',
      'description': 'Opis',
      'license': 'Licencja',
      'search': 'Szukaj',
      'searchOrganizationRegion': 'Szukaj po organizacji lub regionie',
      'all': 'Wszystkie',
      'filterRegion': 'Region',
      'filterStatus': 'Status',
      'filterProvider': 'Dostawca',
      'filterStaticFeeds': 'Feedy statyczne',
      'filterRealtimeFeeds': 'Feedy realtime',
    },
    'en': {
      'appName': 'Open Transport Data',
      'appNameEn': 'Otwarte Dane Transportowe',
      'blog': 'Blog',
      'cases': 'Cases',
      'data': 'Data',
      'info': 'Information',
      'language': 'Language',
      'heroEyebrow': 'GTFS, GTFS-RT, SIRI and GBFS for everyone',
      'heroTitle': 'An open catalog of public transport data',
      'heroBody':
          'Publish, track and download transport data in one place. The app brings together a public feed catalog, organization cases, a blog and static guidance.',
      'browseData': 'Browse data',
      'learnMore': 'Learn more',
      'sectionOverview': 'Main areas',
      'blogIntro':
          'News, guides and announcements about new data sources.',
      'casesIntro':
          'Case statuses and contact history with transport organizations.',
      'dataIntro':
          'A public catalog of published static and realtime feeds.',
      'infoIntro':
          'Project description, data standards and collaboration rules.',
      'apiReady': 'API ready',
      'publicEndpoint': 'Public endpoint',
      'requiresLogin': 'Requires login',
      'blogTitle': 'Project blog',
      'blogSubtitle':
          'News, guides and announcements loaded directly from the blog API.',
      'casesTitle': 'Cases and organizations',
      'casesSubtitle':
          'A view for transport organizations, data providers and case statuses.',
      'dataTitle': 'Data catalog',
      'dataSubtitle':
          'Public feeds with static and realtime download links.',
      'infoTitle': 'Project information',
      'infoSubtitle':
          'Static app content without API: mission, standards and contact.',
      'plannedFeatures': 'Planned elements',
      'emptyState':
          'This is a view scaffold. The next step is connecting the API client.',
      'staticFeeds': 'Static feeds',
      'realtimeFeeds': 'Realtime feeds',
      'organizations': 'Organizations',
      'providers': 'Data providers',
      'caseStatuses': 'Case statuses',
      'authHint':
          'Editing panels will be shown by role after a user profile endpoint is added.',
      'footer':
          'Open Transport Data helps publish public transport data in a consistent and open way.',
      'postList': 'Post list',
      'postDetails': 'Post details',
      'reactions': 'Reactions',
      'blogEditor': 'Blogger/Admin editor',
      'organizationsDesc':
          'Region, website, contact, data providers and latest status.',
      'providersDesc':
          'DataProvider records managed by Helper/Admin roles.',
      'caseStatusesDesc':
          'Status history: requested, denial, received, reminder and more.',
      'staticFeedsDesc':
          'GTFS, NeTEx and other published static feeds with license and cache date.',
      'realtimeFeedsDesc':
          'GTFS-RT, SIRI and GBFS endpoints grouped by transport organization.',
      'openDataTitle': 'Open data',
      'openDataDesc':
          'Why open public transport feeds matter for passengers, cities and developers.',
      'standardsTitle': 'Standards',
      'standardsDesc':
          'Static and realtime standards: GTFS, GTFS-RT, NeTEx, SIRI and GBFS.',
      'collaborationTitle': 'Collaboration',
      'collaborationDesc':
          'How organizations and data providers can join the catalog.',
      'apiErrorTitle': 'Could not load data',
      'apiErrorBody':
          'Check that the backend is running and API_BASE_URL points to the correct address.',
      'emptyListTitle': 'No data',
      'emptyListBody': 'The API responded successfully, but the list is empty.',
      'latestStatus': 'Latest status',
      'region': 'Region',
      'website': 'Website',
      'contact': 'Contact',
      'updated': 'Updated',
      'author': 'Author',
      'tags': 'Tags',
      'feedTypes': 'Data types',
      'feedGroups': 'Feed groups',
      'publicOrganization': 'Public',
      'original': 'Original',
      'interval': 'Interval',
      'actions': 'Actions',
      'downloadFile': 'Download file',
      'copyLink': 'Copy link',
      'openLinkError': 'Could not open the link',
      'phone': 'Phone',
      'name': 'Name',
      'description': 'Description',
      'license': 'License',
      'search': 'Search',
      'searchOrganizationRegion': 'Search by organization or region',
      'all': 'All',
      'filterRegion': 'Region',
      'filterStatus': 'Status',
      'filterProvider': 'Provider',
      'filterStaticFeeds': 'Static feeds',
      'filterRealtimeFeeds': 'Realtime feeds',
    },
  };

  String t(String key) => _values[locale.languageCode]?[key] ?? _values['pl']![key]!;
}

class AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .map((supportedLocale) => supportedLocale.languageCode)
        .contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
