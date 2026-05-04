import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/api_state.dart';
import '../../shared/page_header.dart';

class CasesPage extends StatelessWidget {
  const CasesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _PageScaffold(
      children: [
        PageHeader(
          title: l10n.t('casesTitle'),
          subtitle: l10n.t('casesSubtitle'),
          icon: Icons.rule_folder_outlined,
        ),
        const SizedBox(height: 24),
        ApiState<Map<String, dynamic>>(
          future: ApiClient.instance.fetchTransportOrganizations(),
          builder: (context, organizations) => _OrganizationsTable(
            organizations: organizations,
          ),
        ),
      ],
    );
  }
}

class OrganizationDetailPage extends StatelessWidget {
  const OrganizationDetailPage({required this.organizationId, super.key});

  final int organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _PageScaffold(
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: ApiClient.instance.fetchTransportOrganization(organizationId),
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
            final providers = _mapList(organization['data_providers']);
            final statuses = _mapList(organization['statuses']);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: _text(organization['transport_organization']),
                  subtitle: '${l10n.t('region')}: ${_text(organization['region'])}',
                  icon: Icons.apartment_outlined,
                ),
                const SizedBox(height: 24),
                _DetailsCard(
                  children: [
                    _DetailRow(label: l10n.t('website'), value: _text(organization['website'])),
                    _DetailRow(label: l10n.t('contact'), value: _text(organization['contact_email'])),
                    _DetailRow(label: l10n.t('phone'), value: _text(organization['phone_number'])),
                  ],
                ),
                if (providers.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(l10n.t('providers'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _ProvidersTable(providers: providers),
                ],
                if (statuses.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(l10n.t('caseStatuses'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _StatusesTable(statuses: statuses),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _OrganizationsTable extends StatefulWidget {
  const _OrganizationsTable({required this.organizations});

  final List<Map<String, dynamic>> organizations;

  @override
  State<_OrganizationsTable> createState() => _OrganizationsTableState();
}

class _OrganizationsTableState extends State<_OrganizationsTable> {
  String? _status;
  String? _provider;
  _SortColumn _sortColumn = _SortColumn.organization;
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statuses = _unique(widget.organizations.map(_latestStatus));
    final providers = _unique(widget.organizations.expand(_providers));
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
              label: l10n.t('latestStatus'),
              value: _status,
              values: statuses,
              onChanged: (value) => setState(() => _status = value),
            ),
          ),
          DataColumn(
            label: _HeaderFilter(
              label: l10n.t('providers'),
              value: _provider,
              values: providers,
              onChanged: (value) => setState(() => _provider = value),
            ),
          ),
        ],
        rows: [
          for (final organization in filteredOrganizations)
            DataRow(
              onSelectChanged: (_) => Navigator.of(context).pushNamed(
                '/cases/organizations/${organization['id']}',
              ),
              cells: [
                DataCell(Text(_text(organization['transport_organization']))),
                DataCell(Text(_text(organization['region']))),
                DataCell(Text(_latestStatus(organization))),
                DataCell(Text(_providers(organization).join(', '))),
              ],
            ),
        ],
      ),
    );
  }

  bool _matches(Map<String, dynamic> organization) {
    final status = _latestStatus(organization);
    final providers = _providers(organization);
    final matchesStatus = _status == null || status == _status;
    final matchesProvider = _provider == null || providers.contains(_provider);

    return matchesStatus && matchesProvider;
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          tooltip: label,
          icon: Icon(
            value == null ? Icons.filter_list : Icons.filter_alt,
            size: 18,
            color: value == null ? null : colorScheme.primary,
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
                child: Text(item),
              ),
          ],
        ),
      ],
    );
  }
}

const _allFilterValue = '__all__';

class _ProvidersTable extends StatelessWidget {
  const _ProvidersTable({required this.providers});

  final List<Map<String, dynamic>> providers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FullWidthTable(
      child: DataTable(
        columns: [
          DataColumn(label: Text(l10n.t('providers'))),
          DataColumn(label: Text(l10n.t('website'))),
          DataColumn(label: Text(l10n.t('contact'))),
        ],
        rows: [
          for (final provider in providers)
            DataRow(
              cells: [
                DataCell(Text(_text(provider['name']))),
                DataCell(Text(_text(provider['website']))),
                DataCell(Text(_text(provider['contact_email']))),
              ],
            ),
        ],
      ),
    );
  }
}

class _StatusesTable extends StatelessWidget {
  const _StatusesTable({required this.statuses});

  final List<Map<String, dynamic>> statuses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 620 ? 620.0 : constraints.maxWidth;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: tableWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StatusTableRow(
                    status: l10n.t('latestStatus'),
                    updated: l10n.t('updated'),
                    description: l10n.t('description'),
                    isHeader: true,
                    showDivider: true,
                  ),
                  for (final (index, status) in statuses.indexed)
                    _StatusTableRow(
                      status: _text(status['status_display'] ?? status['status']),
                      updated: _date(status['date']),
                      description: _text(status['description']),
                      showDivider: index < statuses.length - 1,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusTableRow extends StatelessWidget {
  const _StatusTableRow({
    required this.status,
    required this.updated,
    required this.description,
    required this.showDivider,
    this.isHeader = false,
  });

  final String status;
  final String updated;
  final String description;
  final bool showDivider;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isHeader ? theme.textTheme.labelLarge : theme.textTheme.bodyMedium;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: showDivider
              ? Divider.createBorderSide(context)
              : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 180, child: Text(status, style: style)),
            SizedBox(width: 140, child: Text(updated, style: style)),
            Expanded(child: Text(description, style: style)),
          ],
        ),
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
          clipBehavior: Clip.antiAlias,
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

List<Map<String, dynamic>> _mapList(Object? value) {
  return (value as List?)
          ?.whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList() ??
      const [];
}

List<String> _providers(Map<String, dynamic> organization) {
  return _mapList(organization['data_providers'])
      .map((provider) => _text(provider['name']))
      .where((name) => name != '-')
      .toList();
}

List<String> _unique(Iterable<String> values) {
  final filtered = values.where((value) => value != '-').toSet().toList();
  filtered.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return filtered;
}

String _latestStatus(Map<String, dynamic> organization) {
  final status = organization['latest_status'];
  if (status is! Map) {
    return '-';
  }
  final map = status.cast<String, dynamic>();
  return _text(map['status_display'] ?? map['status']);
}

String _text(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? '-' : text;
}

String _date(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) {
    return '-';
  }
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
