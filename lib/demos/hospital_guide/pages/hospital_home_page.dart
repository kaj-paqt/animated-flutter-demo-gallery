import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:animations_mockup/demos/hospital_guide/hospital_guide_theme.dart';
import 'package:animations_mockup/demos/hospital_guide/models/hospital_article.dart';
import 'package:animations_mockup/shared/theme/app_animations.dart';
import 'package:animations_mockup/shared/theme/app_motion.dart';
import 'package:animations_mockup/shared/widgets/page_shell.dart';

class HospitalHomePage extends StatefulWidget {
  const HospitalHomePage({
    required this.categories,
    required this.articles,
    required this.onArticleSelected,
    super.key,
  });

  final List<HospitalCategory> categories;
  final List<HospitalArticle> articles;
  final ValueChanged<HospitalArticle> onArticleSelected;

  @override
  State<HospitalHomePage> createState() => _HospitalHomePageState();
}

class _HospitalHomePageState extends State<HospitalHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';
  bool _searchActive = false;

  String get _normalizedQuery => _query.trim().toLowerCase();

  List<_HomeCategoryGroup> get _filteredGroups {
    final query = _normalizedQuery;

    return widget.categories
        .map((category) {
          final categoryArticles = widget.articles
              .where((article) => article.categoryId == category.id)
              .toList();

          if (query.isEmpty) {
            return _HomeCategoryGroup(
              category: category,
              articles: categoryArticles,
              categoryMatched: false,
            );
          }

          final categoryMatched =
              category.title.toLowerCase().contains(query) ||
              category.description.toLowerCase().contains(query);
          final matchingArticles = categoryArticles
              .where((article) => article.matchesQuery(query))
              .toList();

          if (!categoryMatched && matchingArticles.isEmpty) {
            return null;
          }

          return _HomeCategoryGroup(
            category: category,
            articles: categoryMatched ? categoryArticles : matchingArticles,
            categoryMatched: categoryMatched,
          );
        })
        .whereType<_HomeCategoryGroup>()
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text);
    });
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus && !_searchActive) {
        setState(() => _searchActive = true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _activateSearch() {
    if (!_searchActive) {
      setState(() => _searchActive = true);
    }
  }

  void _collapseSearch() {
    if (!_searchActive) {
      return;
    }
    _searchFocusNode.unfocus();
    setState(() => _searchActive = false);
  }

  void _clearSearch() {
    _searchController.clear();
    _activateSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: hospitalGuideTheme(Theme.of(context)),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final query = _normalizedQuery;
          final groups = _filteredGroups;

          return PageShell(
            decoration: _hospitalMainBackground(colorScheme),
            overlay: _FloatingSearchFilter(
              active: _searchActive,
              controller: _searchController,
              focusNode: _searchFocusNode,
              query: _query,
              onActivate: _activateSearch,
              onCollapse: _collapseSearch,
              onClear: _clearSearch,
            ),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Icon(
                        Icons.local_hospital_rounded,
                        color: colorScheme.primary,
                        size: 34,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Hospital introduction',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        query.isEmpty
                            ? 'A compact starter guide for your first internship shift: people, places, clothing, tools, and ward rhythm.'
                            : 'Showing onboarding sections that match your search.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 88),
                    ],
                  ),
                ),
                if (groups.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyFilteredHome(onClear: _clearSearch),
                  )
                else
                  SliverList.separated(
                    itemCount: groups.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final staggerDuration = AppMotion.resolve(
                        context,
                        AppAnimations.staggerBase +
                            AppAnimations.staggerStep * index,
                      );

                      return TweenAnimationBuilder<double>(
                        key: ValueKey(group.category.id),
                        duration: staggerDuration,
                        curve: AppAnimations.standard,
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(
                                AppAnimations.staggerSlide * (1 - value),
                                0,
                              ),
                              child: child,
                            ),
                          );
                        },
                        child: _CategoryExpansionTile(
                          category: group.category,
                          articles: group.articles,
                          forceExpanded: query.isNotEmpty,
                          onArticleSelected: widget.onArticleSelected,
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

BoxDecoration _hospitalMainBackground(ColorScheme colorScheme) {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.alphaBlend(
          colorScheme.primary.withValues(alpha: 0.035),
          colorScheme.surface,
        ),
        colorScheme.surface,
      ],
      stops: const [0, 0.34],
    ),
  );
}

