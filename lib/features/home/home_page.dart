import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/app_shell.dart';
import '../../shared/section_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 64),
                  child: isWide
                      ? Row(
                          children: [
                            Expanded(
                              child: _HeroCopy(
                                l10n: l10n,
                                onBrowseData: () =>
                                    _openSection(context, AppSection.data),
                                onLearnMore: () =>
                                    _openSection(context, AppSection.info),
                              ),
                            ),
                            const SizedBox(width: 48),
                            const Expanded(child: _HeroPanel()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroCopy(
                              l10n: l10n,
                              onBrowseData: () =>
                                  _openSection(context, AppSection.data),
                              onLearnMore: () =>
                                  _openSection(context, AppSection.info),
                            ),
                            const SizedBox(height: 32),
                            const _HeroPanel(),
                          ],
                        ),
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t('sectionOverview'),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 900 ? 4 : 1;
                        return GridView.count(
                          crossAxisCount: columns,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: columns == 4 ? 0.88 : 2.8,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _HomeSectionCard(
                              icon: Icons.article_outlined,
                              title: l10n.t('blog'),
                              description: l10n.t('blogIntro'),
                              onTap: () => _openSection(context, AppSection.blog),
                            ),
                            _HomeSectionCard(
                              icon: Icons.rule_folder_outlined,
                              title: l10n.t('cases'),
                              description: l10n.t('casesIntro'),
                              onTap: () => _openSection(context, AppSection.cases),
                            ),
                            _HomeSectionCard(
                              icon: Icons.dataset_outlined,
                              title: l10n.t('data'),
                              description: l10n.t('dataIntro'),
                              onTap: () => _openSection(context, AppSection.data),
                            ),
                            _HomeSectionCard(
                              icon: Icons.info_outline,
                              title: l10n.t('info'),
                              description: l10n.t('infoIntro'),
                              onTap: () => _openSection(context, AppSection.info),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(
                      l10n.t('footer'),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSection(BuildContext context, AppSection section) {
    Navigator.of(context).pushNamed(routeForSection(section));
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.l10n,
    required this.onBrowseData,
    required this.onLearnMore,
  });

  final AppLocalizations l10n;
  final VoidCallback onBrowseData;
  final VoidCallback onLearnMore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          avatar: const Icon(Icons.train_rounded, size: 18),
          label: Text(l10n.t('heroEyebrow')),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.t('heroTitle'),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.t('heroBody'),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: onBrowseData,
              child: Text(l10n.t('browseData')),
            ),
            OutlinedButton(
              onPressed: onLearnMore,
              child: Text(l10n.t('learnMore')),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.t('apiReady'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            _FeatureRow(label: l10n.t('blog'), value: l10n.t('blogIntro')),
            _FeatureRow(label: l10n.t('cases'), value: l10n.t('casesIntro')),
            _FeatureRow(label: l10n.t('data'), value: l10n.t('dataIntro')),
            const Divider(height: 32),
            Text(
              l10n.t('authHint'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSectionCard extends StatelessWidget {
  const _HomeSectionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SectionCard(
        icon: icon,
        title: title,
        description: description,
        trailing: Icon(
          Icons.arrow_forward,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
