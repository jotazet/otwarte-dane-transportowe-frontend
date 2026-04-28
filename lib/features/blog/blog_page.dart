import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/api_state.dart';
import '../../shared/page_header.dart';

class BlogPage extends StatelessWidget {
  const BlogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _PageScaffold(
      children: [
        PageHeader(
          title: l10n.t('blogTitle'),
          subtitle: l10n.t('blogSubtitle'),
          icon: Icons.article_outlined,
        ),
        const SizedBox(height: 24),
        ApiState<Map<String, dynamic>>(
          future: ApiClient.instance.fetchBlogPosts(),
          builder: (context, posts) => ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: posts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) => _BlogPostCard(post: posts[index]),
          ),
        ),
      ],
    );
  }
}

class _BlogPostCard extends StatelessWidget {
  const _BlogPostCard({required this.post});

  final Map<String, dynamic> post;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final tags = (post['tags'] as List?)?.whereType<String>().toList() ?? const [];
    final summary = post['reactions_summary'];
    final reactions = summary is Map ? summary.cast<String, dynamic>() : <String, dynamic>{};

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).pushNamed('/blog/${post['id']}'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _text(post['title']),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _MetaText(label: l10n.t('author'), value: _text(post['author_username'])),
                  _MetaText(label: l10n.t('updated'), value: _date(post['updated_at'] ?? post['date'])),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _text(post['content']),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              _ReactionSummaryPills(reactions: reactions),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in tags) Chip(label: Text(tag)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BlogDetailPage extends StatefulWidget {
  const BlogDetailPage({required this.postId, super.key});

  final int postId;

  @override
  State<BlogDetailPage> createState() => _BlogDetailPageState();
}

class _BlogDetailPageState extends State<BlogDetailPage> {
  late Future<Map<String, dynamic>> _postFuture;

  @override
  void initState() {
    super.initState();
    _postFuture = ApiClient.instance.fetchBlogPost(widget.postId);
  }

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: _postFuture,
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
              final l10n = AppLocalizations.of(context);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.t('apiErrorTitle')),
                ),
              );
            }
            return _BlogPostDetail(
              post: snapshot.data!,
              onReactionChanged: _reloadPost,
            );
          },
        ),
      ],
    );
  }

  void _reloadPost() {
    setState(() {
      _postFuture = ApiClient.instance.fetchBlogPost(widget.postId);
    });
  }
}

class _BlogPostDetail extends StatefulWidget {
  const _BlogPostDetail({
    required this.post,
    required this.onReactionChanged,
  });

  final Map<String, dynamic> post;
  final VoidCallback onReactionChanged;

  @override
  State<_BlogPostDetail> createState() => _BlogPostDetailState();
}

class _BlogPostDetailState extends State<_BlogPostDetail> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tags = (widget.post['tags'] as List?)?.whereType<String>().toList() ?? const [];
    final summary = widget.post['reactions_summary'];
    final reactions = summary is Map ? summary.cast<String, dynamic>() : <String, dynamic>{};
    final yourReaction = widget.post['your_reaction']?.toString();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _text(widget.post['title']),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _MetaText(label: l10n.t('author'), value: _text(widget.post['author_username'])),
                _MetaText(label: l10n.t('updated'), value: _date(widget.post['updated_at'] ?? widget.post['date'])),
              ],
            ),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final tag in tags) Chip(label: Text(tag))],
              ),
            ],
            const SizedBox(height: 24),
            Text(
              _text(widget.post['content']),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            const Divider(height: 48),
            Text(l10n.t('reactions'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final reaction in _reactionTypes)
                  _ReactionButton(
                    emoji: _reactionEmoji[reaction] ?? reaction,
                    count: reactions[reaction] ?? 0,
                    selected: yourReaction == reaction,
                    enabled: !_isSaving,
                    onTap: () => _setReaction(
                      yourReaction == reaction ? null : reaction,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setReaction(String? reaction) async {
    setState(() {
      _isSaving = true;
    });
    try {
      await ApiClient.instance.reactToPost(
        int.parse(widget.post['id'].toString()),
        reaction,
      );
      widget.onReactionChanged();
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

const _reactionTypes = [
  'like',
  'dislike',
  'love',
  'haha',
  'wow',
  'sad',
  'angry',
];

const _reactionEmoji = {
  'like': '👍',
  'dislike': '👎',
  'love': '❤️',
  'haha': '😂',
  'wow': '😮',
  'sad': '😢',
  'angry': '😡',
};

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.emoji,
    required this.count,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String emoji;
  final Object count;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colorScheme.primaryContainer : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                count.toString(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionSummaryPills extends StatelessWidget {
  const _ReactionSummaryPills({required this.reactions});

  final Map<String, dynamic> reactions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final reaction in _reactionTypes)
          _ReactionCountPill(
            emoji: _reactionEmoji[reaction] ?? reaction,
            count: reactions[reaction] ?? 0,
          ),
      ],
    );
  }
}

class _ReactionCountPill extends StatelessWidget {
  const _ReactionCountPill({required this.emoji, required this.count});

  final String emoji;
  final Object count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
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
