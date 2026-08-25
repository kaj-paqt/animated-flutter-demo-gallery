import 'package:flutter/material.dart';

import 'package:animations_mockup/demos/hospital_guide/models/hospital_article.dart';
import 'package:animations_mockup/shared/theme/app_animations.dart';

class ArticleResultCard extends StatefulWidget {
  const ArticleResultCard({
    required this.article,
    required this.color,
    required this.onTap,
    this.index = 0,
    super.key,
  });

  final HospitalArticle article;
  final Color color;
  final VoidCallback onTap;
  final int index;

  @override
  State<ArticleResultCard> createState() => _ArticleResultCardState();
}

class _ArticleResultCardState extends State<ArticleResultCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TweenAnimationBuilder<double>(
      duration:
          AppAnimations.cardStaggerBase +
          AppAnimations.cardStaggerStep * widget.index,
      curve: AppAnimations.standard,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, AppAnimations.cardStaggerSlide * (1 - value)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered ? 1.01 : 1,
          duration: AppAnimations.cardHover,
          curve: AppAnimations.standard,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: 'article-${widget.article.id}',
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: widget.color.withValues(alpha: 0.18),
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: widget.color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.article.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.article.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _InfoPill(label: widget.article.level.label),
                              _InfoPill(
                                label: '${widget.article.readMinutes} min',
                              ),
                              if (widget.article.tags.isNotEmpty)
                                _InfoPill(label: widget.article.tags.first),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
