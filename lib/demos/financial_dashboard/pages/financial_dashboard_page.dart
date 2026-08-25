import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:animations_mockup/shared/theme/app_animations.dart';
import 'package:animations_mockup/shared/widgets/page_shell.dart';

enum _FinancePeriod { month, quarter, year }

const _financeEntryDuration = Duration(milliseconds: 2800);
const _financeStaggerDelay = Duration(milliseconds: 125);
const _financeStaggerReveal = Duration(milliseconds: 700);

class FinancialDashboardPage extends StatefulWidget {
  const FinancialDashboardPage({super.key});

  @override
  State<FinancialDashboardPage> createState() => _FinancialDashboardPageState();
}

class _FinancialDashboardPageState extends State<FinancialDashboardPage>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _carouselEntryController;
  late final AnimationController _orbitController;
  late final PageController _financeCarouselController;
  _FinancePeriod _selectedPeriod = _FinancePeriod.month;
  int _selectedFinanceView = 0;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: _financeEntryDuration,
    )..forward();
    _carouselEntryController = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
    )..forward();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
    _financeCarouselController = PageController();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _carouselEntryController.dispose();
    _orbitController.dispose();
    _financeCarouselController.dispose();
    super.dispose();
  }

  void _selectPeriod(_FinancePeriod period) {
    if (_selectedPeriod == period) return;
    setState(() => _selectedPeriod = period);
    _carouselEntryController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final snapshot = _financeSnapshots[_selectedPeriod]!;

    return PageShell(
      bottomPadding: 16,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _entryController,
          _carouselEntryController,
          _orbitController,
        ]),
        builder: (context, child) {
          final entry = Curves.easeOutCubic.transform(_entryController.value);
          final carouselEntry = Curves.easeOutCubic.transform(
            _carouselEntryController.value,
          );
          final staggerProgress = _entryController.value;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _FinanceBackgroundPainter(
                    color: colorScheme.primary,
                    accent: colorScheme.secondary,
                    motion: _orbitController.value,
                    isDark: colorScheme.brightness == Brightness.dark,
                  ),
                ),
              ),
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(scrollbars: false),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _StaggeredFinanceEntry(
                        progress: staggerProgress,
                        index: 0,
                        slideDistance: 0,
                        child: _FinanceHero(snapshot: snapshot, entry: entry),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 18)),
                    SliverToBoxAdapter(
                      child: _StaggeredFinanceEntry(
                        progress: staggerProgress,
                        index: 1,
                        child: _PeriodTabs(
                          selectedPeriod: _selectedPeriod,
                          onSelected: _selectPeriod,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 18)),
                    SliverToBoxAdapter(
                      child: _StaggeredFinanceEntry(
                        progress: staggerProgress,
                        index: 2,
                        child: _FinanceInsightCarousel(
                          controller: _financeCarouselController,
                          selectedIndex: _selectedFinanceView,
                          snapshot: snapshot,
                          entry: carouselEntry,
                          onPageChanged: (index) =>
                              setState(() => _selectedFinanceView = index),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 18)),
                    SliverToBoxAdapter(
                      child: _StaggeredFinanceEntry(
                        progress: staggerProgress,
                        index: 3,
                        child: _FinanceMetricGrid(
                          snapshot: snapshot,
                          progress: staggerProgress,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FinanceHero extends StatelessWidget {
  const _FinanceHero({required this.snapshot, required this.entry});

  final _FinanceSnapshot snapshot;
  final double entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Opacity(
      opacity: entry,
      child: Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF102A43),
              Color.lerp(const Color(0xFF102A43), colorScheme.primary, 0.46)!,
              const Color(0xFF0D3B2E),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 430;
            final ring = _AnimatedFinanceRing(
              progress: snapshot.healthScore,
              label: '${(snapshot.healthScore * 100).round()}%',
              color: const Color(0xFF4FE3A4),
              accent: const Color(0xFFF2C14E),
              entry: entry,
              size: compact ? 96 : 132,
            );

            final summary = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Finance flow',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  snapshot.totalLabel,
                  style:
                      (compact
                              ? Theme.of(context).textTheme.headlineMedium
                              : Theme.of(context).textTheme.displaySmall)
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0,
                          ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.summary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _HeroChip(
                      icon: Icons.trending_up_rounded,
                      label: snapshot.growthLabel,
                    ),
                    _HeroChip(
                      icon: Icons.savings_rounded,
                      label: snapshot.savedLabel,
                    ),
                  ],
                ),
              ],
            );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: summary),
                SizedBox(width: compact ? 10 : 18),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ring,
                    const SizedBox(height: 8),
                    Text(
                      'Portfolio health',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF4FE3A4), size: 18),
            const SizedBox(width: 7),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaggeredFinanceEntry extends StatelessWidget {
  const _StaggeredFinanceEntry({
    required this.progress,
    required this.index,
    required this.child,
    this.slideDistance = 18,
  });

  final double progress;
  final int index;
  final Widget child;
  final double slideDistance;

  @override
  Widget build(BuildContext context) {
    final elapsed = progress * _financeEntryDuration.inMilliseconds;
    final delay = index * _financeStaggerDelay.inMilliseconds;
    final localProgress =
        ((elapsed - delay) / _financeStaggerReveal.inMilliseconds).clamp(
          0.0,
          1.0,
        );
    final curved = Curves.easeOutCubic.transform(localProgress);

    return Transform.translate(
      offset: Offset(0, slideDistance * (1 - curved)),
      child: Opacity(opacity: curved, child: child),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.selectedPeriod, required this.onSelected});

  final _FinancePeriod selectedPeriod;
  final ValueChanged<_FinancePeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.64),
        ),
      ),
      child: Row(
        children: _FinancePeriod.values.map((period) {
          final selected = selectedPeriod == period;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _PeriodTabButton(
                period: period,
                selected: selected,
                onTap: () => onSelected(period),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PeriodTabButton extends StatelessWidget {
  const _PeriodTabButton({
    required this.period,
    required this.selected,
    required this.onTap,
  });

  final _FinancePeriod period;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final snapshot = _financeSnapshots[period]!;

    return Semantics(
      button: true,
      selected: selected,
      label: snapshot.periodLabel,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppAnimations.navIndicator,
          curve: AppAnimations.standard,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(17),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 9),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                snapshot.periodLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected
                      ? colorScheme.primary
                      : const Color(0xFF1BA784),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: snapshot.healthScore,
                  minHeight: 5,
                  backgroundColor: colorScheme.outlineVariant.withValues(
                    alpha: 0.35,
                  ),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    selected ? colorScheme.primary : const Color(0xFF1BA784),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinancePulsePanel extends StatelessWidget {
  const _FinancePulsePanel({required this.snapshot, required this.entry});

  final _FinanceSnapshot snapshot;
  final double entry;

  @override
  Widget build(BuildContext context) {
    return _PanelSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.donut_large_rounded,
            title: 'Budget radii',
            subtitle: 'Smooth allocation rings for this view',
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 420;

                if (compact) {
                  return Column(
                    children: [
                      for (final allocation in snapshot.allocations)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: _AllocationRing(
                              allocation: allocation,
                              entry: entry,
                            ),
                          ),
                        ),
                    ],
                  );
                }

                return Row(
                  children: [
                    for (final allocation in snapshot.allocations)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: _AllocationRing(
                            allocation: allocation,
                            entry: entry,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanceInsightCarousel extends StatelessWidget {
  const _FinanceInsightCarousel({
    required this.controller,
    required this.selectedIndex,
    required this.snapshot,
    required this.entry,
    required this.onPageChanged,
  });

  final PageController controller;
  final int selectedIndex;
  final _FinanceSnapshot snapshot;
  final double entry;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 392,
          child: PageView(
            controller: controller,
            physics: const PageScrollPhysics(),
            onPageChanged: onPageChanged,
            children: [
              _FinancePulsePanel(snapshot: snapshot, entry: entry),
              _BarChartPanel(snapshot: snapshot, entry: entry),
              _LineChartPanel(snapshot: snapshot, entry: entry),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CarouselDots(count: 3, selectedIndex: selectedIndex),
      ],
    );
  }
}

class _CarouselDots extends StatelessWidget {
  const _CarouselDots({required this.count, required this.selectedIndex});

  final int count;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final selected = selectedIndex == index;
        return AnimatedContainer(
          duration: AppAnimations.fast,
          curve: AppAnimations.standard,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: selected ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _AllocationRing extends StatelessWidget {
  const _AllocationRing({required this.allocation, required this.entry});

  final _FinanceAllocation allocation;
  final double entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final ringSize = (constraints.maxHeight - 16).clamp(44.0, 86.0);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: allocation.color.withValues(alpha: 0.42)),
            color: allocation.color.withValues(alpha: 0.05),
          ),
          child: Row(
            children: [
              _MiniRing(
                progress: allocation.progress,
                color: allocation.color,
                entry: entry,
                size: ringSize,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allocation.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      allocation.valueLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BarChartPanel extends StatelessWidget {
  const _BarChartPanel({required this.snapshot, required this.entry});

  final _FinanceSnapshot snapshot;
  final double entry;

  @override
  Widget build(BuildContext context) {
    return _PanelSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.bar_chart_rounded,
            title: 'Income and spend',
            subtitle: snapshot.chartSubtitle,
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 236,
            child: _AnimatedFinanceBars(snapshot: snapshot, entry: entry),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _LegendDot(color: Color(0xFF1BA784), label: 'Income'),
              SizedBox(width: 18),
              _LegendDot(color: Color(0xFFE86F51), label: 'Spend'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPanel extends StatelessWidget {
  const _LineChartPanel({required this.snapshot, required this.entry});

  final _FinanceSnapshot snapshot;
  final double entry;

  @override
  Widget build(BuildContext context) {
    return _PanelSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.timeline_rounded,
            title: 'Cash flow line',
            subtitle: 'Income and spend plotted over time',
          ),
          const SizedBox(height: 22),
          Expanded(
            child: CustomPaint(
              painter: _FinanceLineGraphPainter(
                points: snapshot.points,
                progress: entry,
                gridColor: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.56),
                labelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _LegendDot(color: Color(0xFF1BA784), label: 'Income'),
              SizedBox(width: 18),
              _LegendDot(color: Color(0xFFE86F51), label: 'Spend'),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedFinanceBars extends StatelessWidget {
  const _AnimatedFinanceBars({required this.snapshot, required this.entry});

  final _FinanceSnapshot snapshot;
  final double entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final highest = snapshot.points.fold<double>(
      0,
      (current, point) =>
          math.max(current, math.max(point.income, point.spend)),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBarHeight = constraints.maxHeight - 30;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: snapshot.points.map((point) {
            final index = snapshot.points.indexOf(point);
            final stagger = (entry - index * 0.055).clamp(0.0, 1.0);
            final curved = Curves.easeOutBack.transform(stagger);

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ChartBar(
                              height:
                                  maxBarHeight *
                                  (point.income / highest) *
                                  curved,
                              color: const Color(0xFF1BA784),
                            ),
                            const SizedBox(width: 5),
                            _ChartBar(
                              height:
                                  maxBarHeight *
                                  (point.spend / highest) *
                                  curved,
                              color: const Color(0xFFE86F51),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      point.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 13,
      height: math.max(8, height),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 7),
          ),
        ],
      ),
    );
  }
}

class _FinanceMetricGrid extends StatelessWidget {
  const _FinanceMetricGrid({required this.snapshot, required this.progress});

  final _FinanceSnapshot snapshot;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 560 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: columns == 4 ? 1.22 : 1.34,
          ),
          itemBuilder: (context, index) {
            final metric = snapshot.metrics[index];
            return _StaggeredFinanceEntry(
              progress: progress,
              index: index + 4,
              child: _MetricTile(metric: metric),
            );
          },
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final _FinanceMetric metric;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.68),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(metric.icon, color: metric.color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metric.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                metric.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PanelSurface extends StatelessWidget {
  const _PanelSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.70),
        ),
      ),
      child: child,
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnimatedFinanceRing extends StatelessWidget {
  const _AnimatedFinanceRing({
    required this.progress,
    required this.label,
    required this.color,
    required this.accent,
    required this.entry,
    required this.size,
  });

  final double progress;
  final String label;
  final Color color;
  final Color accent;
  final double entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress * entry,
          color: color,
          accent: accent,
          strokeWidth: 13,
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({
    required this.progress,
    required this.color,
    required this.entry,
    required this.size,
  });

  final double progress;
  final Color color;
  final double entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MiniRingPainter(
          progress: progress * entry,
          color: color,
          track: colorScheme.outlineVariant.withValues(alpha: 0.36),
        ),
        child: Center(
          child: Text(
            '${(progress * 100).round()}%',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.accent,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color accent;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = -math.pi / 2;
    final sweep = math.pi * 2 * progress.clamp(0.0, 1.0);
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..shader = SweepGradient(
        colors: [color, accent, color],
        transform: GradientRotation(start),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final haloPaint = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 13;

    canvas.drawCircle(center, radius, haloPaint);
    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(rect, start, sweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _MiniRingPainter extends CustomPainter {
  const _MiniRingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 10) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final outlinePaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius + 5, outlinePaint);
    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _FinanceLineGraphPainter extends CustomPainter {
  const _FinanceLineGraphPainter({
    required this.points,
    required this.progress,
    required this.gridColor,
    required this.labelColor,
  });

  final List<_FinancePoint> points;
  final double progress;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftInset = 8.0;
    const rightInset = 8.0;
    const topInset = 14.0;
    const bottomInset = 26.0;
    final graphRect = Rect.fromLTWH(
      leftInset,
      topInset,
      size.width - leftInset - rightInset,
      size.height - topInset - bottomInset,
    );
    final highest = points.fold<double>(
      0,
      (current, point) =>
          math.max(current, math.max(point.income, point.spend)),
    );
    final baseline = graphRect.bottom;

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var index = 0; index <= 3; index++) {
      final y = graphRect.top + graphRect.height * index / 3;
      canvas.drawLine(
        Offset(graphRect.left, y),
        Offset(graphRect.right, y),
        gridPaint,
      );
    }

    final incomeOffsets = _offsetsFor(
      (point) => point.income,
      graphRect,
      highest,
    );
    final spendOffsets = _offsetsFor(
      (point) => point.spend,
      graphRect,
      highest,
    );
    _drawLine(canvas, incomeOffsets, const Color(0xFF1BA784), progress);
    _drawLine(canvas, spendOffsets, const Color(0xFFE86F51), progress);

    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var index = 0; index < points.length; index++) {
      final x = points.length == 1
          ? graphRect.center.dx
          : graphRect.left + graphRect.width * index / (points.length - 1);
      labelPainter.text = TextSpan(
        text: points[index].label,
        style: TextStyle(
          color: labelColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(x - labelPainter.width / 2, baseline + 9),
      );
    }
  }

  List<Offset> _offsetsFor(
    double Function(_FinancePoint point) readValue,
    Rect rect,
    double highest,
  ) {
    return List.generate(points.length, (index) {
      final x = points.length == 1
          ? rect.center.dx
          : rect.left + rect.width * index / (points.length - 1);
      final normalized = highest == 0
          ? 0.0
          : readValue(points[index]) / highest;
      final y = rect.bottom - rect.height * normalized;
      return Offset(x, y);
    });
  }

  void _drawLine(
    Canvas canvas,
    List<Offset> offsets,
    Color color,
    double progress,
  ) {
    if (offsets.isEmpty) return;

    final visibleProgress = progress.clamp(0.0, 1.0);
    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var index = 1; index < offsets.length; index++) {
      final previous = offsets[index - 1];
      final current = offsets[index];
      final controlX = (previous.dx + current.dx) / 2;
      path.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final metric = path.computeMetrics().first;
    final animatedPath = metric.extractPath(0, metric.length * visibleProgress);
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(animatedPath, glowPaint);
    canvas.drawPath(animatedPath, linePaint);

    final dotPaint = Paint()..color = color;
    final dotTrackPaint = Paint()..color = color.withValues(alpha: 0.18);
    final visibleCount = (offsets.length * visibleProgress).ceil();
    for (final offset in offsets.take(visibleCount)) {
      canvas.drawCircle(offset, 7, dotTrackPaint);
      canvas.drawCircle(offset, 3.4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FinanceLineGraphPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.progress != progress ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor;
  }
}

class _FinanceBackgroundPainter extends CustomPainter {
  const _FinanceBackgroundPainter({
    required this.color,
    required this.accent,
    required this.motion,
    required this.isDark,
  });

  final Color color;
  final Color accent;
  final double motion;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var index = 0; index < 6; index++) {
      final progress = ((motion + index / 6) % 1.0);
      final radius = 40 + progress * size.shortestSide * 0.58;
      final center = Offset(
        size.width * (0.18 + 0.68 * ((index % 3) / 2)),
        size.height * (0.12 + 0.74 * (((index + 1) % 4) / 3)),
      );
      paint.color = Color.lerp(
        color,
        accent,
        index / 6,
      )!.withValues(alpha: (isDark ? 0.10 : 0.07) * (1 - progress));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FinanceBackgroundPainter oldDelegate) {
    return oldDelegate.motion != motion || oldDelegate.isDark != isDark;
  }
}

class _FinanceSnapshot {
  const _FinanceSnapshot({
    required this.periodLabel,
    required this.totalLabel,
    required this.summary,
    required this.growthLabel,
    required this.savedLabel,
    required this.runwayLabel,
    required this.chartSubtitle,
    required this.healthScore,
    required this.points,
    required this.allocations,
    required this.metrics,
  });

  final String periodLabel;
  final String totalLabel;
  final String summary;
  final String growthLabel;
  final String savedLabel;
  final String runwayLabel;
  final String chartSubtitle;
  final double healthScore;
  final List<_FinancePoint> points;
  final List<_FinanceAllocation> allocations;
  final List<_FinanceMetric> metrics;
}

class _FinancePoint {
  const _FinancePoint(this.label, this.income, this.spend);

  final String label;
  final double income;
  final double spend;
}

class _FinanceAllocation {
  const _FinanceAllocation({
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double progress;
  final Color color;
}

class _FinanceMetric {
  const _FinanceMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

const _financeSnapshots = <_FinancePeriod, _FinanceSnapshot>{
  _FinancePeriod.month: _FinanceSnapshot(
    periodLabel: 'Month',
    totalLabel: '\$18.4k',
    summary:
        'A tight monthly view with income ahead of planned spend and savings holding steady.',
    growthLabel: '+12.8%',
    savedLabel: '\$4.2k saved',
    runwayLabel: '6.8 months',
    chartSubtitle: 'Weekly comparison across the current month',
    healthScore: 0.82,
    points: [
      _FinancePoint('W1', 3.4, 2.6),
      _FinancePoint('W2', 4.8, 3.1),
      _FinancePoint('W3', 4.2, 3.6),
      _FinancePoint('W4', 6.0, 3.9),
    ],
    allocations: [
      _FinanceAllocation(
        label: 'Savings',
        valueLabel: '\$4.2k',
        progress: 0.72,
        color: Color(0xFF1BA784),
      ),
      _FinanceAllocation(
        label: 'Bills',
        valueLabel: '\$6.1k',
        progress: 0.58,
        color: Color(0xFFF2C14E),
      ),
      _FinanceAllocation(
        label: 'Flexible',
        valueLabel: '\$2.8k',
        progress: 0.44,
        color: Color(0xFFE86F51),
      ),
    ],
    metrics: [
      _FinanceMetric(
        label: 'Net cash flow',
        value: '+\$5.8k',
        icon: Icons.account_balance_wallet_rounded,
        color: Color(0xFF1BA784),
      ),
      _FinanceMetric(
        label: 'Bills cleared',
        value: '91%',
        icon: Icons.receipt_long_rounded,
        color: Color(0xFFF2C14E),
      ),
      _FinanceMetric(
        label: 'Invested',
        value: '\$1.9k',
        icon: Icons.show_chart_rounded,
        color: Color(0xFF315FEA),
      ),
      _FinanceMetric(
        label: 'Spend pace',
        value: 'Low',
        icon: Icons.speed_rounded,
        color: Color(0xFFE86F51),
      ),
    ],
  ),
  _FinancePeriod.quarter: _FinanceSnapshot(
    periodLabel: 'Quarter',
    totalLabel: '\$54.7k',
    summary:
        'Quarterly finances are trending upward with lower volatility in recurring costs.',
    growthLabel: '+9.4%',
    savedLabel: '\$13.6k saved',
    runwayLabel: '7.4 months',
    chartSubtitle: 'Month-by-month quarter performance',
    healthScore: 0.76,
    points: [
      _FinancePoint('Apr', 17.1, 11.8),
      _FinancePoint('May', 18.4, 12.6),
      _FinancePoint('Jun', 19.2, 13.1),
    ],
    allocations: [
      _FinanceAllocation(
        label: 'Savings',
        valueLabel: '\$13.6k',
        progress: 0.68,
        color: Color(0xFF1BA784),
      ),
      _FinanceAllocation(
        label: 'Bills',
        valueLabel: '\$20.5k',
        progress: 0.62,
        color: Color(0xFFF2C14E),
      ),
      _FinanceAllocation(
        label: 'Flexible',
        valueLabel: '\$8.4k',
        progress: 0.47,
        color: Color(0xFFE86F51),
      ),
    ],
    metrics: [
      _FinanceMetric(
        label: 'Net cash flow',
        value: '+\$17.2k',
        icon: Icons.account_balance_wallet_rounded,
        color: Color(0xFF1BA784),
      ),
      _FinanceMetric(
        label: 'Bills cleared',
        value: '96%',
        icon: Icons.receipt_long_rounded,
        color: Color(0xFFF2C14E),
      ),
      _FinanceMetric(
        label: 'Invested',
        value: '\$6.4k',
        icon: Icons.show_chart_rounded,
        color: Color(0xFF315FEA),
      ),
      _FinanceMetric(
        label: 'Spend pace',
        value: 'Good',
        icon: Icons.speed_rounded,
        color: Color(0xFFE86F51),
      ),
    ],
  ),
  _FinancePeriod.year: _FinanceSnapshot(
    periodLabel: 'Year',
    totalLabel: '\$218k',
    summary:
        'Yearly income has outpaced spending while investment deposits stayed consistent.',
    growthLabel: '+18.1%',
    savedLabel: '\$48.9k saved',
    runwayLabel: '8.2 months',
    chartSubtitle: 'Quarterly totals across the current year',
    healthScore: 0.88,
    points: [
      _FinancePoint('Q1', 49.0, 36.2),
      _FinancePoint('Q2', 54.7, 37.5),
      _FinancePoint('Q3', 56.8, 38.4),
      _FinancePoint('Q4', 58.1, 39.2),
    ],
    allocations: [
      _FinanceAllocation(
        label: 'Savings',
        valueLabel: '\$48.9k',
        progress: 0.74,
        color: Color(0xFF1BA784),
      ),
      _FinanceAllocation(
        label: 'Bills',
        valueLabel: '\$151k',
        progress: 0.66,
        color: Color(0xFFF2C14E),
      ),
      _FinanceAllocation(
        label: 'Flexible',
        valueLabel: '\$33.5k',
        progress: 0.39,
        color: Color(0xFFE86F51),
      ),
    ],
    metrics: [
      _FinanceMetric(
        label: 'Net cash flow',
        value: '+\$64k',
        icon: Icons.account_balance_wallet_rounded,
        color: Color(0xFF1BA784),
      ),
      _FinanceMetric(
        label: 'Bills cleared',
        value: '98%',
        icon: Icons.receipt_long_rounded,
        color: Color(0xFFF2C14E),
      ),
      _FinanceMetric(
        label: 'Invested',
        value: '\$24k',
        icon: Icons.show_chart_rounded,
        color: Color(0xFF315FEA),
      ),
      _FinanceMetric(
        label: 'Spend pace',
        value: 'Lean',
        icon: Icons.speed_rounded,
        color: Color(0xFFE86F51),
      ),
    ],
  ),
};