Color _hospitalSurfaceFill(ColorScheme colorScheme, [double tint = 0.018]) {
  final baseSurface = colorScheme.brightness == Brightness.dark
      ? colorScheme.surface
      : Colors.white;

  return Color.alphaBlend(
    colorScheme.primary.withValues(alpha: tint),
    baseSurface,
  );
}

class _HomeCategoryGroup {
  const _HomeCategoryGroup({
    required this.category,
    required this.articles,
    required this.categoryMatched,
  });

  final HospitalCategory category;
  final List<HospitalArticle> articles;
  final bool categoryMatched;
}

class _FloatingSearchFilter extends StatefulWidget {
  const _FloatingSearchFilter({
    required this.active,
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.onActivate,
    required this.onCollapse,
    required this.onClear,
  });

  final bool active;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final VoidCallback onActivate;
  final VoidCallback onCollapse;
  final VoidCallback onClear;

  @override
  State<_FloatingSearchFilter> createState() => _FloatingSearchFilterState();
}

class _FloatingSearchFilterState extends State<_FloatingSearchFilter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
      reverseDuration: AppAnimations.slowReverse,
      value: widget.active ? 1 : 0,
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.symmetric,
      reverseCurve: AppAnimations.symmetric,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final richMotion = AppMotion.enabled(context);
    _controller.duration = richMotion ? AppAnimations.slow : Duration.zero;
    _controller.reverseDuration = richMotion
        ? AppAnimations.slowReverse
        : Duration.zero;
  }

  @override
  void didUpdateWidget(covariant _FloatingSearchFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      if (widget.active) {
        _controller.forward().then((_) {
          if (mounted && widget.active) {
            widget.focusNode.requestFocus();
          }
        });
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final colorScheme = Theme.of(context).colorScheme;
    const collapsedSize = 66.0;
    const collapsedBottom = 112.0;
    const expandedHeight = 54.0;
    final collapsedRect = Rect.fromLTWH(
      screenSize.width - collapsedSize - 16,
      screenSize.height - collapsedBottom - collapsedSize,
      collapsedSize,
      collapsedSize,
    );
    final expandedRect = Rect.fromLTWH(
      16,
      24,
      screenSize.width - 32,
      expandedHeight,
    );

    return AnimatedBuilder(
      animation: _progress,
      builder: (context, child) {
        final value = _progress.value;
        final rect = Rect.lerp(collapsedRect, expandedRect, value)!;
        final textOpacity = ((value - 0.46) / 0.34).clamp(0.0, 1.0);
        final iconOpacity = (1 - (value / 0.34)).clamp(0.0, 1.0);
        final borderRadius = BorderRadius.circular(lerpDouble(999, 28, value)!);

        return Stack(
          children: [
            if (widget.active)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: widget.onCollapse,
                ),
              ),
            Positioned.fromRect(
              rect: rect,
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (value > 0.5 ? Colors.black : colorScheme.primary)
                                .withValues(alpha: value > 0.5 ? 0.24 : 0.22),
                        blurRadius: lerpDouble(26, 34, value)!,
                        offset: Offset(0, lerpDouble(14, 18, value)!),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: borderRadius,
                    child: Material(
                      color: _hospitalSurfaceFill(
                        colorScheme,
                        value > 0.5 ? 0.018 : 0.026,
                      ).withValues(alpha: 0.98),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Opacity(
                            opacity: iconOpacity,
                            child: IconButton(
                              key: const ValueKey('hospital-search-button'),
                              tooltip: 'Search',
                              iconSize: 30,
                              onPressed: widget.onActivate,
                              icon: Icon(
                                Icons.search_rounded,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          IgnorePointer(
                            ignoring: value < 0.92,
                            child: Opacity(
                              opacity: textOpacity,
                              child: _ExpandedSearchField(
                                controller: widget.controller,
                                focusNode: widget.focusNode,
                                query: widget.query,
                                enabled: value > 0.92,
                                onActivate: widget.onActivate,
                                onCollapse: widget.onCollapse,
                                onClear: widget.onClear,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExpandedSearchField extends StatelessWidget {
  const _ExpandedSearchField({
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.enabled,
    required this.onActivate,
    required this.onCollapse,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final bool enabled;
  final VoidCallback onActivate;
  final VoidCallback onCollapse;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      onTap: onActivate,
      textInputAction: TextInputAction.search,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        filled: false,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        hintText: 'Filter onboarding',
        prefixIcon: const Icon(Icons.search_rounded),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 46,
          minHeight: 54,
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppAnimations.fast,
              child: query.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      key: const ValueKey('clear-search'),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: onClear,
                    ),
            ),
            IconButton(
              tooltip: 'Close search',
              icon: const Icon(Icons.keyboard_arrow_up_rounded),
              onPressed: onCollapse,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryExpansionTile extends StatefulWidget {
  const _CategoryExpansionTile({
    required this.category,
    required this.articles,
    required this.forceExpanded,
    required this.onArticleSelected,
  });

  final HospitalCategory category;
  final List<HospitalArticle> articles;
  final bool forceExpanded;
  final ValueChanged<HospitalArticle> onArticleSelected;

  @override
  State<_CategoryExpansionTile> createState() => _CategoryExpansionTileState();
}

class _CategoryExpansionTileState extends State<_CategoryExpansionTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final expanded = _expanded || widget.forceExpanded;

    return Card(
      color: _hospitalSurfaceFill(colorScheme),
      elevation: 3,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.78),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: AppAnimations.normal,
                    curve: AppAnimations.standard,
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: widget.category.color.withValues(
                        alpha: expanded ? 0.24 : 0.14,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      widget.category.icon,
                      color: widget.category.color,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.category.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.category.description,
                          maxLines: expanded ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: AppAnimations.expansionArrow,
                    curve: AppAnimations.standard,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  Divider(color: colorScheme.outlineVariant),
                  if (widget.articles.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Orientation notes for this topic will be connected later.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (var index = 0; index < widget.articles.length; index++)
                      TweenAnimationBuilder<double>(
                        duration:
                            AppAnimations.subStaggerBase +
                            AppAnimations.subStaggerStep * index,
                        curve: AppAnimations.standard,
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(
                                AppAnimations.subStaggerSlide * (1 - value),
                                0,
                              ),
                              child: child,
                            ),
                          );
                        },
                        child: _ArticleMenuRow(
                          article: widget.articles[index],
                          color: widget.category.color,
                          isFirst: index == 0,
                          onTap: () =>
                              widget.onArticleSelected(widget.articles[index]),
                        ),
                      ),
                ],
              ),
            ),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppAnimations.expansionCrossFade,
            firstCurve: AppAnimations.reverse,
            secondCurve: AppAnimations.standard,
            sizeCurve: AppAnimations.standard,
          ),
        ],
      ),
    );
  }
}

class _ArticleMenuRow extends StatefulWidget {
  const _ArticleMenuRow({
    required this.article,
    required this.color,
    required this.isFirst,
    required this.onTap,
  });

  final HospitalArticle article;
  final Color color;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  State<_ArticleMenuRow> createState() => _ArticleMenuRowState();
}

class _ArticleMenuRowState extends State<_ArticleMenuRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rowAccent = colorScheme.secondary;

    return Padding(
      padding: EdgeInsets.only(top: widget.isFirst ? 8 : 10),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: AppAnimations.articleRowPress,
          curve: AppAnimations.standard,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _pressed
                ? rowAccent.withValues(alpha: 0.14)
                : Color.lerp(
                    _hospitalSurfaceFill(colorScheme),
                    rowAccent,
                    0.018,
                  )!,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _pressed
                  ? rowAccent.withValues(alpha: 0.38)
                  : colorScheme.outlineVariant.withValues(alpha: 0.58),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: rowAccent.withValues(alpha: 0.14),
                child: Icon(Icons.article_rounded, color: rowAccent, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.article.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.article.level.label} - ${widget.article.readMinutes} min',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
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
    );
  }
}

class _EmptyFilteredHome extends StatelessWidget {
  const _EmptyFilteredHome({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.manage_search_rounded,
            color: colorScheme.primary,
            size: 54,
          ),
          const SizedBox(height: 16),
          Text(
            'No matching guide sections',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try another hospital term or clear the filter.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
            label: const Text('Clear filter'),
          ),
        ],
      ),
    );
  }
}
