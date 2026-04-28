import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/page_header.dart';
import '../../shared/section_card.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: l10n.t('infoTitle'),
                subtitle: l10n.t('infoSubtitle'),
                icon: Icons.info_outline,
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900 ? 3 : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: columns == 3 ? 1.25 : 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      SectionCard(
                        icon: Icons.public_outlined,
                        title: l10n.t('openDataTitle'),
                        description: l10n.t('openDataDesc'),
                      ),
                      SectionCard(
                        icon: Icons.integration_instructions_outlined,
                        title: l10n.t('standardsTitle'),
                        description: l10n.t('standardsDesc'),
                      ),
                      SectionCard(
                        icon: Icons.handshake_outlined,
                        title: l10n.t('collaborationTitle'),
                        description: l10n.t('collaborationDesc'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
