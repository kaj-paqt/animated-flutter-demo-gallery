import 'package:flutter/material.dart';

class PageShell extends StatelessWidget {
  const PageShell({
    required this.child,
    this.bottomPadding = 112,
    this.contentPadding,
    this.decoration,
    this.overlay,
    super.key,
  });

  final Widget child;
  final double bottomPadding;
  final EdgeInsetsGeometry? contentPadding;
  final Decoration? decoration;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration:
          decoration ??
          BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primaryContainer.withValues(alpha: 0.18),
                colorScheme.surface,
                colorScheme.secondaryContainer.withValues(alpha: 0.16),
              ],
            ),
          ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            RepaintBoundary(
              child: Padding(
                padding:
                    contentPadding ??
                    EdgeInsets.fromLTRB(20, 18, 20, bottomPadding),
                child: child,
              ),
            ),
            if (overlay case final overlay?)
              Positioned.fill(child: RepaintBoundary(child: overlay)),
          ],
        ),
      ),
    );
  }
}
