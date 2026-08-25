import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:animations_mockup/shared/theme/app_animations.dart';
import 'package:animations_mockup/shared/widgets/page_shell.dart';

const _expandedClimateCardRadius = 16.0;
const _collapsedClimateCardRadius = 999.0;

double _climateCardRadiusFor(double expandedProgress) {
  return _expandedClimateCardRadius +
      (_collapsedClimateCardRadius - _expandedClimateCardRadius) *
          (1 - expandedProgress);
}

class TemperatureControllerPage extends StatefulWidget {
  const TemperatureControllerPage({super.key});

  @override
  State<TemperatureControllerPage> createState() =>
      _TemperatureControllerPageState();
}

class _TemperatureControllerPageState extends State<TemperatureControllerPage>
    with TickerProviderStateMixin {
  late final AnimationController _fanController;
  late final AnimationController _drawerController;
  double _temperature = 28;
  double _airflow = 58;
  bool _systemEnabled = true;

  @override
  void initState() {
    super.initState();
    _fanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat();
    _drawerController = AnimationController(
      vsync: this,
      duration: AppAnimations.medium,
      reverseDuration: AppAnimations.normal,
    );
  }

  @override
  void dispose() {
    _fanController.dispose();
    _drawerController.dispose();
    super.dispose();
  }

  Color _temperatureColor(ColorScheme colorScheme) {
    final progress = ((_temperature - 16) / 12).clamp(0.0, 1.0);
    return Color.lerp(
      colorScheme.primary,
      colorScheme.error,
      progress,
    )!;
  }

  void _handleDrawerDrag(DragUpdateDetails details, double dragRange) {
    final delta = details.primaryDelta ?? 0;
    _drawerController.value = (_drawerController.value - delta / dragRange)
        .clamp(0.0, 1.0);
  }

  void _settleDrawer(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -420) {
      _drawerController.forward();
      return;
    }
    if (velocity > 420) {
      _drawerController.reverse();
      return;
    }
    if (_drawerController.value >= 0.5) {
      _drawerController.forward();
    } else {
      _drawerController.reverse();
    }
  }

  void _toggleSystem() {
    setState(() => _systemEnabled = !_systemEnabled);
    if (_systemEnabled) {
      _fanController.repeat();
    } else {
      _fanController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final temperatureColor = _temperatureColor(colorScheme);
    final fanColor = colorScheme.primary;
    final isDark = colorScheme.brightness == Brightness.dark;
    final heat = ((_temperature - 16) / 12).clamp(0.0, 1.0);
    final air = (_airflow / 100).clamp(0.0, 1.0);

    return PageShell(
      contentPadding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final reservedTopSpace = (constraints.maxHeight * 0.40).clamp(
            230.0,
            340.0,
          );
          final drawerHeight = math.min(
            constraints.maxHeight - reservedTopSpace,
            constraints.maxHeight * 0.60,
          );
          const closedHeight = 128.0;
          final dragRange = drawerHeight - closedHeight;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _fanController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _ClimateEffectPainter(
                        heat: heat,
                        air: air,
                        color: temperatureColor,
                        isDark: isDark,
                        motion: _systemEnabled ? _fanController.value : 0,
                      ),
                    );
                  },
                ),
              ),
              AnimatedBuilder(
                animation: _drawerController,
                builder: (context, child) {
                  final progress = Curves.easeOutCubic.transform(
                    _drawerController.value,
                  );
                  final visibleDrawerHeight =
                      closedHeight + dragRange * progress;
                  final welcomeHeight = math.max(
                    constraints.maxHeight - visibleDrawerHeight,
                    reservedTopSpace,
                  );

                  return Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: welcomeHeight,
                    child: _ClimateHeaderArea(
                      temperature: _temperature,
                      airflow: _airflow,
                      heat: heat,
                      accent: temperatureColor,
                      compactness: progress,
                    ),
                  );
                },
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedBuilder(
                  animation: _drawerController,
                  builder: (context, child) {
                    final progress = Curves.easeOutCubic.transform(
                      _drawerController.value,
                    );
                    return Transform.translate(
                      offset: Offset(0, dragRange * (1 - progress)),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragUpdate: (details) =>
                            _handleDrawerDrag(details, dragRange),
                        onVerticalDragEnd: _settleDrawer,
                        child: _ControlDrawer(
                          height: drawerHeight,
                          temperature: _temperature,
                          airflow: _airflow,
                          temperatureColor: temperatureColor,
                          fanColor: fanColor,
                          fanAnimation: _fanController,
                          systemEnabled: _systemEnabled,
                          onTemperatureChanged: (value) =>
                              setState(() => _temperature = value),
                          onAirflowChanged: (value) =>
                              setState(() => _airflow = value),
                          onSystemToggled: _toggleSystem,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClimateHeaderArea extends StatelessWidget {
  const _ClimateHeaderArea({
    required this.temperature,
    required this.airflow,
    required this.heat,
    required this.accent,
    required this.compactness,
  });

  final double temperature;
  final double airflow;
  final double heat;
  final Color accent;
  final double compactness;

  @override
  Widget build(BuildContext context) {
    final topPadding = 10 * compactness;
    const bottomPadding = 20.0;
    final gap = 14 + 8 * (1 - compactness);

    return Padding(
      padding: EdgeInsets.fromLTRB(0, topPadding, 0, bottomPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ClimateStatusStrip(
            temperature: temperature,
            airflow: airflow,
            heat: heat,
            accent: accent,
            compactness: compactness,
          ),
          SizedBox(height: gap),
          _WelcomeMark(
            temperature: temperature,
            airflow: airflow,
            heat: heat,
            accent: accent,
            compactness: compactness,
          ),
        ],
      ),
    );
  }
}

class _ClimateStatusStrip extends StatelessWidget {
  const _ClimateStatusStrip({
    required this.temperature,
    required this.airflow,
    required this.heat,
    required this.accent,
    required this.compactness,
  });

  final double temperature;
  final double airflow;
  final double heat;
  final Color accent;
  final double compactness;

  String get _mode {
    if (temperature < 20) return 'Cooling';
    if (temperature > 24) return 'Heating';
    return 'Balanced';
  }

  String get _airflowLabel {
    if (airflow < 35) return 'Calm airflow';
    if (airflow > 72) return 'Boost airflow';
    return 'Steady airflow';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final expandedProgress = compactness;
    final airProgress = (airflow / 100).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final badgeSize = 78.0;
        final stripWidth = (constraints.maxWidth * 0.9).clamp(
          badgeSize,
          constraints.maxWidth,
        );
        final width = badgeSize + (stripWidth - badgeSize) * expandedProgress;
        final height = badgeSize + (66 - badgeSize) * expandedProgress;
        final cornerRadius = _climateCardRadiusFor(expandedProgress);
        final textOpacity = ((compactness - 0.24) / 0.58).clamp(0.0, 1.0);

        return SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(cornerRadius),
              border: Border.all(
                color: Color.lerp(
                  colorScheme.outlineVariant,
                  accent,
                  0.24 + heat * 0.16,
                )!.withValues(alpha: 0.72),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(cornerRadius),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: 1 - textOpacity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.air_rounded, color: accent, size: 26),
                        const SizedBox(height: 3),
                        Text(
                          '${airflow.round()}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Opacity(
                    opacity: textOpacity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.air_rounded,
                                  color: accent,
                                  size: 18,
                                ),
                                Text(
                                  '${airflow.round()}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w900,
                                    height: 0.9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _mode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _airflowLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 58,
                            height: 28,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var index = 0; index < 4; index++)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: FractionallySizedBox(
                                        heightFactor:
                                            (0.28 +
                                                    airProgress * 0.58 +
                                                    index * 0.05)
                                                .clamp(0.20, 1.0),
                                        alignment: Alignment.bottomCenter,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: Color.lerp(
                                              colorScheme.secondary,
                                              accent,
                                              index / 4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeMark extends StatelessWidget {
  const _WelcomeMark({
    required this.temperature,
    required this.airflow,
    required this.heat,
    required this.accent,
    required this.compactness,
  });

  final double temperature;
  final double airflow;
  final double heat;
  final Color accent;
  final double compactness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = colorScheme.onSurface;
    final mutedForeground = colorScheme.onSurfaceVariant;
    final surface = colorScheme.surface;
    final outline = colorScheme.outlineVariant.withValues(alpha: 0.74);
    final gaugeSize = 116.0 + 22.0 * (1 - compactness);
    final welcomeCardRadius = _climateCardRadiusFor(compactness);
    final gauge = SizedBox.square(
      dimension: gaugeSize,
      child: CustomPaint(
        painter: _RadialTemperaturePainter(
          progress: heat,
          accent: accent,
          track: const Color(0xFFE7E0D8),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                temperature.round().toString(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                  height: 0.96,
                ),
              ),
              Text(
                'C',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: mutedForeground,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'welcome',
          style: theme.textTheme.titleSmall?.copyWith(
            color: mutedForeground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'PAQT',
          style: theme.textTheme.displaySmall?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
            height: 0.92,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'temperature control',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: mutedForeground,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (302 + (constraints.maxWidth - 342) * compactness)
            .clamp(302.0, constraints.maxWidth - 40);

        return Center(
          child: SizedBox(
            width: cardWidth,
            child: Container(
              constraints: const BoxConstraints(minHeight: 144),
              padding: EdgeInsets.fromLTRB(
                14 + 6 * (1 - compactness),
                10 + 8 * (1 - compactness),
                14 + 6 * (1 - compactness),
                10 + 8 * (1 - compactness),
              ),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(welcomeCardRadius),
                border: Border.all(color: outline),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18 + heat * 0.16),
                    blurRadius: 42 + heat * 22,
                    spreadRadius: 1 + heat * 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  gauge,
                  SizedBox(width: 18 + 4 * (1 - compactness)),
                  Expanded(child: details),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RadialTemperaturePainter extends CustomPainter {
  const _RadialTemperaturePainter({
    required this.progress,
    required this.accent,
    required this.track,
  });

  final double progress;
  final Color accent;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 7;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi * 1.22;
    const sweepAngle = math.pi * 1.44;
    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final valuePaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [const Color(0xFF7DE5FF), accent, const Color(0xFFFFD071)],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final glowPaint = Paint()
      ..color = accent.withValues(alpha: 0.20 + progress * 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);
    canvas.drawArc(rect, startAngle, sweepAngle * progress, false, glowPaint);
    canvas.drawArc(rect, startAngle, sweepAngle * progress, false, valuePaint);

    final markerAngle = startAngle + sweepAngle * progress;
    final marker =
        center +
        Offset(math.cos(markerAngle) * radius, math.sin(markerAngle) * radius);
    canvas.drawCircle(marker, 4.4, Paint()..color = Colors.white);
    canvas.drawCircle(marker, 2.4, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _RadialTemperaturePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accent != accent ||
        oldDelegate.track != track;
  }
}

class _ControlDrawer extends StatelessWidget {
  const _ControlDrawer({
    required this.height,
    required this.temperature,
    required this.airflow,
    required this.temperatureColor,
    required this.fanColor,
    required this.fanAnimation,
    required this.systemEnabled,
    required this.onTemperatureChanged,
    required this.onAirflowChanged,
    required this.onSystemToggled,
  });

  final double height;
  final double temperature;
  final double airflow;
  final Color temperatureColor;
  final Color fanColor;
  final Animation<double> fanAnimation;
  final bool systemEnabled;
  final ValueChanged<double> onTemperatureChanged;
  final ValueChanged<double> onAirflowChanged;
  final VoidCallback onSystemToggled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: AppAnimations.fast,
      curve: AppAnimations.standard,
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.74),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.20),
            blurRadius: 34,
            offset: const Offset(0, -14),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 6,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PAQT controls',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                          height: 0.96,
                        ),
                      ),
                    ],
                  ),
                ),
                _FanPreview(
                  animation: fanAnimation,
                  speed: airflow / 100,
                  color: fanColor,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _VerticalControlSlider(
                            icon: Icons.thermostat_rounded,
                            value: temperature,
                            min: 16,
                            max: 28,
                            divisions: 12,
                            accent: temperatureColor,
                            onChanged: onTemperatureChanged,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _VerticalControlSlider(
                            icon: Icons.air_rounded,
                            value: airflow,
                            min: 0,
                            max: 100,
                            divisions: 100,
                            accent: fanColor,
                            onChanged: onAirflowChanged,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SystemPowerButton(
                      enabled: systemEnabled,
                      accent: temperatureColor,
                      onPressed: onSystemToggled,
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

class _VerticalControlSlider extends StatelessWidget {
  const _VerticalControlSlider({
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.accent,
    required this.onChanged,
  });

  final IconData icon;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color accent;
  final ValueChanged<double> onChanged;

  double get _progress => ((value - min) / (max - min)).clamp(0.0, 1.0);

  void _updateFromPosition(Offset localPosition, Size size) {
    final rawProgress = 1 - (localPosition.dy / size.height).clamp(0.0, 1.0);
    final steppedProgress = (rawProgress * divisions).round() / divisions;
    onChanged(min + steppedProgress * (max - min));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sliderSurface = colorScheme.surfaceContainerHigh;
    final borderColor = colorScheme.outlineVariant.withValues(alpha: 0.76);
    final fillBase = accent;
    final fillGlow = Color.lerp(accent, Colors.white, 0.34)!;
    final fillDepth = Color.lerp(accent, Colors.black, 0.18)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final controlSize = Size(constraints.maxWidth, constraints.maxHeight);
        const borderRadius = 28.0;
        const iconTop = 18.0;
        const iconSize = 30.0;
        final iconCenterY = iconTop + iconSize / 2;
        final fillTop = controlSize.height * (1 - _progress);
        final iconFillCoverage =
            ((iconCenterY - fillTop + iconSize / 2) / iconSize).clamp(0.0, 1.0);
        final iconColor = Color.lerp(
          accent,
          Colors.white,
          Curves.easeOut.transform(iconFillCoverage),
        )!;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              _updateFromPosition(details.localPosition, controlSize),
          onVerticalDragStart: (details) =>
              _updateFromPosition(details.localPosition, controlSize),
          onVerticalDragUpdate: (details) =>
              _updateFromPosition(details.localPosition, controlSize),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: ColoredBox(
              color: sliderSurface,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      widthFactor: 1,
                      heightFactor: _progress,
                      alignment: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              fillDepth,
                              fillBase,
                              fillGlow,
                              Color.lerp(fillGlow, colorScheme.surface, 0.18)!,
                            ],
                            stops: const [0, 0.46, 0.78, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: _progress,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: Colors.white.withValues(alpha: 0.52),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: iconTop,
                    left: 0,
                    right: 0,
                    child: Icon(icon, color: iconColor, size: iconSize),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(borderRadius),
                        border: Border.all(
                          color: Color.lerp(borderColor, accent, 0.34)!,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SystemPowerButton extends StatelessWidget {
  const _SystemPowerButton({
    required this.enabled,
    required this.accent,
    required this.onPressed,
  });

  final bool enabled;
  final Color accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeColor = Color.lerp(accent, const Color(0xFF53D66D), 0.46)!;
    final inactiveColor = colorScheme.onSurfaceVariant;
    final buttonColor = enabled ? activeColor : inactiveColor;

    return AnimatedContainer(
      duration: AppAnimations.normal,
      curve: AppAnimations.standard,
      decoration: BoxDecoration(
        color: enabled
            ? buttonColor.withValues(alpha: 0.16)
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: enabled
              ? buttonColor.withValues(alpha: 0.72)
              : colorScheme.outlineVariant.withValues(alpha: 0.76),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: buttonColor.withValues(alpha: enabled ? 0.20 : 0.08),
            blurRadius: enabled ? 24 : 10,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: AppAnimations.normal,
                  curve: AppAnimations.standard,
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: buttonColor.withValues(alpha: enabled ? 0.24 : 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: buttonColor.withValues(
                        alpha: enabled ? 0.74 : 0.42,
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.power_settings_new_rounded,
                    color: buttonColor,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  enabled ? 'System on' : 'System off',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  enabled ? 'Tap to shut down' : 'Tap to restart',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FanPreview extends StatelessWidget {
  const _FanPreview({
    required this.animation,
    required this.speed,
    required this.color,
  });

  final Animation<double> animation;
  final double speed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fanSurface = Color.lerp(color, colorScheme.surface, 0.84)!;
    final fanBorder = Color.lerp(colorScheme.outlineVariant, color, 0.34)!;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            child!,
            RepaintBoundary(
              child: Transform.rotate(
                angle: animation.value * math.pi * 2 * (0.35 + speed * 1.8),
                child: CustomPaint(
                  size: const Size.square(34),
                  painter: _FanRotorPainter(color: color),
                ),
              ),
            ),
          ],
        );
      },
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: fanSurface,
          shape: BoxShape.circle,
          border: Border.all(color: fanBorder),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _FanRotorPainter extends CustomPainter {
  const _FanRotorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final bladePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final hubPaint = Paint()..color = const Color(0xFF2B2722);

    for (var index = 0; index < 3; index++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(index * math.pi * 2 / 3);
      final blade = Path()
        ..moveTo(0, -3)
        ..cubicTo(14, -12, 17, -4, 8, 6)
        ..cubicTo(4, 10, -1, 8, -2, 3)
        ..close();
      canvas.drawPath(blade, bladePaint);
      canvas.restore();
    }

    canvas.drawCircle(center, 5.5, hubPaint);
    canvas.drawCircle(center, 2.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _FanRotorPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ClimateEffectPainter extends CustomPainter {
  const _ClimateEffectPainter({
    required this.heat,
    required this.air,
    required this.color,
    required this.isDark,
    required this.motion,
  });

  final double heat;
  final double air;
  final Color color;
  final bool isDark;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    final coolHigh = isDark ? const Color(0xFF07121F) : const Color(0xFFF3FAFF);
    final coolMid = isDark ? const Color(0xFF173B68) : const Color(0xFF8EC8FF);
    final coolLow = isDark ? const Color(0xFF020712) : const Color(0xFF24506F);
    final warmHigh = isDark ? const Color(0xFF241010) : const Color(0xFFFFF2EC);
    final warmMid = isDark ? const Color(0xFF85312E) : const Color(0xFFFF8A78);
    final warmLow = isDark ? const Color(0xFF130507) : const Color(0xFF7F1827);
    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(coolHigh, warmHigh, heat)!,
          Color.lerp(coolMid, warmMid, heat)!,
          Color.lerp(coolLow, warmLow, heat)!,
        ],
        stops: const [0, 0.54, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    final diagonalBandPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(
            alpha: isDark ? 0.07 + heat * 0.04 : 0.20 - heat * 0.05,
          ),
          color.withValues(
            alpha: isDark ? 0.18 + heat * 0.08 : 0.12 + heat * 0.12,
          ),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    final gust = air * air;
    final phase = motion * math.pi * 2;

    for (var index = 0; index < 4; index++) {
      final drift = math.sin(phase * (0.7 + index * 0.12) + index) * gust;
      final top =
          size.height * (-0.18 + index * 0.28 + air * 0.04 + drift * 0.035);
      final path = Path()
        ..moveTo(-size.width * (0.20 + gust * 0.08), top)
        ..cubicTo(
          size.width * 0.20,
          top + size.height * (0.08 + heat * 0.04 + drift * 0.04),
          size.width * 0.60,
          top - size.height * (0.05 + air * 0.04 - drift * 0.03),
          size.width * 1.18,
          top + size.height * 0.16,
        )
        ..lineTo(size.width * 1.18, top + size.height * 0.34)
        ..cubicTo(
          size.width * 0.64,
          top + size.height * (0.13 + air * 0.06),
          size.width * 0.20,
          top + size.height * (0.28 - heat * 0.04),
          -size.width * 0.20,
          top + size.height * 0.12,
        )
        ..close();
      canvas.drawPath(path, diagonalBandPaint);
    }

    final contourPaint = Paint()
      ..color = Colors.white.withValues(alpha: isDark ? 0.11 : 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var index = 0; index < 11; index++) {
      final lineWobble = math.sin(phase * (1.2 + air) + index * 0.7) * gust;
      final y = size.height * (0.08 + index * 0.09 + lineWobble * 0.012);
      final path = Path()..moveTo(-16 - gust * 28, y);
      for (var x = 0.0; x <= size.width + 24; x += 42) {
        path.quadraticBezierTo(
          x + 21,
          y +
              math.sin(index * 0.8 + x * 0.015 + heat * 2.4 + phase * air) *
                  (9 + gust * 16),
          x + 42,
          y + math.cos(index * 0.7 + air * 2.2 + phase * 0.8) * (5 + gust * 9),
        );
      }
      canvas.drawPath(path, contourPaint);
    }

    final airPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0E222A)).withValues(
        alpha: isDark ? 0.05 + air * 0.08 : 0.08 + air * 0.08,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 14; index++) {
      final y =
          size.height *
          ((index * 0.071 + 0.06 + math.sin(phase + index) * gust * 0.025) % 1);
      final start = Offset(
        size.width * ((index * 0.173 + air * 0.22 + motion * gust) % 1),
        y,
      );
      canvas.drawLine(
        start,
        start +
            Offset(
              34 + air * 46 + math.sin(phase + index) * gust * 20,
              -8 + heat * 16 + math.cos(phase * 1.3 + index) * gust * 18,
            ),
        airPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ClimateEffectPainter oldDelegate) {
    return oldDelegate.heat != heat ||
        oldDelegate.air != air ||
        oldDelegate.color != color ||
        oldDelegate.isDark != isDark ||
        oldDelegate.motion != motion;
  }
}
