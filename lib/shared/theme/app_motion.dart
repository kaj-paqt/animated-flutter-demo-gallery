import 'package:flutter/material.dart';

/// Propagates the rich-motion preference down the widget tree.
///
/// Read it anywhere with [AppMotion.of] and use [AppMotion.resolve] to
/// collapse a duration to zero when rich motion is disabled.
class AppMotion extends InheritedWidget {
  const AppMotion({required this.richMotion, required super.child, super.key});

  final bool richMotion;

  static AppMotion? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppMotion>();

  /// Returns [duration] when rich motion is on, [Duration.zero] otherwise.
  static Duration resolve(BuildContext context, Duration duration) {
    final richMotion = maybeOf(context)?.richMotion ?? true;
    return richMotion ? duration : Duration.zero;
  }

  /// Returns true when rich motion is enabled (defaults to true when not found).
  static bool enabled(BuildContext context) =>
      maybeOf(context)?.richMotion ?? true;

  @override
  bool updateShouldNotify(AppMotion oldWidget) =>
      oldWidget.richMotion != richMotion;
}
