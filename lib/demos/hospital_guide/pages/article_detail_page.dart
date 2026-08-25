import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:animations_mockup/demos/hospital_guide/hospital_guide_theme.dart';
import 'package:animations_mockup/demos/hospital_guide/models/hospital_article.dart';
import 'package:animations_mockup/shared/theme/app_animations.dart';

class ArticleDetailPage extends StatefulWidget {
  const ArticleDetailPage({required this.article, super.key});

  final HospitalArticle article;

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0);
  final ValueNotifier<bool> _isScrollable = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _showBackButton = ValueNotifier<bool>(true);
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollProgress);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkScrollable());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollProgress)
      ..dispose();
    _scrollProgress.dispose();
    _isScrollable.dispose();
    _showBackButton.dispose();
    super.dispose();
  }

  void _checkScrollable() {
    if (!_scrollController.hasClients) return;
    _isScrollable.value = _scrollController.position.maxScrollExtent > 0;
  }

  void _updateScrollProgress() {
    if (!_scrollController.hasClients) {
      return;
    }

    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    final offset = _scrollController.offset;

    if (!_isScrollable.value && maxScrollExtent > 0) {
      _isScrollable.value = true;
    }

    final delta = offset - _lastScrollOffset;
    if (offset <= 4) {
      _showBackButton.value = true;
    } else if (delta > 3) {
      _showBackButton.value = false;
    } else if (delta < -3) {
      _showBackButton.value = true;
    }
    _lastScrollOffset = offset;

    final progress = maxScrollExtent <= 0
        ? 1.0
        : (offset / maxScrollExtent).clamp(0.0, 1.0);

    if ((progress - _scrollProgress.value).abs() > 0.001) {
      _scrollProgress.value = progress;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: hospitalGuideTheme(Theme.of(context)),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;

          return Scaffold(
            body: DecoratedBox(
              decoration: BoxDecoration(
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
              ),
              child: SafeArea(
                child: Stack(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black,
                            Colors.black,
                          ],
                          stops: [0, 0.12, 1],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(
                          context,
                        ).copyWith(scrollbars: false),
                        child: CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                104,
                                54,
                                44,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildListDelegate([
                                  _StaggeredArticleItem(
                                    index: 0,
                                    child: Text(
                                      widget.article.title,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            height: 1.05,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _StaggeredArticleItem(
                                    index: 1,
                                    child: Text(
                                      widget.article.summary,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                            height: 1.5,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  for (
                                    var i = 0;
                                    i < widget.article.sections.length;
                                    i++
                                  ) ...[
                                    _StaggeredArticleItem(
                                      index: 2 + i * 2,
                                      child: Text(
                                        widget.article.sections[i].heading,
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w900,
                                              height: 1.16,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _StaggeredArticleItem(
                                      index: 3 + i * 2,
                                      child: Text(
                                        widget.article.sections[i].body,
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                              height: 1.55,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 26),
                                  ],
                                ]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      left: 22,
                      child: _HidingBackButton(visible: _showBackButton),
                    ),
                    Positioned(
                      top: 116,
                      right: 12,
                      bottom: 38,
                      child: IgnorePointer(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _isScrollable,
                          builder: (context, scrollable, _) {
                            if (!scrollable) return const SizedBox.shrink();
                            return ValueListenableBuilder<double>(
                              valueListenable: _scrollProgress,
                              builder: (context, progress, child) {
                                return _ScrollCompletionGauge(
                                  progress: progress,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HidingBackButton extends StatelessWidget {
  const _HidingBackButton({required this.visible});

  final ValueListenable<bool> visible;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: visible,
      builder: (context, isVisible, child) {
        return IgnorePointer(
          ignoring: !isVisible,
          child: AnimatedSlide(
            offset: isVisible ? Offset.zero : const Offset(0, -1.65),
            duration: AppAnimations.normal,
            curve: AppAnimations.standard,
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: AppAnimations.fast,
              curve: AppAnimations.standard,
              child: child,
            ),
          ),
        );
      },
      child: SizedBox.square(
        dimension: 46,
        child: IconButton.filledTonal(
          tooltip: 'Back',
          style: IconButton.styleFrom(
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
            fixedSize: const Size.square(46),
            minimumSize: const Size.square(46),
            maximumSize: const Size.square(46),
          ),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

class _ScrollCompletionGauge extends StatelessWidget {
  const _ScrollCompletionGauge({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final completed = progress >= 0.995;

    return SizedBox(
      width: 36,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const bulbSize = 32.0;
          const trackWidth = 7.0;
          final trackHeight = constraints.maxHeight - bulbSize + 2;
          final fillHeight = trackHeight * progress;

          return Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                bottom: bulbSize / 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.68,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.52),
                    ),
                  ),
                  child: const SizedBox(width: trackWidth),
                ),
              ),
              Positioned(
                top: 0,
                child: AnimatedContainer(
                  duration: AppAnimations.gaugeTrack,
                  curve: AppAnimations.standard,
                  width: trackWidth,
                  height: fillHeight,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: AnimatedContainer(
                  duration: AppAnimations.gaugeBulb,
                  curve: AppAnimations.standard,
                  width: bulbSize,
                  height: bulbSize,
                  decoration: BoxDecoration(
                    color: completed
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.94,
                          ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(
                        alpha: completed ? 1 : 0.46,
                      ),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.12),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: AppAnimations.gaugeIcon,
                    child: completed
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('complete'),
                            color: colorScheme.onPrimary,
                            size: 22,
                          )
                        : Center(
                            key: const ValueKey('progress'),
                            child: FractionallySizedBox(
                              widthFactor: 0.28 + progress * 0.44,
                              heightFactor: 0.28 + progress * 0.44,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.18 + progress * 0.56,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Stagger helper ────────────────────────────────────────────────────────────

class _StaggeredArticleItem extends StatefulWidget {
  const _StaggeredArticleItem({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggeredArticleItem> createState() => _StaggeredArticleItemState();
}

class _StaggeredArticleItemState extends State<_StaggeredArticleItem>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration:
          AppAnimations.articleStaggerBase +
          AppAnimations.articleStaggerStep * widget.index,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.standard,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = _animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(AppAnimations.articleStaggerSlide * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
