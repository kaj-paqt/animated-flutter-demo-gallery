import 'package:flutter/material.dart';

import 'package:animations_mockup/shared/theme/app_animations.dart';
import 'package:animations_mockup/shared/theme/app_motion.dart';
import 'package:animations_mockup/shared/widgets/page_shell.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.themeMode,
    required this.shareUsageData,
    required this.richMotion,
    required this.onThemeModeChanged,
    required this.onShareUsageDataChanged,
    required this.onRichMotionChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final bool shareUsageData;
  final bool richMotion;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onShareUsageDataChanged;
  final ValueChanged<bool> onRichMotionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PageShell(
      child: ListView(
        children: [
          const SizedBox(height: 20),
          Icon(Icons.tune_rounded, color: colorScheme.primary, size: 34),
          const SizedBox(height: 14),
          Text(
            'Settings',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep the mockup focused while still showing theme, privacy, and motion preferences.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 26),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.phone_android_rounded),
                      label: Text('System'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    onThemeModeChanged(selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            child: Column(
              children: [
                _AnimatedSettingsSwitch(
                  icon: Icons.sync_rounded,
                  title: 'Share usage data',
                  subtitle:
                      'Mock preference for future server-side recipe improvements.',
                  value: shareUsageData,
                  onChanged: onShareUsageDataChanged,
                ),
                Divider(color: colorScheme.outlineVariant),
                _AnimatedSettingsSwitch(
                  icon: Icons.auto_awesome_motion_rounded,
                  title: 'Rich motion',
                  subtitle:
                      'Keeps page transitions, result reveals, and menu feedback expressive.',
                  value: richMotion,
                  onChanged: onRichMotionChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colorScheme.tertiary.withValues(alpha: 0.18),
                  child: Icon(
                    Icons.storage_rounded,
                    color: colorScheme.tertiary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data source',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Using local mocked hospital articles until the real database is connected.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: AppMotion.resolve(context, AppAnimations.settingsRowEntry),
      curve: AppAnimations.standard,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: animatedChild,
          ),
        );
      },
      child: Card(
        child: Padding(padding: const EdgeInsets.all(18), child: child),
      ),
    );
  }
}

class _AnimatedSettingsSwitch extends StatelessWidget {
  const _AnimatedSettingsSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: AnimatedContainer(
        duration: AppAnimations.settingsToggle,
        curve: AppAnimations.standard,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color:
              (value
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest)
                  .withValues(alpha: value ? 0.18 : 0.72),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          color: value ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w900,
        ),
      ),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}
