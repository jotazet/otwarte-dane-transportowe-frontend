import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/api_state.dart';
import '../../shared/page_header.dart';

class DataCatalogPage extends StatelessWidget {
  const DataCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _PageScaffold(
      children: [
        PageHeader(
          title: l10n.t('dataTitle'),
          subtitle: l10n.t('dataSubtitle'),
          icon: Icons.dataset_outlined,
        ),
        const SizedBox(height: 24),
        ApiState<Map<String, dynamic>>(
          future: ApiClient.instance.fetchFeedCatalog(),
          builder: (context, organizations) => _FeedCatalogTable(
            organizations: organizations,
          ),
        ),
      ],
    );
  }
}

class FeedCatalogDetailPage extends StatelessWidget {
  const FeedCatalogDetailPage({required this.organizationId, super.key});

  final int organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _PageScaffold(
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: ApiClient.instance.fetchFeedCatalogOrganization(organizationId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.t('apiErrorTitle')),
                ),
              );
            }

            final organization = snapshot.data!;
            final feeds = _mapList(organization['feeds']);
            final gbfsFeeds = _mapList(organization['gbfs_feeds']);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: _text(organization['transport_organization']),
                  subtitle: '${l10n.t('region')}: ${_text(organization['region'])}',
                  icon: Icons.dataset_outlined,
                ),
                const SizedBox(height: 24),
                _DetailsCard(
                  children: [
                    _DetailRow(label: l10n.t('website'), value: _text(organization['website'])),
                    _DetailRow(label: l10n.t('contact'), value: _text(organization['contact_email'])),
                    _DetailRow(label: l10n.t('phone'), value: _text(organization['phone_number'])),
                  ],
                ),
                if (feeds.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(l10n.t('staticFeeds'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _FeedsTable(feeds: feeds),
                ],
                if (gbfsFeeds.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('GBFS', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _GbfsFeedsTable(feeds: gbfsFeeds),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FeedCatalogTable extends StatefulWidget {
  const _FeedCatalogTable({required this.organizations});

  final List<Map<String, dynamic>> organizations;

  @override
  State<_FeedCatalogTable> createState() => _FeedCatalogTableState();
}

class _FeedCatalogTableState extends State<_FeedCatalogTable> {
  String? _staticType;
  String? _realtimeType;
  _SortColumn _sortColumn = _SortColumn.organization;
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final staticTypes = _unique(
      widget.organizations.expand((item) => _stringList(item['static_types'])),
    );
    final realtimeTypes = _unique(
      widget.organizations.expand((item) => _stringList(item['dynamic_types'])),
    );
    final filteredOrganizations = widget.organizations.where(_matches).toList()
      ..sort(_compareOrganizations);

    return _FullWidthTable(
      child: DataTable(
        showCheckboxColumn: false,
        columns: [
          DataColumn(
            label: _SortHeader(
              label: l10n.t('organizations'),
              active: _sortColumn == _SortColumn.organization,
              ascending: _sortAscending,
              onTap: () => _setSort(_SortColumn.organization),
            ),
          ),
          DataColumn(
            label: _SortHeader(
              label: l10n.t('region'),
              active: _sortColumn == _SortColumn.region,
              ascending: _sortAscending,
              onTap: () => _setSort(_SortColumn.region),
            ),
          ),
          DataColumn(
            label: _HeaderFilter(
              label: l10n.t('staticFeeds'),
              value: _staticType,
              values: staticTypes,
              onChanged: (value) => setState(() => _staticType = value),
            ),
          ),
          DataColumn(
            label: _HeaderFilter(
              label: l10n.t('realtimeFeeds'),
              value: _realtimeType,
              values: realtimeTypes,
              onChanged: (value) => setState(() => _realtimeType = value),
            ),
          ),
        ],
        rows: [
          for (final organization in filteredOrganizations)
            DataRow(
              onSelectChanged: (_) => Navigator.of(context).pushNamed(
                '/data/feeds/${organization['id']}',
              ),
              cells: [
                DataCell(Text(_text(organization['transport_organization']))),
                DataCell(Text(_text(organization['region']))),
                DataCell(Text(_stringList(organization['static_types']).join(', '))),
                DataCell(Text(_stringList(organization['dynamic_types']).join(', '))),
              ],
            ),
        ],
      ),
    );
  }

  bool _matches(Map<String, dynamic> organization) {
    final staticTypes = _stringList(organization['static_types']);
    final realtimeTypes = _stringList(organization['dynamic_types']);

    final matchesStatic = _staticType == null || staticTypes.contains(_staticType);
    final matchesRealtime =
        _realtimeType == null || realtimeTypes.contains(_realtimeType);

    return matchesStatic && matchesRealtime;
  }

  int _compareOrganizations(
    Map<String, dynamic> first,
    Map<String, dynamic> second,
  ) {
    final firstValue = switch (_sortColumn) {
      _SortColumn.organization => _text(first['transport_organization']),
      _SortColumn.region => _text(first['region']),
    };
    final secondValue = switch (_sortColumn) {
      _SortColumn.organization => _text(second['transport_organization']),
      _SortColumn.region => _text(second['region']),
    };
    final result = firstValue.toLowerCase().compareTo(secondValue.toLowerCase());
    return _sortAscending ? result : -result;
  }

  void _setSort(_SortColumn column) {
    setState(() {
      if (_sortColumn == column) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = column;
        _sortAscending = true;
      }
    });
  }
}

enum _SortColumn { organization, region }

class _SortHeader extends StatelessWidget {
  const _SortHeader({
    required this.label,
    required this.active,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool ascending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        const SizedBox(width: 4),
        IconButton(
          constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          padding: EdgeInsets.zero,
          tooltip: label,
          onPressed: onTap,
          icon: Icon(
            active
                ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
                : Icons.sort_by_alpha,
            size: 18,
            color: active ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HeaderFilter extends StatelessWidget {
  const _HeaderFilter({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isActive = value != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          tooltip: label,
          icon: Icon(
            isActive ? Icons.filter_alt : Icons.filter_alt_outlined,
            size: 18,
            color: isActive ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
          onSelected: (selected) {
            onChanged(selected == _allFilterValue ? null : selected);
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: _allFilterValue,
              child: Text(l10n.t('all')),
            ),
            for (final item in values)
              PopupMenuItem<String>(
                value: item,
                child: Row(
                  children: [
                    Expanded(child: Text(item)),
                    if (item == value) const Icon(Icons.check, size: 18),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

const _allFilterValue = '__all__';

class _FeedsTable extends StatelessWidget {
  const _FeedsTable({required this.feeds});

  final List<Map<String, dynamic>> feeds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FullWidthTable(
      child: DataTable(
        columns: [
          DataColumn(label: Text(l10n.t('name'))),
          DataColumn(label: Text(l10n.t('feedTypes'))),
          DataColumn(label: Text(l10n.t('license'))),
          const DataColumn(label: Text('URL')),
        ],
        rows: [
          for (final feed in feeds)
            DataRow(
              cells: [
                DataCell(Text(_text(feed['name']))),
                DataCell(Text(_text(feed['data_type']).toUpperCase())),
                DataCell(Text(_text(_staticFeed(feed)['license']))),
                DataCell(SelectableText(_text(_staticFeed(feed)['download_url']))),
              ],
            ),
        ],
      ),
    );
  }
}

class _GbfsFeedsTable extends StatelessWidget {
  const _GbfsFeedsTable({required this.feeds});

  final List<Map<String, dynamic>> feeds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FullWidthTable(
      child: DataTable(
        columns: [
          const DataColumn(label: Text('Protocol')),
          DataColumn(label: Text(l10n.t('license'))),
          const DataColumn(label: Text('Endpoint')),
          const DataColumn(label: Text('URL')),
        ],
        rows: [
          for (final feed in feeds)
            for (final endpoint in _mapList(feed['endpoints']))
              DataRow(
                cells: [
                  DataCell(Text(_text(feed['protocol']).toUpperCase())),
                  DataCell(Text(_text(feed['license']))),
                  DataCell(Text(_text(endpoint['endpoint_type']))),
                  DataCell(SelectableText(_text(endpoint['feed_url']))),
                ],
              ),
        ],
      ),
    );
  }
}

class _FullWidthTable extends StatelessWidget {
  const _FullWidthTable({required this.child});

  final DataTable child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: children),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

Map<String, dynamic> _staticFeed(Map<String, dynamic> feed) {
  final staticFeed = feed['static_feed'];
  if (staticFeed is Map) {
    return staticFeed.cast<String, dynamic>();
  }
  return const {};
}

List<Map<String, dynamic>> _mapList(Object? value) {
  return (value as List?)
          ?.whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList() ??
      const [];
}

List<String> _stringList(Object? value) {
  return (value as List?)?.map((item) => item.toString()).toList() ?? const [];
}

List<String> _unique(Iterable<String> values) {
  final filtered = values.where((value) => value != '-').toSet().toList();
  filtered.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return filtered;
}

String _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? '-' : text;
}
