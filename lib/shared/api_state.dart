import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class ApiState<T> extends StatelessWidget {
  const ApiState({
    required this.future,
    required this.builder,
    super.key,
  });

  final Future<List<T>> future;
  final Widget Function(BuildContext context, List<T> items) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return _StateCard(
            icon: Icons.cloud_off_outlined,
            title: l10n.t('apiErrorTitle'),
            body: l10n.t('apiErrorBody'),
          );
        }

        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return _StateCard(
            icon: Icons.inbox_outlined,
            title: l10n.t('emptyListTitle'),
            body: l10n.t('emptyListBody'),
          );
        }

        return builder(context, items);
      },
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
