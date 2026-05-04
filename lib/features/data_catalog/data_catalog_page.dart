import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../api/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/api_state.dart';
import '../../shared/page_header.dart';
import '../../shared/url_opener.dart';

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
            final feedGroups = [
              ..._mapList(organization['feeds']).map(_FeedGroup.fromFeed),
            ].where((group) => group.rows.isNotEmpty).toList();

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
                if (feedGroups.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(l10n.t('feedGroups'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  for (final group in feedGroups) ...[
                    _FeedGroupSection(group: group),
                    const SizedBox(height: 20),
                  ],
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
          DataColumn(label: Text(l10n.t('publicOrganization'))),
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
                DataCell(_BooleanIcon(value: _boolOrNull(organization['is_public']))),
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

class _FeedGroupSection extends StatelessWidget {
  const _FeedGroupSection({required this.group});

  final _FeedGroup group;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(group.name, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _FeedRowsTable(rows: group.rows),
      ],
    );
  }
}

class _FeedRowsTable extends StatelessWidget {
  const _FeedRowsTable({required this.rows});

  final List<_FeedRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FullWidthTable(
      child: DataTable(
        columns: [
          DataColumn(label: Text(l10n.t('feedTypes'))),
          DataColumn(label: Text(l10n.t('original'))),
          DataColumn(label: Text(l10n.t('interval'))),
          DataColumn(label: Text(l10n.t('license'))),
          DataColumn(label: Text(l10n.t('actions'))),
        ],
        rows: [
          for (final row in rows)
            DataRow(
              cells: [
                DataCell(Text(row.type)),
                DataCell(_BooleanIcon(value: row.isOriginal)),
                DataCell(Text(row.interval)),
                DataCell(Text(row.license)),
                DataCell(_DownloadActions(url: row.url)),
              ],
            ),
        ],
      ),
    );
  }
}

class _BooleanIcon extends StatelessWidget {
  const _BooleanIcon({required this.value});

  final bool? value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (value) {
      true => Icon(Icons.check_circle, color: colorScheme.primary),
      false => Icon(Icons.cancel, color: colorScheme.onSurfaceVariant),
      null => const Text('-'),
    };
  }
}

class _DownloadActions extends StatelessWidget {
  const _DownloadActions({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (url == '-') {
      return const Text('-');
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.t('downloadFile'),
          color: colorScheme.primary,
          onPressed: () async {
            final opened = await openExternalUrl(url);
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.t('openLinkError'))),
              );
            }
          },
          icon: const Icon(Icons.file_download_outlined),
        ),
        IconButton(
          tooltip: l10n.t('copyLink'),
          color: colorScheme.primary,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
          },
          icon: const Icon(Icons.copy_outlined),
        ),
      ],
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

class _FeedGroup {
  const _FeedGroup({
    required this.name,
    required this.rows,
  });

  factory _FeedGroup.fromFeed(Map<String, dynamic> feed) {
    final rows = <_FeedRow>[];
    final staticFeed = _map(feed['static_feed']);
    final realtimeFeed = _map(feed['realtime_feed']);

    if (staticFeed.isNotEmpty) {
      rows.add(
        _FeedRow(
          type: _text(feed['data_type']).toUpperCase(),
          isOriginal: _boolOrNull(staticFeed['is_original']),
          interval: _refreshTimesText(staticFeed),
          license: _text(staticFeed['license']),
          url: _text(staticFeed['download_url']),
        ),
      );
    }

    for (final endpoint in _mapList(realtimeFeed['endpoints'])) {
      rows.add(
        _FeedRow(
          type: _text(endpoint['endpoint_type']),
          isOriginal: _boolOrNull(endpoint['is_original']),
          interval: _intervalText(endpoint['interval']),
          license: _text(realtimeFeed['license']),
          url: _text(endpoint['feed_url']),
        ),
      );
    }

    return _FeedGroup(name: _text(feed['name']), rows: rows);
  }

  final String name;
  final List<_FeedRow> rows;
}

class _FeedRow {
  const _FeedRow({
    required this.type,
    required this.isOriginal,
    required this.interval,
    required this.license,
    required this.url,
  });

  final String type;
  final bool? isOriginal;
  final String interval;
  final String license;
  final String url;
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map) {
    return value.cast<String, dynamic>();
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

bool? _boolOrNull(Object? value) {
  if (value is bool) {
    return value;
  }
  return null;
}

String _intervalText(Object? value) {
  if (value is num) {
    return '${value.toString()} s';
  }
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? '-' : '$text s';
}

String _refreshTimesText(Map<String, dynamic> feed) {
  final times = [
    _text(feed['download_time_1']),
    _text(feed['download_time_2']),
  ].where((time) => time != '-').toList();

  return times.isEmpty ? '-' : times.join(', ');
}
